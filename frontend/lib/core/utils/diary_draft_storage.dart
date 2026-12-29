/// Penyimpanan lokal auto-save draf diary harian (SharedPreferences).
/// Dipakai bersama oleh [HomeScreen] dan [DiaryScreen] agar draf tetap sinkron
/// tanpa menulis ke database atau memicu AI Summary sebelum tombol Simpan ditekan.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DiaryDraft {
  final String title;
  final Map<String, String> aspectContents;
  final DateTime updatedAt;

  const DiaryDraft({
    required this.title,
    required this.aspectContents,
    required this.updatedAt,
  });

  bool get isEmpty {
    if (title.trim().isNotEmpty) return false;
    return aspectContents.values.every((value) => value.trim().isEmpty);
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'aspectContents': aspectContents,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory DiaryDraft.fromJson(Map<String, dynamic> json) {
    final rawContents = json['aspectContents'];
    final parsedContents = <String, String>{};
    if (rawContents is Map) {
      rawContents.forEach((key, value) {
        if (key != null && value != null) {
          parsedContents[key.toString()] = value.toString();
        }
      });
    }
    return DiaryDraft(
      title: json['title']?.toString() ?? '',
      aspectContents: parsedContents,
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class DiaryDraftStorage {
  const DiaryDraftStorage._();

  static String _buildKey(String userId, DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return 'diary_draft_${userId}_$y-$m-$d';
  }

  static Future<DiaryDraft?> load(String userId, DateTime date) async {
    if (userId.trim().isEmpty) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_buildKey(userId, date));
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final draft = DiaryDraft.fromJson(decoded);
      return draft.isEmpty ? null : draft;
    } catch (e) {
      debugPrint('DiaryDraftStorage load warning: $e');
      return null;
    }
  }

  static Future<void> save({
    required String userId,
    required DateTime date,
    required String title,
    required Map<String, String> aspectContents,
  }) async {
    if (userId.trim().isEmpty) return;

    final cleanedContents = <String, String>{};
    aspectContents.forEach((key, value) {
      if (value.trim().isNotEmpty) {
        cleanedContents[key] = value;
      }
    });

    final draft = DiaryDraft(
      title: title,
      aspectContents: cleanedContents,
      updatedAt: DateTime.now(),
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _buildKey(userId, date);
      if (draft.isEmpty) {
        await prefs.remove(key);
        return;
      }
      await prefs.setString(key, jsonEncode(draft.toJson()));
    } catch (e) {
      debugPrint('DiaryDraftStorage save warning: $e');
    }
  }

  static Future<void> clear(String userId, DateTime date) async {
    if (userId.trim().isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_buildKey(userId, date));
    } catch (e) {
      debugPrint('DiaryDraftStorage clear warning: $e');
    }
  }
}
