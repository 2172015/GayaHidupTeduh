/// Kontrak layanan, implementasi Supabase, dan implementasi mock untuk Diary.
library;

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../core/l10n/app_i18n.dart';
import '../core/utils/app_clock.dart';
import '../models/diary/diary.dart';
import '../models/diary/diary_aspect.dart';
import '../models/diary/diary_detail.dart';
import 'ai_summary_service.dart';

/// Kontrak layanan CRUD untuk halaman [Diary], relasi [DiaryDetail],
/// serta pengambilan daftar aspek aktif dari master [DiaryAspect].
abstract class DiaryService {
  static const int minAspectsForAiSummary = 2;
  static const int minCharsPerAspect = 20;

  /// Mengambil daftar aspek yang aktif untuk pembuatan halaman baru.
  Future<List<DiaryAspect>> getFormAspects();

  /// Mengambil seluruh halaman diary aktif milik [userId] terurut dari yang terbaru.
  Future<List<Diary>> getDiaries(String userId);

  /// Membuat halaman diary baru beserta isi refleksi per aspek ([aspectContents]).
  Future<Diary> createDiary({
    required String userId,
    required String title,
    required List<DiaryAspect> aspects,
    required Map<String, String> aspectContents,
  });

  /// Memperbarui judul dan isi refleksi pada halaman [diary] yang masih berada
  /// di hari pembuatannya (sebelum pukul 23:59 waktu lokal).
  Future<Diary> updateDiary(Diary diary);

  /// Menghapus halaman diary berdasarkan [diaryId].
  Future<void> deleteDiary(String diaryId);
}

/// Implementasi Supabase-native untuk [DiaryService]
/// (tabel `diary_aspects`, `diaries`, `diary_details`).
class SupabaseDiaryService implements DiaryService {
  final SupabaseClient _client;
  final AiSummaryService _aiSummaryService;

  SupabaseDiaryService({
    SupabaseClient? client,
    AiSummaryService? aiSummaryService,
  }) : _client = client ?? SupabaseConfig.client,
       _aiSummaryService =
           aiSummaryService ?? SupabaseAiSummaryService(client: client);

  @override
  Future<List<DiaryAspect>> getFormAspects() async {
    final rows = await _client
        .from('diary_aspects')
        .select()
        .eq('is_active', true)
        .order('id', ascending: true);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(DiaryAspect.fromJson)
        .toList();
  }

  @override
  Future<List<Diary>> getDiaries(String userId) async {
    if (userId.trim().isEmpty) return [];

    final activeAspects = await getFormAspects();
    final rows = await _client
        .from('diaries')
        .select('*, diary_details(*, diary_aspects(*))')
        .eq('user_data_id', userId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>).whereType<Map<String, dynamic>>().map((row) {
      final parsed = Diary.fromJson(row);
      final detailByAspectId = {for (final d in parsed.details) d.aspectId: d};

      // Lengkapi aspek aktif yang belum punya baris di diary_details
      // agar indikator "aspek yang belum terisi" selalu akurat
      final mergedDetails = <DiaryDetail>[];
      final seenAspectIds = <String>{};

      for (final aspect in activeAspects) {
        seenAspectIds.add(aspect.aspectId);
        final existing = detailByAspectId[aspect.aspectId];
        if (existing != null) {
          mergedDetails.add(existing);
        } else {
          mergedDetails.add(
            DiaryDetail(
              detailId: '${parsed.diaryId}_${aspect.aspectId}',
              diaryId: parsed.diaryId,
              aspectId: aspect.aspectId,
              aspect: aspect,
              content: null,
              updatedAt: parsed.updatedAt,
            ),
          );
        }
      }

      // Pertahankan juga aspek lama/nonaktif yang sudah pernah diisi
      for (final detail in parsed.details) {
        if (!seenAspectIds.contains(detail.aspectId)) {
          mergedDetails.add(detail);
        }
      }

      return parsed.copyWith(details: mergedDetails);
    }).toList();
  }

