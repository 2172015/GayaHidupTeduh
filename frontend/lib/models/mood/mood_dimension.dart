/// Model master dimensi emosi untuk fitur Mood Tracker (skala Likert 1–5).
library;

import 'package:flutter/material.dart';

import 'mood_level.dart';

class MoodDimension {
  final String dimensionId;
  final String label;
  final String question;
  final String assetPath;
  final bool isNegative;
  final int maxScore;
  final List<String> scaleLabels;
  final bool isActive;

  const MoodDimension({
    required this.dimensionId,
    required this.label,
    required this.question,
    required this.assetPath,
    required this.isNegative,
    this.maxScore = 5,
    this.scaleLabels = const [],
    this.isActive = true,
  });

  static const List<String> activeDimensionIds = [
    'bahagia',
    'tenang',
    'puas',
    'energi',
    'cemas',
    'marah',
    'sedih',
  ];

  static const List<String> historyOrderIds = [
    'bahagia',
    'tenang',
    'puas',
    'energi',
    'cemas',
    'marah',
    'sedih',
  ];

  static const List<MoodDimension> defaultMasterDimensions = [
    MoodDimension(
      dimensionId: 'bahagia',
      label: 'Bahagia',
      question: 'Seberapa cerah hatimu hari ini? Hal kecil apa yang memantik senyummu?',
      assetPath: 'assets/images/moodtracker/Bahagia.png',
      isNegative: false,
      scaleLabels: [
        'Tidak Bahagia',
        'Kurang Bahagia',
        'Netral',
        'Bahagia',
        'Sangat Bahagia',
      ],
    ),
    MoodDimension(
      dimensionId: 'tenang',
      label: 'Tenang',
      question: 'Seberapa damai hening yang kau rasakan? Bagaimana caramu merawat jeda hari ini?',
      assetPath: 'assets/images/moodtracker/Tenang.png',
      isNegative: false,
      scaleLabels: [
        'Tidak Tenang',
        'Kurang Tenang',
        'Netral',
        'Tenang',
        'Sangat Tenang',
      ],
    ),
    MoodDimension(
      dimensionId: 'puas',
      label: 'Puas',
      question: 'Seberapa utuh perasaanmu hari ini? Pencapaian apa yang sedang kau syukuri?',
      assetPath: 'assets/images/moodtracker/Puas.png',
      isNegative: false,
      scaleLabels: [
        'Tidak Puas',
        'Kurang Puas',
        'Netral',
        'Puas',
        'Sangat Puas',
      ],
    ),
    MoodDimension(
      dimensionId: 'energi',
      label: 'Energi',
      question: 'Seberapa penuh tenaga fisik dan batinmu? Apakah tubuhmu sedang meminta istirahat?',
      assetPath: 'assets/images/moodtracker/Energi.png',
      isNegative: false,
      scaleLabels: [
        'Tidak Berenergi',
        'Kurang Berenergi',
        'Netral',
        'Berenergi',
        'Sangat Berenergi',
      ],
    ),
    MoodDimension(
      dimensionId: 'cemas',
      label: 'Cemas',
      question: 'Seberapa riuh pikiranmu saat ini? Kekhawatiran apa yang sedang melintas?',
      assetPath: 'assets/images/moodtracker/Cemas.png',
      isNegative: true,
      scaleLabels: [
        'Tidak Cemas',
        'Sedikit Cemas',
        'Cukup Cemas',
        'Cemas',
        'Sangat Cemas',
      ],
    ),
    MoodDimension(
      dimensionId: 'marah',
      label: 'Marah',
      question: 'Seberapa panas emosimu hari ini? Apa yang sedang mengusik ketenanganmu?',
      assetPath: 'assets/images/moodtracker/Marah.png',
      isNegative: true,
      scaleLabels: [
        'Tidak Marah',
        'Sedikit Marah',
        'Cukup Marah',
        'Marah',
        'Sangat Marah',
      ],
    ),
    MoodDimension(
      dimensionId: 'sedih',
      label: 'Sedih',
      question: 'Seberapa berat awan yang memayungi harimu? Adakah hal yang sedang membebanimu?',
      assetPath: 'assets/images/moodtracker/Sedih.png',
      isNegative: true,
      scaleLabels: [
        'Tidak Sedih',
        'Sedikit Sedih',
        'Cukup Sedih',
        'Sedih',
        'Sangat Sedih',
      ],
    ),
  ];

