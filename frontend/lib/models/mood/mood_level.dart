/// Klasifikasi 5 tingkat keseimbangan suasana hati pada skala Likert 1–5.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Merepresentasikan 5 kategori tingkat keseimbangan emosi pada rentang skor 1–5:
/// - `1`: [MoodLevel.veryLow]
/// - `2`: [MoodLevel.low]
/// - `3`: [MoodLevel.balance]
/// - `4`: [MoodLevel.high]
/// - `5`: [MoodLevel.veryHigh]
enum MoodLevel {
  veryLow(
    label: 'Very Low',
    activeColor: Color(0xFF8C3B2B),
    useLightForeground: true,
  ),
  low(label: 'Low', activeColor: Color(0xFFE07A5F), useLightForeground: false),
  balance(
    label: 'Balance',
    activeColor: Color(0xFFE9D8A6),
    useLightForeground: false,
  ),
  high(
    label: 'High',
    activeColor: AppColors.sageGreen,
    useLightForeground: false,
  ),
  veryHigh(
    label: 'Very High',
    activeColor: AppColors.forestGreen,
    useLightForeground: true,
  );

  /// Label tampilan pada indikator tingkat mood.
  final String label;

  /// Warna pil indikator saat level ini aktif.
  final Color activeColor;

  /// Menentukan apakah ikon wajah memakai warna terang (`true`) atau gelap (`false`).
  final bool useLightForeground;

  const MoodLevel({
    required this.label,
    required this.activeColor,
    required this.useLightForeground,
  });

  /// Memetakan nilai skor bulat pada skala `1–5` menjadi [MoodLevel].
  static MoodLevel fromScore(int score) {
    final clamped = score.clamp(1, 5);
    return switch (clamped) {
      1 => MoodLevel.veryLow,
      2 => MoodLevel.low,
      3 => MoodLevel.balance,
      4 => MoodLevel.high,
      _ => MoodLevel.veryHigh,
    };
  }
}
