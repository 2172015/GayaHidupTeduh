/// Layanan pembayaran Supabase + Midtrans Core API (`midtrans-payment` Edge Function).
library;

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/common/payment_instruction.dart';
import '../models/counseling/counseling_booking.dart';

abstract class PaymentService {
  /// Memicu charge Midtrans Core API (BCA VA / QRIS) untuk [transactionId].
  Future<PaymentInstruction> chargeTransaction(String transactionId);

  /// Mengambil instruksi pembayaran yang sudah tersimpan untuk [booking],
  /// atau memicu charge Midtrans bila belum tersedia.
  Future<PaymentInstruction> getOrChargeInstructionForBooking(
    CounselingBooking booking,
  );

  /// Menyinkronkan status pembayaran langsung ke Midtrans API (`paid`, `pending`, `cancelled`).
  Future<String> syncPaymentStatus(String transactionId);

  /// Membatalkan transaksi pending di Midtrans + DB + melepas slot & voucher.
  Future<void> cancelPendingTransaction(String transactionId);

  /// Konfirmasi langsung untuk transaksi dengan nominal Rp 0 (voucher 100%).
  Future<void> confirmZeroAmountPayment(String transactionId);

  /// Menjalankan RPC auto-cancel untuk transaksi pending > 15 menit.
  Future<void> expireOverduePendingTransactions();

  /// Berlangganan perubahan status transaksi secara Realtime (webhook Midtrans -> DB -> UI).
  VoidCallback subscribeToTransactionStatus({
    required String transactionId,
    required ValueChanged<String> onStatusChanged,
  });
}

class SupabasePaymentService implements PaymentService {
  static const String _edgeFunctionName = 'midtrans-payment';

  final SupabaseClient _client;

  SupabasePaymentService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    return const <String, dynamic>{};
  }

  Future<String> _resolveTransactionId(CounselingBooking booking) async {
    final direct = booking.transactionId?.trim() ?? '';
    if (direct.isNotEmpty) return direct;

    final detailRow = await _client
        .from('transaction_details')
        .select('transaction_id')
        .eq('counseling_session_id', booking.sessionId)
        .maybeSingle();

    final resolved = detailRow?['transaction_id']?.toString().trim() ?? '';
    if (resolved.isEmpty) {
      throw Exception('Transaksi untuk sesi ini tidak ditemukan.');
    }
    return resolved;
  }

  @override
  Future<void> expireOverduePendingTransactions() async {
    try {
      await _client.rpc('expire_overdue_pending_transactions');
    } catch (e) {
      debugPrint('SupabasePaymentService expireOverdue warning: $e');
    }
  }

  @override
  Future<PaymentInstruction> chargeTransaction(String transactionId) async {
    final res = await _client.functions.invoke(
      _edgeFunctionName,
      body: {'action': 'charge', 'transaction_id': transactionId},
    );

    final data = _asMap(res.data);
    if (res.status >= 400 || data['error'] != null) {
      throw Exception(
        data['error']?.toString() ?? 'Gagal membuat instruksi pembayaran.',
      );
    }

    return PaymentInstruction.fromMap(data);
  }

  @override
  Future<PaymentInstruction> getOrChargeInstructionForBooking(
    CounselingBooking booking,
  ) async {
    await expireOverduePendingTransactions();
    final trxId = await _resolveTransactionId(booking);

    final row = await _client
        .from('transactions')
        .select(
          'id, payment_method, discount_amount, total_payment, '
          'payment_status, expires_at, payment_metadata, created_at',
        )
        .eq('id', trxId)
        .single();

    final existing = PaymentInstruction.fromMap(row);
    if (!existing.isPending || existing.isCancelledOrExpired) {
      return existing;
    }

    if (existing.hasInstruction) {
      return existing;
    }

    return chargeTransaction(trxId);
  }

  @override
  Future<String> syncPaymentStatus(String transactionId) async {
    final res = await _client.functions.invoke(
      _edgeFunctionName,
      body: {'action': 'status', 'transaction_id': transactionId},
    );

    final data = _asMap(res.data);
    if (res.status >= 400 || data['error'] != null) {
      throw Exception(
        data['error']?.toString() ?? 'Gagal memeriksa status pembayaran.',
      );
    }

    return (data['payment_status']?.toString() ?? 'pending').toLowerCase();
  }

  @override
  Future<void> cancelPendingTransaction(String transactionId) async {
    if (transactionId.trim().isEmpty) return;

    final res = await _client.functions.invoke(
      _edgeFunctionName,
      body: {'action': 'cancel', 'transaction_id': transactionId},
    );

    final data = _asMap(res.data);
    if (res.status >= 400 || data['error'] != null) {
      throw Exception(
        data['error']?.toString() ?? 'Gagal membatalkan transaksi pembayaran.',
      );
    }
  }

  @override
  Future<void> confirmZeroAmountPayment(String transactionId) async {
    if (transactionId.trim().isEmpty) return;

    await _client
        .from('transactions')
        .update({
          'payment_status': 'paid',
          'paid_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', transactionId)
        .eq('total_payment', 0);

    final details = await _client
        .from('transaction_details')
        .select('counseling_session_id')
        .eq('transaction_id', transactionId);

    for (final row in (details as List<dynamic>)) {
      final sid = row['counseling_session_id']?.toString() ?? '';
      if (sid.isEmpty) continue;

      final updatedSession = await _client
          .from('counseling_sessions')
          .update({'status': 'scheduled'})
          .eq('id', sid)
          .select('counseling_schedule_id')
          .maybeSingle();

      final scheduleId = updatedSession?['counseling_schedule_id']?.toString();
      if (scheduleId != null && scheduleId.isNotEmpty) {
        await _client
            .from('counseling_schedules')
            .update({'status': 'booked'})
            .eq('id', scheduleId);
      }
    }
  }

  @override
  VoidCallback subscribeToTransactionStatus({
    required String transactionId,
    required ValueChanged<String> onStatusChanged,
  }) {
    final channel = _client
        .channel('trx_status_$transactionId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'transactions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: transactionId,
          ),
          callback: (payload) {
            final nextStatus = payload.newRecord['payment_status']
                ?.toString()
                .toLowerCase();
            if (nextStatus != null && nextStatus.isNotEmpty) {
              onStatusChanged(nextStatus);
            }
          },
        )
        .subscribe();

    return () {
      _client.removeChannel(channel);
    };
  }
}
