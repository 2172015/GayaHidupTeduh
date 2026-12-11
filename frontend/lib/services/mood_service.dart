/// Kontrak layanan, implementasi Supabase, dan implementasi mock untuk Mood Tracker.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../core/l10n/app_i18n.dart';
import '../models/mood/mood_detail.dart';
import '../models/mood/mood_dimension.dart';
import '../models/mood/mood_record.dart';

/// Kontrak layanan CRUD untuk check-in suasana hati harian ([MoodRecord]),
/// dimensi aktif ([MoodDimension]), dan perhitungan *streak* Pohon Kehidupan.
abstract class MoodService {
  /// Mengambil daftar dimensi aktif dari master [MoodDimension].
  Future<List<MoodDimension>> getFormDimensions();

  /// Mengambil catatan mood milik [userId] pada tanggal kalender [date].
  Future<MoodRecord?> getRecordByDate(String userId, DateTime date);

  /// Memeriksa apakah [userId] sudah mengisi check-in untuk hari ini.
  Future<bool> hasCheckedInToday(String userId);

  /// Menyimpan check-in baru untuk hari ini (dibatasi 1 kali per hari).
  Future<MoodRecord> saveCheckIn({
    required String userId,
    required List<MoodDimension> dimensions,
    required Map<String, int> scoresByDimensionId,
  });

  /// Menghitung jumlah hari *streak* berturut-turut hingga hari ini.
  Future<int> getCurrentStreak(String userId);

  /// Mengambil kumpulan tanggal yang sudah memiliki check-in pada rentang [start]..[end]
  /// dalam 1 kali query ringan (untuk strip 7 hari di Beranda).
  Future<Set<DateTime>> getCheckedInDatesInRange(
    String userId,
    DateTime start,
    DateTime end,
  );

  /// Mengambil seluruh riwayat check-in milik [userId] terurut dari yang terbaru.
  Future<List<MoodRecord>> getHistory(String userId);
}

/// Implementasi Supabase-native untuk [MoodService]
/// (tabel `mood_dimensions`, `mood_records`, `mood_details`).
class SupabaseMoodService implements MoodService {
  final SupabaseClient _client;

