/// Layanan pemanggilan Supabase Edge Function `ai-summary` (Gemini) untuk Diary & Mood Tracker.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';

enum AiSummaryTarget { diary, mood }

class AiSummaryUpdateEvent {
  final AiSummaryTarget target;
  final String recordId;
  final String? summary;

  const AiSummaryUpdateEvent({
    required this.target,
    required this.recordId,
    required this.summary,
  });
}

abstract class AiSummaryService {
  static const String pendingMarker = 'pending';
  static const Duration _maxPendingAge = Duration(minutes: 3);

  static final StreamController<AiSummaryUpdateEvent> _updateController =
      StreamController<AiSummaryUpdateEvent>.broadcast();

  /// Stream global untuk memberi tahu UI begitu ringkasan AI latar belakang selesai.
  static Stream<AiSummaryUpdateEvent> get onSummaryUpdated =>
      _updateController.stream;

  static void notifySummaryUpdated(AiSummaryUpdateEvent event) {
    if (!_updateController.isClosed) {
      _updateController.add(event);
    }
  }

  /// Mengembalikan `true` jika `ai_summary` sedang diproses (`pending`)
  /// dan belum melewati batas waktu aman [_maxPendingAge].
  static bool isPending(String? value, {DateTime? referenceTime}) {
    if (value?.trim().toLowerCase() != pendingMarker) return false;
    if (referenceTime != null) {
      final age = DateTime.now().difference(referenceTime.toLocal());
      if (age > _maxPendingAge) return false;
    }
    return true;
  }

  /// Mengembalikan `true` jika `ai_summary` berisi ringkasan final (bukan kosong / `pending`).
  static bool hasCompletedSummary(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isNotEmpty && trimmed.toLowerCase() != pendingMarker;
  }

  /// Menghasilkan & menyimpan ringkasan AI untuk 1 halaman diary (syarat >= 2 aspek terisi).
  Future<String?> generateDiarySummary({required String diaryCreatedAt});

  /// Menghasilkan & menyimpan ringkasan AI untuk 1 check-in mood harian.
  Future<String?> generateMoodSummary({
    required String moodRecordCreatedAt,
    required String recordedDate,
  });
}

class SupabaseAiSummaryService implements AiSummaryService {
  static const String _edgeFunctionName = 'ai-summary';

  final SupabaseClient _client;

  SupabaseAiSummaryService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    return const <String, dynamic>{};
  }

  @override
  Future<String?> generateDiarySummary({required String diaryCreatedAt}) async {
    if (diaryCreatedAt.trim().isEmpty) return null;
    String? resolvedSummary;
    try {
      final res = await _client.functions.invoke(
        _edgeFunctionName,
        body: {'type': 'diary', 'diary_created_at': diaryCreatedAt},
      );
      final data = _asMap(res.data);
      if (res.status >= 400 || data['error'] != null) {
        debugPrint('SupabaseAiSummaryService diary error: ${data['error']}');
        return null;
      }
      final summary = data['ai_summary']?.toString().trim();
      resolvedSummary = (summary == null || summary.isEmpty) ? null : summary;
      return resolvedSummary;
    } on FunctionException catch (e) {
      debugPrint(
        'SupabaseAiSummaryService diary FunctionException '
        '(${e.status}): ${e.details}',
      );
      return null;
    } catch (e) {
      debugPrint('SupabaseAiSummaryService diary exception: $e');
      return null;
    } finally {
      AiSummaryService.notifySummaryUpdated(
        AiSummaryUpdateEvent(
          target: AiSummaryTarget.diary,
          recordId: diaryCreatedAt,
          summary: resolvedSummary,
        ),
      );
    }
  }

  @override
  Future<String?> generateMoodSummary({
    required String moodRecordCreatedAt,
    required String recordedDate,
  }) async {
    if (moodRecordCreatedAt.trim().isEmpty && recordedDate.trim().isEmpty) {
      return null;
    }
    String? resolvedSummary;
    try {
      final res = await _client.functions.invoke(
        _edgeFunctionName,
        body: {
          'type': 'mood',
          'mood_record_created_at': moodRecordCreatedAt,
          'recorded_date': recordedDate,
        },
      );
      final data = _asMap(res.data);
      if (res.status >= 400 || data['error'] != null) {
        debugPrint('SupabaseAiSummaryService mood error: ${data['error']}');
        return null;
      }
      final summary = data['ai_summary']?.toString().trim();
      resolvedSummary = (summary == null || summary.isEmpty) ? null : summary;
      return resolvedSummary;
    } on FunctionException catch (e) {
      debugPrint(
        'SupabaseAiSummaryService mood FunctionException '
        '(${e.status}): ${e.details}',
      );
      return null;
    } catch (e) {
      debugPrint('SupabaseAiSummaryService mood exception: $e');
      return null;
    } finally {
      AiSummaryService.notifySummaryUpdated(
        AiSummaryUpdateEvent(
          target: AiSummaryTarget.mood,
          recordId: moodRecordCreatedAt,
          summary: resolvedSummary,
        ),
      );
    }
  }
}
