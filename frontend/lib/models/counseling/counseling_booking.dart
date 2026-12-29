import '../common/payment_method_type.dart';
import 'booking_slot_item.dart';
import 'counseling_session_status.dart';
import 'counselor_note.dart';

class CounselingBooking {
  final String sessionId;
  final String userId;
  final List<BookingSlotItem> items;
  final Map<String, String> counselorMessages;
  final PaymentMethodType paymentMethod;
  final CounselingSessionStatus status;
  final String meetLink;
  final List<CounselorNote> notes;
  final int? userRating;
  final String? userReview;
  final DateTime createdAt;

  /// Metadata transaksi untuk pembayaran Midtrans & rincian biaya.
  final String? transactionId;
  final int discountAmount;
  final int? totalPayment;
  final DateTime? paymentExpiresAt;

  const CounselingBooking({
    required this.sessionId,
    required this.userId,
    required this.items,
    this.counselorMessages = const {},
    this.paymentMethod = PaymentMethodType.bcaVirtualAccount,
    this.status = CounselingSessionStatus.pendingPayment,
    this.meetLink = '',
    this.notes = const [],
    this.userRating,
    this.userReview,
    required this.createdAt,
    this.transactionId,
    this.discountAmount = 0,
    this.totalPayment,
    this.paymentExpiresAt,
  });

  bool get isMultiSession => items.length > 1;
  bool get hasMeetLink => meetLink.trim().isNotEmpty;
  bool get hasSubmittedReview =>
      userRating != null && userReview != null && userReview!.trim().isNotEmpty;

  BookingSlotItem get primaryItem => items.first;

  DateTime get sessionStartAt => primaryItem.startAt;
  DateTime get sessionEndAt => primaryItem.endAt;
  bool get isPastEndTime => DateTime.now().isAfter(sessionEndAt);

  /// Mail berubah menjadi *read-only* setelah melewati +48 jam dari akhir sesi
  /// (atau jika sesi dibatalkan).
  bool get isMailReadOnly {
    if (status == CounselingSessionStatus.cancelled) return true;
    return DateTime.now().isAfter(sessionEndAt.add(const Duration(hours: 48)));
  }

  /// Subtotal seluruh slot sesi sebelum diskon voucher.
  int get totalAmount => items.fold<int>(0, (sum, item) => sum + item.fee);

  /// Nominal akhir yang harus dibayar setelah dikurangi diskon voucher.
  int get payableAmount =>
      totalPayment ?? (totalAmount - discountAmount).clamp(0, totalAmount);

  bool get isPaymentExpired =>
      status == CounselingSessionStatus.pendingPayment &&
      paymentExpiresAt != null &&
      DateTime.now().isAfter(paymentExpiresAt!);

  CounselingBooking copyWith({
    String? sessionId,
    String? userId,
    List<BookingSlotItem>? items,
    Map<String, String>? counselorMessages,
    PaymentMethodType? paymentMethod,
    CounselingSessionStatus? status,
    String? meetLink,
    List<CounselorNote>? notes,
    int? userRating,
    String? userReview,
    DateTime? createdAt,
    String? transactionId,
    int? discountAmount,
    int? totalPayment,
    DateTime? paymentExpiresAt,
  }) {
    return CounselingBooking(
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      counselorMessages: counselorMessages ?? this.counselorMessages,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      meetLink: meetLink ?? this.meetLink,
      notes: notes ?? this.notes,
      userRating: userRating ?? this.userRating,
      userReview: userReview ?? this.userReview,
      createdAt: createdAt ?? this.createdAt,
      transactionId: transactionId ?? this.transactionId,
      discountAmount: discountAmount ?? this.discountAmount,
      totalPayment: totalPayment ?? this.totalPayment,
      paymentExpiresAt: paymentExpiresAt ?? this.paymentExpiresAt,
    );
  }
}
