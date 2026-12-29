import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function getMidtransBaseUrl(): string {
  const isProd = (Deno.env.get('MIDTRANS_IS_PRODUCTION') ?? 'false').toLowerCase() === 'true';
  return isProd ? 'https://api.midtrans.com' : 'https://api.sandbox.midtrans.com';
}

function getMidtransAuthHeader(): string {
  const serverKey = Deno.env.get('MIDTRANS_SERVER_KEY') ?? '';
  if (!serverKey) throw new Error('MIDTRANS_SERVER_KEY belum dikonfigurasi.');
  return `Basic ${btoa(`${serverKey}:`)}`;
}

function parseMidtransExpiry(raw?: string | null): string {
  if (raw && raw.trim().length >= 19) {
    // Midtrans Core API mengembalikan format "YYYY-MM-DD HH:mm:ss" dalam WIB (+07:00)
    const normalized = raw.trim().replace(' ', 'T');
    const withTz = normalized.includes('+') || normalized.endsWith('Z')
      ? normalized
      : `${normalized}+07:00`;
    const parsed = new Date(withTz);
    if (!Number.isNaN(parsed.getTime())) {
      return parsed.toISOString();
    }
  }
  return new Date(Date.now() + 15 * 60 * 1000).toISOString();
}

async function applyPaidStatus(adminClient: ReturnType<typeof createClient>, trxId: string) {
  await adminClient
    .from('transactions')
    .update({
      payment_status: 'paid',
      paid_at: new Date().toISOString(),
    })
    .eq('id', trxId)
    .neq('payment_status', 'paid');

  const { data: details } = await adminClient
    .from('transaction_details')
    .select('counseling_session_id')
    .eq('transaction_id', trxId);

  const sessionIds = (details ?? []).map((d) => d.counseling_session_id as string);
  if (sessionIds.length === 0) return;

  const { data: sessions } = await adminClient
    .from('counseling_sessions')
    .update({ status: 'scheduled' })
    .in('id', sessionIds)
    .eq('status', 'pending_payment')
    .select('counseling_schedule_id');

  const scheduleIds = (sessions ?? [])
    .map((s) => s.counseling_schedule_id as string)
    .filter(Boolean);

  if (scheduleIds.length > 0) {
    await adminClient
      .from('counseling_schedules')
      .update({ status: 'booked' })
      .in('id', scheduleIds);
  }
}