  @override
  Future<Diary> createDiary({
    required String userId,
    required String title,
    required List<DiaryAspect> aspects,
    required Map<String, String> aspectContents,
  }) async {
    final filledCount = aspects.where((aspect) {
      final rawText = aspectContents[aspect.aspectId]?.trim() ?? '';
      return rawText.isNotEmpty;
    }).length;
    final shouldGenerateAi = filledCount >= DiaryService.minAspectsForAiSummary;
    final initialSummary = shouldGenerateAi
        ? AiSummaryService.pendingMarker
        : null;

    final insertedHeader = await _client
        .from('diaries')
        .insert({
          'created_at': AppClock.utcNow().toIso8601String(),
          'user_data_id': userId,
          'title': title.trim(),
          'ai_summary': initialSummary,
        })
        .select()
        .single();

    final createdAtRaw = insertedHeader['created_at'].toString();
    final createdAt = DateTime.parse(createdAtRaw);
    final updatedAt = insertedHeader['updated_at'] != null
        ? DateTime.parse(insertedHeader['updated_at'].toString())
        : createdAt;

    final detailPayloads = <Map<String, dynamic>>[];
    final details = <DiaryDetail>[];

    for (final aspect in aspects) {
      final rawText = aspectContents[aspect.aspectId]?.trim();
      final content = (rawText == null || rawText.isEmpty) ? null : rawText;

      detailPayloads.add({
        'diary_created_at': createdAtRaw,
        'diary_aspect_id': aspect.aspectId,
        'content': content,
      });

      details.add(
        DiaryDetail(
          detailId: '${createdAtRaw}_${aspect.aspectId}',
          diaryId: createdAtRaw,
          aspectId: aspect.aspectId,
          aspect: aspect,
          content: content,
          updatedAt: updatedAt,
        ),
      );
    }

    if (detailPayloads.isNotEmpty) {
      await _client.from('diary_details').insert(detailPayloads);
    }

    // Jalankan pembuatan ringkasan AI di background (non-blocking)
    if (shouldGenerateAi) {
      unawaited(
        _aiSummaryService.generateDiarySummary(diaryCreatedAt: createdAtRaw),
      );
    }

    return Diary(
      diaryId: createdAtRaw,
      userId: userId,
      title: title.trim(),
      aiSummary: initialSummary,
      details: details,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<Diary> updateDiary(Diary diary) async {
    if (!diary.canEdit) {
      throw StateError(AppI18n.t('diary_galat_batas_edit'));
    }

    final filledCount = diary.details.where((d) => d.isFilled).length;
    final shouldGenerateAi = filledCount >= DiaryService.minAspectsForAiSummary;
    final nextSummary = shouldGenerateAi
        ? AiSummaryService.pendingMarker
        : null;

    final updatedHeader = await _client
        .from('diaries')
        .update({'title': diary.title.trim(), 'ai_summary': nextSummary})
        .eq('created_at', diary.diaryId)
        .eq('user_data_id', diary.userId)
        .select()
        .single();

    final detailPayloads = diary.details.map((detail) {
      final rawText = detail.content?.trim();
      return {
        'diary_created_at': diary.diaryId,
        'diary_aspect_id': detail.aspectId,
        'content': (rawText == null || rawText.isEmpty) ? null : rawText,
      };
    }).toList();

    if (detailPayloads.isNotEmpty) {
      await _client
          .from('diary_details')
          .upsert(
            detailPayloads,
            onConflict: 'diary_created_at,diary_aspect_id',
          );
    }

    if (shouldGenerateAi) {
      unawaited(
        _aiSummaryService.generateDiarySummary(diaryCreatedAt: diary.diaryId),
      );
    }

    final updatedAt = updatedHeader['updated_at'] != null
        ? DateTime.parse(updatedHeader['updated_at'].toString())
        : DateTime.now();

    return Diary(
      diaryId: diary.diaryId,
      userId: diary.userId,
      title: diary.title.trim(),
      aiSummary: nextSummary,
      details: diary.details,
      createdAt: diary.createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  Future<void> deleteDiary(String diaryId) async {
    await _client
        .from('diaries')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('created_at', diaryId);
  }
}
