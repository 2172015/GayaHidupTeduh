/// Kontrak layanan, implementasi Supabase, dan implementasi mock untuk Mood Tracker.
library;

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../core/l10n/app_i18n.dart';
import '../core/utils/app_clock.dart';
import '../models/mood/mood_detail.dart';
import '../models/mood/mood_dimension.dart';
import '../models/mood/mood_record.dart';
import 'ai_summary_service.dart';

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
  /// dalam 1 kali query ringan.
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
  final AiSummaryService _aiSummaryService;

  SupabaseMoodService({
    SupabaseClient? client,
    AiSummaryService? aiSummaryService,
  }) : _client = client ?? SupabaseConfig.client,
       _aiSummaryService =
           aiSummaryService ?? SupabaseAiSummaryService(client: client);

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
        .eq('user_data_id', userId)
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
        .eq('user_data_id', userId)
        .eq('recorded_date', _toIsoDate(AppClock.now()))
        .maybeSingle();

    return row != null;
  }

  @override
  Future<MoodRecord> saveCheckIn({
    required String userId,
    required List<MoodDimension> dimensions,
    required Map<String, int> scoresByDimensionId,
  }) async {
    final today = _normalizeDate(AppClock.now());
    final isoDate = _toIsoDate(today);
    final alreadyExists = await hasCheckedInToday(userId);
    if (alreadyExists) {
      throw StateError(AppI18n.t('mood_galat_sudah_checkin'));
    }

    final insertedHeader = await _client
        .from('mood_records')
        .insert({
          'user_data_id': userId,
          'recorded_date': isoDate,
          'ai_summary': AiSummaryService.pendingMarker,
        })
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

    // Generate & simpan ringkasan AI Mood di background (non-blocking)
    unawaited(
      _aiSummaryService.generateMoodSummary(
        moodRecordCreatedAt: createdAtRaw,
        recordedDate: isoDate,
      ),
    );

    return MoodRecord(
      moodId: createdAtRaw,
      userId: userId,
      date: today,
      aiSummary: AiSummaryService.pendingMarker,
      details: details,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }

  @override
  Future<int> getCurrentStreak(String userId) async {
    if (userId.trim().isEmpty) return 0;

    final today = _normalizeDate(AppClock.now());

    final rows = await _client
        .from('mood_records')
        .select('recorded_date')
        .eq('user_data_id', userId)
        .lte('recorded_date', _toIsoDate(today))
        .order('recorded_date', ascending: false)
        .limit(90);

    final userDates = (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map((r) => DateTime.tryParse(r['recorded_date']?.toString() ?? ''))
        .whereType<DateTime>()
        .map(_normalizeDate)
        .toSet();

    if (userDates.isEmpty) return 0;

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
        .eq('user_data_id', userId)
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
        .eq('user_data_id', userId)
        .order('recorded_date', ascending: false);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(MoodRecord.fromJson)
        .toList();
  }
}