async function applyCancelledStatus(adminClient: ReturnType<typeof createClient>, trxId: string) {
  await adminClient
    .from('transactions')
    .update({ payment_status: 'cancelled' })
    .eq('id', trxId)
    .eq('payment_status', 'pending');

  const { data: details } = await adminClient
    .from('transaction_details')
    .select('counseling_session_id')
    .eq('transaction_id', trxId);

  const sessionIds = (details ?? []).map((d) => d.counseling_session_id as string);
  if (sessionIds.length > 0) {
    const { data: sessions } = await adminClient
      .from('counseling_sessions')
      .update({ status: 'cancelled' })
      .in('id', sessionIds)
      .eq('status', 'pending_payment')
      .select('counseling_schedule_id');

    const scheduleIds = (sessions ?? [])
      .map((s) => s.counseling_schedule_id as string)
      .filter(Boolean);

    if (scheduleIds.length > 0) {
      await adminClient
        .from('counseling_schedules')
        .update({ status: 'available' })
        .in('id', scheduleIds)
        .eq('status', 'reserved');
    }
  }

  // Kembalikan voucher yang sempat terikat ke transaksi pending ini
  const { data: usedRows } = await adminClient
    .from('used_vouchers')
    .select('user_voucher_id')
    .eq('transaction_id', trxId);

  const uvIds = (usedRows ?? []).map((u) => u.user_voucher_id as string).filter(Boolean);
  if (uvIds.length > 0) {
    await adminClient.from('user_vouchers').update({ is_used: false }).in('id', uvIds);
    await adminClient.from('used_vouchers').delete().eq('transaction_id', trxId);
  }
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) return jsonResponse({ error: 'Unauthorized' }, 401);

    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;

    // Verifikasi user dari JWT
    const userClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: authData, error: authErr } = await userClient.auth.getUser();
    if (authErr || !authData.user) {
      return jsonResponse({ error: 'Sesi login tidak valid.' }, 401);
    }
    const callerId = authData.user.id;
    const callerEmail = authData.user.email ?? 'client@teduh.app';

    const body = await req.json();
    const action = String(body?.action ?? '').trim().toLowerCase();
    const transactionId = String(body?.transaction_id ?? '').trim();
    if (!transactionId) {
      return jsonResponse({ error: 'transaction_id wajib diisi.' }, 400);
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    const { data: trx, error: trxErr } = await adminClient
      .from('transactions')
      .select('id, user_data_id, payment_method, total_payment, payment_status, expires_at, payment_metadata, created_at')
      .eq('id', transactionId)
      .single();

    if (trxErr || !trx) {
      return jsonResponse({ error: 'Transaksi tidak ditemukan.' }, 404);
    }

    if (trx.user_data_id !== callerId) {
      return jsonResponse({ error: 'Akses ditolak untuk transaksi ini.' }, 403);
    }

    const baseUrl = getMidtransBaseUrl();
    const midtransAuth = getMidtransAuthHeader();

    // =========================================================================
    // 1. ACTION: CHARGE (Buat BCA VA atau QRIS di Midtrans Core API)
    // =========================================================================
    if (action === 'charge') {
      if (trx.payment_status !== 'pending') {
        return jsonResponse({
          transaction_id: trx.id,
          payment_status: trx.payment_status,
          payment_method: trx.payment_method,
          total_payment: trx.total_payment,
          expires_at: trx.expires_at,
          payment_metadata: trx.payment_metadata ?? {},
        });
      }

      // Idempotent: jika sudah pernah di-charge dan belum kedaluwarsa, kembalikan data tersimpan
      const existingMeta = (trx.payment_metadata ?? {}) as Record<string, unknown>;
      const hasExistingInstruction = Boolean(existingMeta.va_number || existingMeta.qris_url);
      if (hasExistingInstruction && trx.expires_at) {
        return jsonResponse({
          transaction_id: trx.id,
          payment_status: trx.payment_status,
          payment_method: trx.payment_method,
          total_payment: trx.total_payment,
          expires_at: trx.expires_at,
          payment_metadata: existingMeta,
        });
      }

      const { data: profile } = await adminClient
        .from('user_data')
        .select('full_name, phone')
        .eq('id', callerId)
        .maybeSingle();

      const method = String(trx.payment_method ?? 'bca_va').toLowerCase();
      const chargePayload: Record<string, unknown> = {
        transaction_details: {
          order_id: trx.id,
          gross_amount: Number(trx.total_payment),
        },
        customer_details: {
          first_name: profile?.full_name ?? 'Client Teduh',
          email: callerEmail,
          phone: profile?.phone ?? '',
        },
        custom_expiry: {
          expiry_duration: 15,
          unit: 'minute',
        },
      };

      if (method === 'qris') {
        chargePayload.payment_type = 'qris';
        chargePayload.qris = { acquirer: 'gopay' };
      } else {
        chargePayload.payment_type = 'bank_transfer';
        chargePayload.bank_transfer = { bank: 'bca' };
      }

      const midRes = await fetch(`${baseUrl}/v2/charge`, {
        method: 'POST',
        headers: {
          Accept: 'application/json',
          'Content-Type': 'application/json',
          Authorization: midtransAuth,
        },
        body: JSON.stringify(chargePayload),
      });

      const midJson = await midRes.json();
      const statusCode = String(midJson?.status_code ?? '');

      if (!midRes.ok || (statusCode !== '201' && statusCode !== '200')) {
        return jsonResponse(
          { error: midJson?.status_message ?? 'Gagal membuat tagihan Midtrans.', raw: midJson },
          400,
        );
      }

      const vaNumber = midJson?.va_numbers?.[0]?.va_number ?? null;
      const bank = midJson?.va_numbers?.[0]?.bank ?? (method === 'bca_va' ? 'bca' : null);
      const actions = Array.isArray(midJson?.actions) ? midJson.actions : [];
      const qrAction = actions.find(
        (a: Record<string, unknown>) =>
          a.name === 'generate-qr-code-v2' || a.name === 'generate-qr-code',
      );
      const qrisUrl = qrAction?.url ?? null;
      const qrString = midJson?.qr_string ?? null;
      const expiresAtIso = parseMidtransExpiry(midJson?.expiry_time);

      const metadata = {
        midtrans_transaction_id: midJson?.transaction_id ?? null,
        midtrans_status: midJson?.transaction_status ?? 'pending',
        bank,
        va_number: vaNumber,
        qris_url: qrisUrl,
        qr_string: qrString,
      };

      await adminClient
        .from('transactions')
        .update({
          expires_at: expiresAtIso,
          payment_metadata: metadata,
        })
        .eq('id', trx.id);

      return jsonResponse({
        transaction_id: trx.id,
        payment_status: 'pending',
        payment_method: trx.payment_method,
        total_payment: trx.total_payment,
        expires_at: expiresAtIso,
        payment_metadata: metadata,
      });
    }

    // =========================================================================
    // 2. ACTION: STATUS (Sinkronkan status pembayaran langsung dari Midtrans)
    // =========================================================================
    if (action === 'status') {
      const midRes = await fetch(`${baseUrl}/v2/${encodeURIComponent(trx.id)}/status`, {
        method: 'GET',
        headers: {
          Accept: 'application/json',
          Authorization: midtransAuth,
        },
      });
      const midJson = await midRes.json();
      const midStatus = String(midJson?.transaction_status ?? '').toLowerCase();
      const fraudStatus = String(midJson?.fraud_status ?? '').toLowerCase();

      let nextStatus = trx.payment_status as string;

      if (midStatus === 'settlement' || (midStatus === 'capture' && fraudStatus !== 'challenge')) {
        await applyPaidStatus(adminClient, trx.id);
        nextStatus = 'paid';
      } else if (['expire', 'cancel', 'deny', 'failure'].includes(midStatus)) {
        await applyCancelledStatus(adminClient, trx.id);
        nextStatus = 'cancelled';
      } else if (trx.payment_status === 'pending' && trx.expires_at) {
        if (new Date(trx.expires_at).getTime() < Date.now()) {
          await applyCancelledStatus(adminClient, trx.id);
          nextStatus = 'cancelled';
        }
      }

      return jsonResponse({
        transaction_id: trx.id,
        payment_status: nextStatus,
        midtrans_status: midStatus || nextStatus,
      });
    }

    // =========================================================================
    // 3. ACTION: CANCEL (Batalkan di Midtrans + lepaskan slot & voucher di DB)
    // =========================================================================
    if (action === 'cancel') {
      if (trx.payment_status === 'pending') {
        try {
          await fetch(`${baseUrl}/v2/${encodeURIComponent(trx.id)}/cancel`, {
            method: 'POST',
            headers: {
              Accept: 'application/json',
              Authorization: midtransAuth,
            },
          });
        } catch (_) {
          // Tetap lanjut batalkan di DB walau transaksi belum sempat tercatat/sudah expire di Midtrans
        }
        await applyCancelledStatus(adminClient, trx.id);
      }

      return jsonResponse({
        transaction_id: trx.id,
        payment_status: 'cancelled',
      });
    }

    return jsonResponse({ error: `Action tidak dikenal: ${action}` }, 400);
  } catch (err) {
    console.error('midtrans-payment error:', err);
    return jsonResponse(
      { error: err instanceof Error ? err.message : 'Internal server error' },
      500,
    );
  }
});