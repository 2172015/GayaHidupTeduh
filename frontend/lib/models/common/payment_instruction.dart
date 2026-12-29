/// Model instruksi pembayaran Midtrans Core API (BCA VA & QRIS) beserta batas waktunya.
library;

import 'payment_method_type.dart';

class PaymentInstruction {
  final String transactionId;
  final PaymentMethodType paymentMethod;
  final String paymentStatus; // pending, paid, cancelled, failed, refunded
  final int totalPayment;
  final int discountAmount;
  final DateTime expiresAt;
  final String? vaNumber;
  final String? bank;
  final String? qrisUrl;
  final String? qrString;
  final String? midtransTransactionId;
  final String? midtransStatus;

  const PaymentInstruction({
    required this.transactionId,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.totalPayment,
    this.discountAmount = 0,
    required this.expiresAt,
    this.vaNumber,
    this.bank,
    this.qrisUrl,
    this.qrString,
    this.midtransTransactionId,
    this.midtransStatus,
  });

  bool get isPaid => paymentStatus.toLowerCase() == 'paid';
  bool get isPending => paymentStatus.toLowerCase() == 'pending';
  bool get isCancelledOrExpired =>
      paymentStatus.toLowerCase() == 'cancelled' ||
      paymentStatus.toLowerCase() == 'failed' ||
      (isPending && DateTime.now().isAfter(expiresAt));

  int get remainingSeconds {
    final diff = expiresAt.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  String get formattedVaNumber {
    final raw = (vaNumber ?? '').replaceAll(RegExp(r'\s+'), '');
    if (raw.isEmpty) return '-';
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }

  bool get hasInstruction =>
      (vaNumber != null && vaNumber!.trim().isNotEmpty) ||
      (qrisUrl != null && qrisUrl!.trim().isNotEmpty);

  factory PaymentInstruction.fromMap(Map<String, dynamic> map) {
    final meta = map['payment_metadata'] is Map<String, dynamic>
        ? map['payment_metadata'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final createdAt = DateTime.tryParse(map['created_at']?.toString() ?? '')
        ?.toLocal();
    final parsedExpiry =
        DateTime.tryParse(map['expires_at']?.toString() ?? '')?.toLocal() ??
        (createdAt ?? DateTime.now()).add(const Duration(minutes: 15));

    return PaymentInstruction(
      transactionId: (map['transaction_id'] ?? map['id'])?.toString() ?? '',
      paymentMethod: PaymentMethodType.fromDbValue(
        map['payment_method']?.toString(),
      ),
      paymentStatus: (map['payment_status']?.toString() ?? 'pending')
          .toLowerCase(),
      totalPayment: (map['total_payment'] as num?)?.toInt() ?? 0,
      discountAmount: (map['discount_amount'] as num?)?.toInt() ?? 0,
      expiresAt: parsedExpiry,
      vaNumber: meta['va_number']?.toString(),
      bank: meta['bank']?.toString(),
      qrisUrl: meta['qris_url']?.toString(),
      qrString: meta['qr_string']?.toString(),
      midtransTransactionId: meta['midtrans_transaction_id']?.toString(),
      midtransStatus: meta['midtrans_status']?.toString(),
    );
  }
}