  static String _resolveAssetPath(String id, String label) {
    final probe = '${id.toLowerCase()} ${label.toLowerCase()}';
    if (probe.contains('bahagia')) {
      return 'assets/images/moodtracker/Bahagia.png';
    }
    if (probe.contains('tenang')) return 'assets/images/moodtracker/Tenang.png';
    if (probe.contains('puas')) return 'assets/images/moodtracker/Puas.png';
    if (probe.contains('energi')) return 'assets/images/moodtracker/Energi.png';
    if (probe.contains('cemas') || probe.contains('stres')) {
      return 'assets/images/moodtracker/Cemas.png';
    }
    if (probe.contains('marah')) return 'assets/images/moodtracker/Marah.png';
    if (probe.contains('sedih')) return 'assets/images/moodtracker/Sedih.png';
    return 'assets/images/moodtracker/Bahagia.png';
  }

  static List<String> _resolveScaleLabels(String id, String label) {
    final lower = '${id.toLowerCase()} ${label.toLowerCase()}';
    for (final dim in defaultMasterDimensions) {
      if (lower.contains(dim.dimensionId)) {
        return dim.scaleLabels;
      }
    }
    return const [];
  }

  String labelForScore(int rawScore) {
    final clamped = rawScore.clamp(1, maxScore);
    if (scaleLabels.length >= clamped) {
      return scaleLabels[clamped - 1];
    }

    if (isNegative) {
      return switch (clamped) {
        1 => 'Tidak $label',
        2 => 'Sedikit $label',
        3 => 'Cukup $label',
        4 => label,
        _ => 'Sangat $label',
      };
    }

    return switch (clamped) {
      1 => 'Tidak $label',
      2 => 'Kurang $label',
      3 => 'Netral',
      4 => label,
      _ => 'Sangat $label',
    };
  }

  int effectiveBalanceScore(int rawScore) {
    final clamped = rawScore.clamp(1, maxScore);
    return isNegative ? ((maxScore + 1) - clamped) : clamped;
  }

  Color barColorForScore(int rawScore) {
    return MoodLevel.fromScore(effectiveBalanceScore(rawScore)).activeColor;
  }

  static double calculateOverallAverage({
    required List<MoodDimension> dimensions,
    required Map<String, int> scoresByDimensionId,
  }) {
    if (dimensions.isEmpty) return 3.0;

    double total = 0;
    for (final dimension in dimensions) {
      final raw = scoresByDimensionId[dimension.dimensionId] ?? 3;
      total += dimension.effectiveBalanceScore(raw);
    }
    return total / dimensions.length;
  }

  MoodDimension copyWith({
    String? dimensionId,
    String? label,
    String? question,
    String? assetPath,
    bool? isNegative,
    int? maxScore,
    List<String>? scaleLabels,
    bool? isActive,
  }) {
    return MoodDimension(
      dimensionId: dimensionId ?? this.dimensionId,
      label: label ?? this.label,
      question: question ?? this.question,
      assetPath: assetPath ?? this.assetPath,
      isNegative: isNegative ?? this.isNegative,
      maxScore: maxScore ?? this.maxScore,
      scaleLabels: scaleLabels ?? this.scaleLabels,
      isActive: isActive ?? this.isActive,
    );
  }

  factory MoodDimension.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['dimension_id'] ?? '').toString();
    final label = (json['dimension'] ?? json['label'] ?? '').toString();
    final rawLabels = json['scale_labels'] as List<dynamic>?;
    final parsedLabels = rawLabels?.map((e) => e.toString()).toList();
    final rawImage = (json['image_url'] ?? json['asset_path'])
        ?.toString()
        .trim();

    return MoodDimension(
      dimensionId: id,
      label: label,
      question: json['question']?.toString() ?? '',
      assetPath: (rawImage != null && rawImage.isNotEmpty)
          ? rawImage
          : _resolveAssetPath(id, label),
      isNegative: json['is_negative'] as bool? ?? false,
      maxScore: json['max_score'] as int? ?? 5,
      scaleLabels: (parsedLabels != null && parsedLabels.isNotEmpty)
          ? parsedLabels
          : _resolveScaleLabels(id, label),
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': dimensionId,
      'dimension': label,
      'question': question,
      'is_negative': isNegative,
      'is_active': isActive,
    };
  }
}
