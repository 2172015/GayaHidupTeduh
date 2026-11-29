/// Kontrak layanan dan implementasi mock untuk pengelolaan data Mood Tracker.
library;

import '../models/mood_detail.dart';
import '../models/mood_dimension.dart';
import '../models/mood_record.dart';

/// Kontrak layanan CRUD untuk check-in suasana hati harian ([MoodRecord]),
/// dimensi aktif ([MoodDimension]), dan perhitungan *streak* Pohon Kehidupan.
abstract class MoodService {
  /// Mengambil daftar dimensi aktif berdasarkan [MoodDimension.activeDimensionIds].
  Future<List<MoodDimension>> getFormDimensions();

  /// Mengambil catatan mood milik [userId] pada tanggal kalender [date].
  Future<MoodRecord?> getRecordByDate(String userId, DateTime date);

  /// Memeriksa apakah [userId] sudah mengisi check-in untuk hari ini.
  Future<bool> hasCheckedInToday(String userId);

  /// Menyimpan check-in baru untuk hari ini (dibatasi 1 kali per hari,
  /// tidak dapat menyunting check-in lama maupun mengisi tanggal masa depan).
  Future<MoodRecord> saveCheckIn({
    required String userId,
    required List<MoodDimension> dimensions,
    required Map<String, int> scoresByDimensionId,
  });

  /// Menghitung jumlah hari *streak* berturut-turut hingga hari ini.
  ///
  /// Jika pengguna melewatkan check-in kemarin dan melewati pukul `00:00`
  /// hari ini, *streak* otomatis ter-reset menjadi `0`.
  Future<int> getCurrentStreak(String userId);

  /// Mengambil seluruh riwayat check-in milik [userId] terurut dari yang terbaru.
  Future<List<MoodRecord>> getHistory(String userId);
}

/// Implementasi mock [MoodService] untuk kebutuhan pengembangan lokal.
class MockMoodService implements MoodService {
  /// Master dimensi emosi yang tersedia di sistem.
  final List<MoodDimension> _masterDimensions = List<MoodDimension>.from(
    MoodDimension.defaultMasterDimensions,
  );

  static final List<MoodRecord> _records = _seedDummyRecords();

  static List<MoodRecord> _seedDummyRecords() {
    final dims = MoodDimension.defaultMasterDimensions;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    List<MoodDetail> buildDetails(String moodId, Map<String, int> scoreMap) {
      return dims.map((dim) {
        return MoodDetail(
          detailId: '${moodId}_${dim.dimensionId}',
          moodId: moodId,
          dimensionId: dim.dimensionId,
          dimension: dim,
          score: (scoreMap[dim.dimensionId] ?? 5).clamp(1, dim.maxScore),
        );
      }).toList();
    }

    const yesterdayMoodId = 'MOOD-278392-YESTERDAY';
    const twoDaysAgoMoodId = 'MOOD-278392-2DAYSAGO';

    return [
      MoodRecord(
        moodId: yesterdayMoodId,
        userId: '278392',
        date: yesterday,
        details: buildDetails(yesterdayMoodId, const {
          'bahagia': 7,
          'tenang': 8,
          'puas': 7,
          'energi': 6,
          'cemas': 3,
          'marah': 2,
          'sedih': 2,
        }),
        createdAt: yesterday.add(const Duration(hours: 20)),
        updatedAt: yesterday.add(const Duration(hours: 20)),
      ),
      MoodRecord(
        moodId: twoDaysAgoMoodId,
        userId: '278392',
        date: twoDaysAgo,
        details: buildDetails(twoDaysAgoMoodId, const {
          'bahagia': 5,
          'tenang': 6,
          'puas': 5,
          'energi': 4,
          'cemas': 6,
          'marah': 4,
          'sedih': 5,
        }),
        createdAt: twoDaysAgo.add(const Duration(hours: 19)),
        updatedAt: twoDaysAgo.add(const Duration(hours: 19)),
      ),
    ];
  }

  DateTime _normalizeDate(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    final normA = _normalizeDate(a);
    final normB = _normalizeDate(b);
    return normA.year == normB.year &&
        normA.month == normB.month &&
        normA.day == normB.day;
  }

  @override
  Future<List<MoodDimension>> getFormDimensions() async {
    await Future.delayed(const Duration(milliseconds: 100));
    final byId = {
      for (final dim in _masterDimensions)
        if (dim.isActive) dim.dimensionId: dim,
    };

    final resolved = <MoodDimension>[];
    for (final id in MoodDimension.activeDimensionIds) {
      final matched = byId[id];
      if (matched != null) {
        resolved.add(matched);
      }
    }
    return resolved;
  }

  @override
  Future<MoodRecord?> getRecordByDate(String userId, DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 180));
    for (final record in _records) {
      if (record.userId == userId && _isSameDay(record.date, date)) {
        return record;
      }
    }
    return null;
  }

  @override
  Future<bool> hasCheckedInToday(String userId) async {
    final todayRecord = await getRecordByDate(userId, DateTime.now());
    return todayRecord != null;
  }

  @override
  Future<MoodRecord> saveCheckIn({
    required String userId,
    required List<MoodDimension> dimensions,
    required Map<String, int> scoresByDimensionId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final now = DateTime.now();
    final today = _normalizeDate(now);

    final alreadyExists = _records.any(
      (r) => r.userId == userId && _isSameDay(r.date, today),
    );
    if (alreadyExists) {
      throw StateError(
        'Check-in mood hari ini sudah tersimpan dan tidak dapat diubah kembali.',
      );
    }

    final newMoodId = 'MOOD-$userId-${today.millisecondsSinceEpoch}';
    final details = dimensions.map((dim) {
      final rawScore = scoresByDimensionId[dim.dimensionId] ?? 5;
      return MoodDetail(
        detailId: '${newMoodId}_${dim.dimensionId}',
        moodId: newMoodId,
        dimensionId: dim.dimensionId,
        dimension: dim,
        score: rawScore.clamp(1, dim.maxScore),
      );
    }).toList();

    final newRecord = MoodRecord(
      moodId: newMoodId,
      userId: userId,
      date: today,
      details: details,
      createdAt: now,
      updatedAt: now,
    );

    _records.add(newRecord);
    return newRecord;
  }

  @override
  Future<int> getCurrentStreak(String userId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final userDates = _records
        .where((r) => r.userId == userId)
        .map((r) => _normalizeDate(r.date))
        .toSet();

    if (userDates.isEmpty) return 0;

    final today = _normalizeDate(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    // Jika hari ini belum check-in dan kemarin juga terlewat (lewat 00:00), reset ke 0
    DateTime cursor;
    if (userDates.contains(today)) {
      cursor = today;
    } else if (userDates.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    int streak = 0;
    while (userDates.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  @override
  Future<List<MoodRecord>> getHistory(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final userRecords = _records.where((r) => r.userId == userId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return userRecords;
  }
}
