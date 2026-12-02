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
    this.bookedSlots = const [],
    this.reviews = const [],
  });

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

  /// Mengembalikan daftar [dailyTimeSlots] pada [date] yang memenuhi syarat minimal +24 jam.
  List<String> availableTimeSlotsForDate(
    DateTime date, {
    DateTime? referenceNow,
  }) {
    return dailyTimeSlots
        .where(
          (slot) =>
              isSlotWithinLeadTime(date, slot, referenceNow: referenceNow),
        )
        .toList();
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
