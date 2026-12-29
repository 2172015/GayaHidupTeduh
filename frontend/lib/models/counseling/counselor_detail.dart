/// Detail khusus konselor (`counselor_details`) yang berelasi 1-to-1 ke `user_data`
/// melalui [userId], dilengkapi status verifikasi turunan dari view.
library;

import 'counselor_review.dart';
import 'verification_doc.dart';

class CounselorDetail {
  /// Daftar 5 blok slot waktu master per hari.
  static const List<String> masterTimeSlots = [
    '08:00 - 10:00',
    '10:00 - 12:00',
    '13:00 - 15:00',
    '15:00 - 17:00',
    '18:00 - 20:00',
  ];

  /// FK 1-to-1 ke `user_data.id`.
  final String userId;

  /// Profesi/gelar konselor (mis. 'Psikolog Klinis', 'Konselor', 'Therapist').
  final String professionTitle;

  /// Spesialisasi utama konselor.
  final String specialty;

  /// Bio singkat konselor yang tampil di profil & halaman booking klien.
  final String bio;

  /// Tarif default per sesi (dalam Rupiah).
  final int feePerSession;

  /// Status verifikasi turunan dari `counselor_verification_status_view` / `counselor_ratings_view`.
  final CounselorVerificationStatus verificationStatus;

  /// Batas akhir masa tenggang status terverifikasi (akhir bulan 23:59:59 WIB)
  /// yang dihitung otomatis dari `verification_requests.created_at`.
  final DateTime? verifiedGraceUntil;

  /// Catatan opsional dari Admin pada `verification_reviews` terbaru.
  final String? verificationNote;

  /// ID pengajuan verifikasi terbaru (`verification_requests.id`).
  final String? latestVerificationRequestId;

  /// Nama Admin yang terakhir meninjau pengajuan verifikasi.
  final String? latestReviewedByAdminName;

  /// Waktu peninjauan verifikasi terakhir.
  final DateTime? latestReviewedAt;

  /// Status terverifikasi efektif (menampilkan centang biru).
  bool get isVerified =>
      verificationStatus == CounselorVerificationStatus.verified ||
      (verificationStatus == CounselorVerificationStatus.pending &&
          verifiedGraceUntil != null &&
          DateTime.now().isBefore(verifiedGraceUntil!));

  /// Rating rata-rata dan jumlah ulasan.
  final double rating;
  final int reviewCount;
  final List<CounselorReview> reviews;

  /// Slot harian & kustomisasi jadwal per tanggal ('yyyy-MM-dd').
  final List<String> dailyTimeSlots;
  final Map<String, List<String>> scheduleByDate;
  final List<String> bookedSlots;

  const CounselorDetail({
    required this.userId,
    required this.professionTitle,
    required this.specialty,
    required this.bio,
    required this.feePerSession,
    this.verificationStatus = CounselorVerificationStatus.unverified,
    this.verifiedGraceUntil,
    this.verificationNote,
    this.latestVerificationRequestId,
    this.latestReviewedByAdminName,
    this.latestReviewedAt,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.reviews = const [],
    this.dailyTimeSlots = masterTimeSlots,
    this.scheduleByDate = const {},
    this.bookedSlots = const [],
  });

  static String dateKey(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString();
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Tanggal terawal yang dapat dipesan (besok, mengikuti aturan minimal +24 jam).
  static DateTime earliestBookableDate([DateTime? referenceNow]) {
    final now = (referenceNow ?? DateTime.now()).toLocal();
    return DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
  }

  static DateTime parseSlotDateTime(DateTime date, String timeSlot) {
    final localDate = date.toLocal();
    final startSegment = timeSlot.split('-').first.trim();
    final parts = startSegment.split(' ');
    final timeParts = parts.first.split(':');
    int hour = int.tryParse(timeParts.first) ?? 8;
    final int minute = timeParts.length > 1
        ? (int.tryParse(timeParts[1]) ?? 0)
        : 0;
    final period = parts.length > 1 ? parts[1].toUpperCase() : '';

    if (period == 'PM' && hour < 12) {
      hour += 12;
    }

    return DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
      hour,
      minute,
    );
  }

