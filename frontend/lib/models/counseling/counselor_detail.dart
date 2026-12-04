/// Detail khusus konselor (`counselor_details`) yang berelasi 1-to-1 ke `users`
/// melalui [userId]. Menggantikan model `Counselor` lama.
library;

import 'counselor_review.dart';

class CounselorDetail {
  /// Daftar 5 blok slot waktu master per hari.
  static const List<String> masterTimeSlots = [
    '08:00 - 10:00',
    '10:00 - 12:00',
    '13:00 - 15:00',
    '15:00 - 17:00',
    '18:00 - 20:00',
  ];

  /// FK 1-to-1 ke `users.id`.
  final String userId;

  /// Profesi/gelar konselor (mis. 'Psikolog', 'Counselor', 'Therapist').
  final String professionTitle;

  /// Spesialisasi utama konselor.
  final String specialty;

  /// Bio singkat konselor yang tampil di profil & halaman booking klien.
  final String bio;

  /// Tarif default per sesi (dalam Rupiah).
  final int feePerSession;

  /// Status verifikasi yang diberikan oleh Admin (menampilkan centang biru).
  final bool isVerified;

  /// Rating rata-rata dan jumlah ulasan (dari tabel `counselor_reviews`).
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
    this.isVerified = false,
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
    bool? isVerified,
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
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      reviews: reviews ?? this.reviews,
      dailyTimeSlots: dailyTimeSlots ?? this.dailyTimeSlots,
      scheduleByDate: scheduleByDate ?? this.scheduleByDate,
      bookedSlots: bookedSlots ?? this.bookedSlots,
    );
  }

  factory CounselorDetail.fromJson(Map<String, dynamic> json) {
    return CounselorDetail(
      userId: json['user_id']?.toString() ?? '',
      professionTitle: json['profession_title'] ?? 'Konselor',
      specialty: json['specialty'] ?? '',
      bio: json['bio'] ?? '',
      feePerSession: (json['fee_per_session'] as num?)?.toInt() ?? 150000,
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'profession_title': professionTitle,
    'specialty': specialty,
    'bio': bio,
    'fee_per_session': feePerSession,
    'is_verified': isVerified,
  };
}
