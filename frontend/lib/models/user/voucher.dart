import '../../core/l10n/app_date_formatter.dart';
import '../../core/l10n/app_i18n.dart';
import '../counseling/counselor_detail.dart';

enum VoucherDiscountType { percentage, fixedAmount, freeSession }

class Voucher {
  /// ID kepemilikan voucher pengguna (`user_vouchers.id`, mis. `UVC...`).
  final String id;

  /// ID master voucher (`vouchers.id`, mis. `VCH001`).
  final String voucherId;

  final String code;
  final String title;
  final String description;
  final VoucherDiscountType discountType;

  /// Persen (mis. 20), nominal rupiah (mis. 25000), atau jumlah sesi gratis (mis. 1).
  final int discountValue;

  final int? maxDiscountAmount;
  final int minTransaction;
  final DateTime? expiryDate;
  final bool isActive;
  final bool isUsed;
  final DateTime? acquiredAt;

  const Voucher({
    required this.id,
    this.voucherId = '',
    required this.code,
    required this.title,
    required this.description,
    required this.discountType,
    required this.discountValue,
    this.maxDiscountAmount,
    this.minTransaction = 0,
    this.expiryDate,
    this.isActive = true,
    this.isUsed = false,
    this.acquiredAt,
  });

  static VoucherDiscountType parseDiscountType(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'percentage' => VoucherDiscountType.percentage,
      'free_session' => VoucherDiscountType.freeSession,
      _ => VoucherDiscountType.fixedAmount,
    };
  }

  /// Memetakan baris join `user_vouchers(..., vouchers(*))` dari Supabase.
  factory Voucher.fromSupabaseUserVoucher(Map<String, dynamic> json) {
    final master = json['vouchers'] is Map<String, dynamic>
        ? json['vouchers'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final acquiredRaw = json['acquired_at']?.toString();
    final acquiredAt = acquiredRaw != null
        ? DateTime.tryParse(acquiredRaw)?.toLocal()
        : null;

    final expiresRaw = json['expires_at']?.toString();
    DateTime? expiryDate = expiresRaw != null
        ? DateTime.tryParse(expiresRaw)?.toLocal()
        : null;

    if (expiryDate == null) {
      final validityDays = (master['validity_days'] as num?)?.toInt();
      if (validityDays != null && validityDays > 0 && acquiredAt != null) {
        expiryDate = acquiredAt.add(Duration(days: validityDays));
      }
    }

    return Voucher(
      id: json['id']?.toString() ?? '',
      voucherId:
          json['voucher_id']?.toString() ?? master['id']?.toString() ?? '',
      code: master['code']?.toString() ?? '',
      title: master['title']?.toString() ?? '',
      description: master['description']?.toString() ?? '',
      discountType: parseDiscountType(master['discount_type']?.toString()),
      discountValue: (master['discount_value'] as num?)?.toInt() ?? 0,
      maxDiscountAmount: (master['max_discount_amount'] as num?)?.toInt(),
      minTransaction: 0,
      expiryDate: expiryDate,
      isActive: master['is_active'] as bool? ?? true,
      isUsed: json['is_used'] as bool? ?? false,
      acquiredAt: acquiredAt,
    );
  }

  bool get isExpired =>
      !isUsed && expiryDate != null && DateTime.now().isAfter(expiryDate!);

  /// Voucher yang sudah diterima pengguna tetap berlaku hingga dipakai atau kedaluwarsa,
  /// terlepas dari status distribusi master (`vouchers.is_active`).
  bool get isAvailable => !isUsed && !isExpired;

  String get formattedExpiry {
    final expiry = expiryDate;
    if (expiry == null) {
      return AppI18n.t('voucher_tanpa_batas');
    }
    return AppI18n.t(
      'voucher_berlaku_hingga',
      params: {'date': AppDateFormatter.formatShortDate(expiry)},
    );
  }

  int calculateDiscount(int subtotal, {int? singleSessionFee}) {
    if (!isAvailable || subtotal <= 0 || subtotal < minTransaction) return 0;

    switch (discountType) {
      case VoucherDiscountType.fixedAmount:
        return discountValue > subtotal ? subtotal : discountValue;
      case VoucherDiscountType.freeSession:
        final sessionsCovered = discountValue <= 0 ? 1 : discountValue;
        final rawDiscount = singleSessionFee != null
            ? singleSessionFee * sessionsCovered
            : subtotal;
        return rawDiscount > subtotal ? subtotal : rawDiscount;
      case VoucherDiscountType.percentage:
        final rawDiscount = (subtotal * discountValue / 100).round();
        final capped =
            maxDiscountAmount != null && rawDiscount > maxDiscountAmount!
            ? maxDiscountAmount!
            : rawDiscount;
        return capped > subtotal ? subtotal : capped;
    }
  }

  String get formattedDiscountBadge {
    return switch (discountType) {
      VoucherDiscountType.percentage => '$discountValue%',
      VoucherDiscountType.freeSession => AppI18n.t(
        'voucher_badge_gratis',
        params: {'count': discountValue <= 0 ? 1 : discountValue},
      ),
      VoucherDiscountType.fixedAmount => CounselorDetail.formatRupiah(
        discountValue,
      ),
    };
  }

  Voucher copyWith({bool? isUsed, bool? isActive}) {
    return Voucher(
      id: id,
      voucherId: voucherId,
      code: code,
      title: title,
      description: description,
      discountType: discountType,
      discountValue: discountValue,
      maxDiscountAmount: maxDiscountAmount,
      minTransaction: minTransaction,
      expiryDate: expiryDate,
      isActive: isActive ?? this.isActive,
      isUsed: isUsed ?? this.isUsed,
      acquiredAt: acquiredAt,
    );
  }
}
