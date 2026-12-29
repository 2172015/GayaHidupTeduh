import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/user/voucher.dart';

abstract class VoucherService {
  Future<List<Voucher>> getUserVouchers(String userId);
  Voucher? getSelectedVoucher();
  void selectVoucherForBooking(Voucher? voucher);
  Future<void> markVoucherAsUsed(String userVoucherId);
}

/// Implementasi Supabase-native untuk tabel `user_vouchers` & `vouchers`.
class SupabaseVoucherService implements VoucherService {
  static Voucher? _selectedVoucher;

  final SupabaseClient _client;

  SupabaseVoucherService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  String _resolveUserId(String userId) {
    final trimmed = userId.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return _client.auth.currentUser?.id ?? '';
  }

  @override
  Future<List<Voucher>> getUserVouchers(String userId) async {
    final targetId = _resolveUserId(userId);
    if (targetId.isEmpty) return [];

    // Klaim otomatis voucher bulanan yang memenuhi syarat (tanpa memblokir bila gagal)
    try {
      await _client.rpc('claim_eligible_monthly_vouchers');
    } catch (_) {}

    final rows = await _client
        .from('user_vouchers')
        .select(
          'id, user_data_id, voucher_id, is_used, acquired_at, expires_at, vouchers(*)',
        )
        .eq('user_data_id', targetId)
        .order('is_used', ascending: true)
        .order('acquired_at', ascending: false);

    final list = (rows as List<dynamic>)
        .map(
          (row) => Voucher.fromSupabaseUserVoucher(row as Map<String, dynamic>),
        )
        .where((v) => v.code.isNotEmpty)
        .toList();

    // Bersihkan pilihan jika voucher yang dipilih ternyata sudah terpakai/kedaluwarsa
    if (_selectedVoucher != null) {
      final matched = list
          .where((v) => v.id == _selectedVoucher!.id && v.isAvailable)
          .firstOrNull;
      _selectedVoucher = matched;
    }

    return list;
  }

  @override
  Voucher? getSelectedVoucher() => _selectedVoucher;

  @override
  void selectVoucherForBooking(Voucher? voucher) {
    _selectedVoucher = voucher;
  }

  @override
  Future<void> markVoucherAsUsed(String userVoucherId) async {
    if (userVoucherId.trim().isEmpty) return;

    await _client
        .from('user_vouchers')
        .update({'is_used': true})
        .eq('id', userVoucherId);

    if (_selectedVoucher?.id == userVoucherId) {
      _selectedVoucher = null;
    }
  }
}
