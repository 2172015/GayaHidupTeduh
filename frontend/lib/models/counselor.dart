import 'counselor_review.dart';

class Counselor {
  /// Daftar 5 blok slot waktu master per hari (durasi masing-masing 2 jam,
  /// mengecualikan jam istirahat 12:00–13:00 dan 17:00–18:00).
  static const List<String> masterTimeSlots = [
    '08:00 - 10:00',
    '10:00 - 12:00',
    '13:00 - 15:00',
    '15:00 - 17:00',
    '18:00 - 20:00',
  ];

  final String id;
  final String name;
  final String role;
  final String specialty;
  final String bio;
  final String avatarAsset;
  final double rating;
  final int reviewCount;
  final int feePerSession;
  final List<String> dailyTimeSlots;

  /// Jadwal kustom per tanggal dengan kunci `'yyyy-MM-dd'`.
  /// Jika tanggal tertentu tidak ada di map ini, fallback ke [dailyTimeSlots].
  final Map<String, List<String>> scheduleByDate;

  final List<String> bookedSlots;
  final List<CounselorReview> reviews;

  const Counselor({
    required this.id,
    required this.name,
    required this.role,
    required this.specialty,
    required this.bio,
    required this.avatarAsset,
    required this.rating,
    required this.reviewCount,
    required this.feePerSession,
    this.dailyTimeSlots = masterTimeSlots,
    this.scheduleByDate = const {},
    this.bookedSlots = const [],
    this.reviews = const [],
  });

  /// Mengubah [DateTime] menjadi kunci string `'yyyy-MM-dd'`.
  static String dateKey(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString();
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Mengambil daftar slot yang dibuka konselor pada tanggal tertentu.
  List<String> slotsForDate(DateTime date) {
    final key = dateKey(date);
    if (scheduleByDate.containsKey(key)) {
      return scheduleByDate[key]!;
    }
    return dailyTimeSlots;
  }

  bool isSlotBooked(String timeSlot) => bookedSlots.contains(timeSlot);

  /// Tanggal terawal yang dapat dipesan (besok, mengikuti aturan minimal +24 jam).
  static DateTime earliestBookableDate([DateTime? referenceNow]) {
    final now = (referenceNow ?? DateTime.now()).toLocal();
    return DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
  }

  /// Mengonversi tanggal kalender dan label rentang slot (contoh: `'08:00 - 10:00'`)
  /// menjadi [DateTime] lokal waktu mulai sesi untuk validasi batas +24 jam.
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

  /// Mengecek apakah slot memenuhi batas minimal pemesanan 24 jam sebelum sesi dimulai.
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

  /// Mengembalikan daftar slot yang dibuka konselor pada [date] dan memenuhi syarat minimal +24 jam.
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

  Counselor copyWith({
    String? id,
    String? name,
    String? role,
    String? specialty,
    String? bio,
    String? avatarAsset,
    double? rating,
    int? reviewCount,
    int? feePerSession,
    List<String>? dailyTimeSlots,
    Map<String, List<String>>? scheduleByDate,
    List<String>? bookedSlots,
    List<CounselorReview>? reviews,
  }) {
    return Counselor(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      specialty: specialty ?? this.specialty,
      bio: bio ?? this.bio,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      feePerSession: feePerSession ?? this.feePerSession,
      dailyTimeSlots: dailyTimeSlots ?? this.dailyTimeSlots,
      scheduleByDate: scheduleByDate ?? this.scheduleByDate,
      bookedSlots: bookedSlots ?? this.bookedSlots,
      reviews: reviews ?? this.reviews,
    );
  }

  String get formattedFeePerSession =>
      '${formatRupiah(feePerSession)} / session';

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
}