  static String formatRupiah(int amount) {
    final raw = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(raw[i]);
    }
    return 'Rp ${buffer.toString()}';
  }

  String get formattedFeePerSession => '${formatRupiah(feePerSession)} / sesi';

  List<String> slotsForDate(DateTime date) {
    final key = dateKey(date);
    if (scheduleByDate.containsKey(key)) {
      return scheduleByDate[key]!;
    }
    return dailyTimeSlots;
  }

  bool isSlotBooked(String timeSlot) => bookedSlots.contains(timeSlot);

  bool isSlotWithinLeadTime(
    DateTime date,
    String timeSlot, {
    DateTime? referenceNow,
  }) {
    final now = (referenceNow ?? DateTime.now()).toLocal();
    final cutoff = now.add(const Duration(hours: 24));
    final slotDateTime = parseSlotDateTime(date, timeSlot);
    return !slotDateTime.isBefore(cutoff);
  }

  List<String> availableTimeSlotsForDate(
    DateTime date, {
    DateTime? referenceNow,
  }) {
    return slotsForDate(date)
        .where(
          (slot) =>
              !isSlotBooked(slot) &&
              isSlotWithinLeadTime(date, slot, referenceNow: referenceNow),
        )
        .toList();
  }

  CounselorDetail copyWith({
    String? userId,
    String? professionTitle,
    String? specialty,
    String? bio,
    int? feePerSession,
    CounselorVerificationStatus? verificationStatus,
    DateTime? verifiedGraceUntil,
    bool clearVerifiedGraceUntil = false,
    String? verificationNote,
    bool clearVerificationNote = false,
    String? latestVerificationRequestId,
    String? latestReviewedByAdminName,
    DateTime? latestReviewedAt,
    double? rating,
    int? reviewCount,
    List<CounselorReview>? reviews,
    List<String>? dailyTimeSlots,
    Map<String, List<String>>? scheduleByDate,
    List<String>? bookedSlots,
  }) {
    return CounselorDetail(
      userId: userId ?? this.userId,
      professionTitle: professionTitle ?? this.professionTitle,
      specialty: specialty ?? this.specialty,
      bio: bio ?? this.bio,
      feePerSession: feePerSession ?? this.feePerSession,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verifiedGraceUntil: clearVerifiedGraceUntil
          ? null
          : (verifiedGraceUntil ?? this.verifiedGraceUntil),
      verificationNote: clearVerificationNote
          ? null
          : (verificationNote ?? this.verificationNote),
      latestVerificationRequestId:
          latestVerificationRequestId ?? this.latestVerificationRequestId,
      latestReviewedByAdminName:
          latestReviewedByAdminName ?? this.latestReviewedByAdminName,
      latestReviewedAt: latestReviewedAt ?? this.latestReviewedAt,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      reviews: reviews ?? this.reviews,
      dailyTimeSlots: dailyTimeSlots ?? this.dailyTimeSlots,
      scheduleByDate: scheduleByDate ?? this.scheduleByDate,
      bookedSlots: bookedSlots ?? this.bookedSlots,
    );
  }

  factory CounselorDetail.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['verification_status']?.toString();
    final parsedStatus = (rawStatus != null && rawStatus.trim().isNotEmpty)
        ? CounselorVerificationStatus.fromDbValue(rawStatus)
        : ((json['is_verified'] == true || json['is_verified'] == 1)
              ? CounselorVerificationStatus.verified
              : CounselorVerificationStatus.unverified);

    return CounselorDetail(
      userId: (json['user_data_id'] ?? json['user_id'])?.toString() ?? '',
      professionTitle:
          json['profession_title']?.toString().trim() ?? 'Counselor',
      specialty: json['specialty']?.toString().trim() ?? '',
      bio: json['bio']?.toString() ?? '',
      feePerSession:
          ((json['default_fee'] ?? json['fee_per_session']) as num?)?.toInt() ??
          150000,
      verificationStatus: parsedStatus,
      verifiedGraceUntil: DateTime.tryParse(
        json['verified_grace_until']?.toString() ?? '',
      )?.toLocal(),
      verificationNote: json['verification_note']?.toString(),
      latestVerificationRequestId: json['latest_request_id']?.toString(),
      latestReviewedByAdminName: json['latest_review_admin_name']?.toString(),
      latestReviewedAt: DateTime.tryParse(
        json['latest_reviewed_at']?.toString() ?? '',
      )?.toLocal(),
      rating:
          ((json['average_rating'] ?? json['rating']) as num?)?.toDouble() ??
          0.0,
      reviewCount:
          ((json['total_reviews'] ?? json['review_count']) as num?)?.toInt() ??
          0,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_data_id': userId,
    'profession_title': professionTitle,
    'specialty': specialty,
    'default_fee': feePerSession,
  };
}