  SupabaseMoodService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  DateTime _normalizeDate(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  String _toIsoDate(DateTime date) {
    final norm = _normalizeDate(date);
    final y = norm.year.toString().padLeft(4, '0');
    final m = norm.month.toString().padLeft(2, '0');
    final d = norm.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Future<List<MoodDimension>> getFormDimensions() async {
    final rows = await _client
        .from('mood_dimensions')
        .select()
        .eq('is_active', true)
        .order('id', ascending: true);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(MoodDimension.fromJson)
        .toList();
  }

  @override
  Future<MoodRecord?> getRecordByDate(String userId, DateTime date) async {
    if (userId.trim().isEmpty) return null;

    final row = await _client
        .from('mood_records')
        .select('*, mood_details(*, mood_dimensions(*))')
        .eq('profile_id', userId)
        .eq('recorded_date', _toIsoDate(date))
        .maybeSingle();

    if (row == null) return null;
    return MoodRecord.fromJson(row);
  }

  @override
  Future<bool> hasCheckedInToday(String userId) async {
    if (userId.trim().isEmpty) return false;

    final row = await _client
        .from('mood_records')
        .select('created_at')
        .eq('profile_id', userId)
        .eq('recorded_date', _toIsoDate(DateTime.now()))
        .maybeSingle();

    return row != null;
  }

  @override
  Future<MoodRecord> saveCheckIn({
    required String userId,
    required List<MoodDimension> dimensions,
    required Map<String, int> scoresByDimensionId,
  }) async {
    final today = _normalizeDate(DateTime.now());
    final alreadyExists = await hasCheckedInToday(userId);
    if (alreadyExists) {
      throw StateError(AppI18n.t('mood_galat_sudah_checkin'));
    }

    final insertedHeader = await _client
        .from('mood_records')
        .insert({'profile_id': userId, 'recorded_date': _toIsoDate(today)})
        .select()
        .single();

    final createdAtRaw = insertedHeader['created_at'].toString();
    final createdAt = DateTime.parse(createdAtRaw);

    final detailPayloads = <Map<String, dynamic>>[];
    final details = <MoodDetail>[];

    for (final dim in dimensions) {
      final score = (scoresByDimensionId[dim.dimensionId] ?? 3).clamp(
        1,
        dim.maxScore,
      );
      detailPayloads.add({
        'mood_record_created_at': createdAtRaw,
        'mood_dimension_id': dim.dimensionId,
        'score': score,
      });
      details.add(
        MoodDetail(
          detailId: '${createdAtRaw}_${dim.dimensionId}',
          moodId: createdAtRaw,
          dimensionId: dim.dimensionId,
          dimension: dim,
          score: score,
        ),
      );
    }

    if (detailPayloads.isNotEmpty) {
      await _client.from('mood_details').insert(detailPayloads);
    }

    return MoodRecord(
      moodId: createdAtRaw,
      userId: userId,
      date: today,
      aiSummary: insertedHeader['ai_summary']?.toString(),
      details: details,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  @override
  Future<int> getCurrentStreak(String userId) async {
    if (userId.trim().isEmpty) return 0;

    final rows = await _client
        .from('mood_records')
        .select('recorded_date')
        .eq('profile_id', userId)
        .order('recorded_date', ascending: false)
        .limit(90);

    final userDates = (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map((r) => DateTime.tryParse(r['recorded_date']?.toString() ?? ''))
        .whereType<DateTime>()
        .map(_normalizeDate)
        .toSet();

    if (userDates.isEmpty) return 0;

    final today = _normalizeDate(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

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
  Future<Set<DateTime>> getCheckedInDatesInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    if (userId.trim().isEmpty) return {};

    final rows = await _client
        .from('mood_records')
        .select('recorded_date')
        .eq('profile_id', userId)
        .gte('recorded_date', _toIsoDate(start))
        .lte('recorded_date', _toIsoDate(end));

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map((r) => DateTime.tryParse(r['recorded_date']?.toString() ?? ''))
        .whereType<DateTime>()
        .map(_normalizeDate)
        .toSet();
  }

  @override
  Future<List<MoodRecord>> getHistory(String userId) async {
    if (userId.trim().isEmpty) return [];

    final rows = await _client
        .from('mood_records')
        .select('*, mood_details(*, mood_dimensions(*))')
        .eq('profile_id', userId)
        .order('recorded_date', ascending: false);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(MoodRecord.fromJson)
        .toList();
  }
}

/// Implementasi mock [MoodService] untuk kebutuhan pengembangan lokal.
class MockMoodService implements MoodService {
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
          score: (scoreMap[dim.dimensionId] ?? 3).clamp(1, dim.maxScore),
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
          'bahagia': 4,
          'tenang': 4,
          'puas': 4,
          'energi': 3,
          'cemas': 2,
          'marah': 1,
          'sedih': 1,
        }),
        createdAt: yesterday.add(const Duration(hours: 20)),
        updatedAt: yesterday.add(const Duration(hours: 20)),
      ),
      MoodRecord(
        moodId: twoDaysAgoMoodId,
        userId: '278392',
        date: twoDaysAgo,
        details: buildDetails(twoDaysAgoMoodId, const {
          'bahagia': 3,
          'tenang': 3,
          'puas': 3,
          'energi': 2,
          'cemas': 3,
          'marah': 2,
          'sedih': 3,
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
      throw StateError(AppI18n.t('mood_galat_sudah_checkin'));
    }

    final newMoodId = 'MOOD-$userId-${today.millisecondsSinceEpoch}';
    final details = dimensions.map((dim) {
      final rawScore = scoresByDimensionId[dim.dimensionId] ?? 3;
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
  Future<Set<DateTime>> getCheckedInDatesInRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final normStart = _normalizeDate(start);
    final normEnd = _normalizeDate(end);
    return _records
        .where((r) {
          if (r.userId != userId) return false;
          final d = _normalizeDate(r.date);
          return !d.isBefore(normStart) && !d.isAfter(normEnd);
        })
        .map((r) => _normalizeDate(r.date))
        .toSet();
  }

  @override
  Future<List<MoodRecord>> getHistory(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final userRecords = _records.where((r) => r.userId == userId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return userRecords;
  }
}
