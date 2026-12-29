import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

async function sha512Hex(input: string): Promise<string> {
  const encoded = new TextEncoder().encode(input);
  const hashBuffer = await crypto.subtle.digest("SHA-512", encoded);
  return Array.from(new Uint8Array(hashBuffer))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

Deno.serve(async (req) => {
  if (req.method !== "POST") {
    return new Response("Method Not Allowed", { status: 405 });
  }

  try {
    const payload = await req.json();
    const orderId = String(payload?.order_id ?? "");
    const statusCode = String(payload?.status_code ?? "");
    const grossAmount = String(payload?.gross_amount ?? "");
    const signatureKey = String(payload?.signature_key ?? "").toLowerCase();
    const transactionStatus = String(
      payload?.transaction_status ?? ""
    ).toLowerCase();
    const fraudStatus = String(payload?.fraud_status ?? "").toLowerCase();

    const signatureSecret =
      Deno.env.get("MIDTRANS_SIGNATURE_SECRET_KEY") ||
      Deno.env.get("MIDTRANS_SERVER_KEY") ||
      "";
    if (!signatureSecret || !orderId || !signatureKey) {
      return new Response(
        JSON.stringify({ error: "Invalid notification payload" }),
        {
          status: 400,
          headers: { "Content-Type": "application/json" },
        }
      );
    }

    // Verifikasi SHA-512 signature resmi Midtrans (memakai Signature Secret Key)
    const expectedSig = await sha512Hex(
      `${orderId}${statusCode}${grossAmount}${signatureSecret}`
    );
    if (expectedSig !== signatureKey) {
      return new Response(JSON.stringify({ error: "Invalid signature" }), {
        status: 403,
        headers: { "Content-Type": "application/json" },
      });
    }

    const adminClient = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    const { data: trx } = await adminClient
      .from("transactions")
      .select("id, payment_status, payment_metadata")
      .eq("id", orderId)
      .maybeSingle();

    if (!trx) {
      return new Response(
        JSON.stringify({ received: true, ignored: "not_found" }),
        {
          status: 200,
          headers: { "Content-Type": "application/json" },
        }
      );
    }

    const nextMetadata = {
      ...((trx.payment_metadata ?? {}) as Record<string, unknown>),
      midtrans_status: transactionStatus,
      midtrans_transaction_id: payload?.transaction_id ?? null,
    };

    if (
      transactionStatus === "settlement" ||
      (transactionStatus === "capture" && fraudStatus !== "challenge")
    ) {
      await adminClient
        .from("transactions")
        .update({
          payment_status: "paid",
          paid_at: new Date().toISOString(),
          payment_metadata: nextMetadata,
        })
        .eq("id", orderId);

      const { data: details } = await adminClient
        .from("transaction_details")
        .select("counseling_session_id")
        .eq("transaction_id", orderId);

      const sessionIds = (details ?? []).map(
        (d) => d.counseling_session_id as string
      );
      if (sessionIds.length > 0) {
        const { data: sessions } = await adminClient
          .from("counseling_sessions")
          .update({ status: "scheduled" })
          .in("id", sessionIds)
          .eq("status", "pending_payment")
          .select("counseling_schedule_id");

        const scheduleIds = (sessions ?? [])
          .map((s) => s.counseling_schedule_id as string)
          .filter(Boolean);

        if (scheduleIds.length > 0) {
          await adminClient
            .from("counseling_schedules")
            .update({ status: "booked" })
            .in("id", scheduleIds);
        }
      }
    } else if (
      ["expire", "cancel", "deny", "failure"].includes(transactionStatus)
    ) {
      await adminClient
        .from("transactions")
        .update({
          payment_status: "cancelled",
          payment_metadata: nextMetadata,
        })
        .eq("id", orderId)
        .eq("payment_status", "pending");

      const { data: details } = await adminClient
        .from("transaction_details")
        .select("counseling_session_id")
        .eq("transaction_id", orderId);

      const sessionIds = (details ?? []).map(
        (d) => d.counseling_session_id as string
      );
      if (sessionIds.length > 0) {
        const { data: sessions } = await adminClient
          .from("counseling_sessions")
          .update({ status: "cancelled" })
          .in("id", sessionIds)
          .eq("status", "pending_payment")
          .select("counseling_schedule_id");

        const scheduleIds = (sessions ?? [])
          .map((s) => s.counseling_schedule_id as string)
          .filter(Boolean);

        if (scheduleIds.length > 0) {
          await adminClient
            .from("counseling_schedules")
            .update({ status: "available" })
            .in("id", scheduleIds)
            .eq("status", "reserved");
        }
      }

      const { data: usedRows } = await adminClient
        .from("used_vouchers")
        .select("user_voucher_id")
        .eq("transaction_id", orderId);

      const uvIds = (usedRows ?? [])
        .map((u) => u.user_voucher_id as string)
        .filter(Boolean);
      if (uvIds.length > 0) {
        await adminClient
          .from("user_vouchers")
          .update({ is_used: false })
          .in("id", uvIds);
        await adminClient
          .from("used_vouchers")
          .delete()
          .eq("transaction_id", orderId);
      }
    } else if (["refund", "partial_refund"].includes(transactionStatus)) {
      await adminClient
        .from("transactions")
        .update({
          payment_status: "refunded",
          payment_metadata: nextMetadata,
        })
        .eq("id", orderId);
    }

    return new Response(JSON.stringify({ received: true }), {
      status: 200,
      headers: { "Content-Type": "application/json" },
    });
  } catch (err) {
    console.error("midtrans-webhook error:", err);
    return new Response(
      JSON.stringify({ error: "Webhook processing failed" }),
      {
        status: 500,
        headers: { "Content-Type": "application/json" },
      }
    );
  }
});
