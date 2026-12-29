/// Model master aspek refleksi untuk fitur Me & My Everyday Story.
library;

import 'package:flutter/material.dart';

import '../../core/utils/diary_icon_registry.dart';

class DiaryAspect {
  final String aspectId;
  final String shortLabel;
  final String title;
  final String question;
  final String description;
  final IconData icon;
  final int maxChar;
  final bool isActive;
  final String iconName;

  const DiaryAspect({
    required this.aspectId,
    required this.shortLabel,
    required this.title,
    required this.question,
    required this.description,
    this.icon = Icons.edit_note_rounded,
    this.iconName = 'edit_note',
    this.maxChar = 1000,
    this.isActive = true,
  });

  static const List<String> activeAspectIds = [
    'god',
    'beloved',
    'feeling',
    'lifestyle',
    'passion',
  ];

  static const List<DiaryAspect> defaultMasterAspects = [
    DiaryAspect(
      aspectId: 'god',
      shortLabel: 'God',
      title: 'Me & My God',
      question: 'Apakah hari ini kau sudah bercakap-cakap dengan Tuhan?',
      description: 'Sikap hatimu untuk menyapa Tuhan dengan penuh cinta hari ini. Pesan yang kau dapatkan pada waktu kau datang pada Tuhan dan berdoa...',
      icon: Icons.auto_awesome_rounded,
    ),
    DiaryAspect(
      aspectId: 'beloved',
      shortLabel: 'Beloved',
      title: 'Me & My Beloved',
      question: 'Apakah hari ini kau digerakkan Tuhan melakukan sesuatu untuk seseorang?',
      description: 'Hal-hal yang kau lakukan untuk menunjukkan kasih dan perhatian kepada orang-orang di sekitarmu...',
      icon: Icons.favorite_outline_rounded,
    ),
    DiaryAspect(
      aspectId: 'feeling',
      shortLabel: 'Feeling',
      title: 'Me & My Feeling',
      question: 'Perasaan apa yang paling dominan hadir di hatimu hari ini?',
      description: 'Ceritakan emosi yang kamu rasakan hari ini, apa yang memicunya, dan bagaimana kamu merespons perasaan tersebut dengan jujur...',
      icon: Icons.sentiment_satisfied_alt_rounded,
    ),
    DiaryAspect(
      aspectId: 'lifestyle',
      shortLabel: 'Lifestyle',
      title: 'Me & My Lifestyle',
      question: 'Bagaimana kamu menjaga ritme tubuh dan keseharianmu hari ini?',
      description: 'Kebiasaan baik, pola istirahat, olahraga, atau langkah kecil menjaga kesehatan fisik dan mental yang kamu lakukan hari ini...',
      icon: Icons.spa_outlined,
    ),
    DiaryAspect(
      aspectId: 'passion',
      shortLabel: 'Passion',
      title: 'Me & My Passion',
      question: 'Hal bermakna apa yang kamu kerjakan atau pelajari hari ini?',
      description: 'Progres studi, karya, hobi, atau hal yang membuatmu bersemangat dan bertumbuh hari ini...',
      icon: Icons.local_fire_department_outlined,
    ),
  ];

  static String _deriveShortLabel(String category) {
    final trimmed = category.trim();
    if (trimmed.isEmpty) return 'Aspek';

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('me & my ')) {
      return trimmed.substring(8).trim();
    }
    if (trimmed.contains('&')) {
      return trimmed.split('&').first.trim();
    }
    return trimmed.split(' ').first.trim();
  }

  static IconData _resolveIcon(String id, String category) {
    final probe = '${id.toLowerCase()} ${category.toLowerCase()}';
    if (probe.contains('god') || probe.contains('syukur')) {
      return Icons.auto_awesome_rounded;
    }
    if (probe.contains('beloved') ||
        probe.contains('relasi') ||
        probe.contains('sosial')) {
      return Icons.favorite_outline_rounded;
    }
    if (probe.contains('feeling') ||
        probe.contains('emosi') ||
        probe.contains('pikiran')) {
      return Icons.sentiment_satisfied_alt_rounded;
    }
    if (probe.contains('lifestyle') ||
        probe.contains('aktivitas') ||
        probe.contains('energi')) {
      return Icons.spa_outlined;
    }
    if (probe.contains('passion')) {
      return Icons.local_fire_department_outlined;
    }
    return Icons.edit_note_rounded;
  }

  DiaryAspect copyWith({
    String? aspectId,
    String? shortLabel,
    String? title,
    String? question,
    String? description,
    IconData? icon,
    String? iconName,
    int? maxChar,
    bool? isActive,
  }) {
    return DiaryAspect(
      aspectId: aspectId ?? this.aspectId,
      shortLabel: shortLabel ?? this.shortLabel,
      title: title ?? this.title,
      question: question ?? this.question,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      iconName: iconName ?? this.iconName,
      maxChar: maxChar ?? this.maxChar,
      isActive: isActive ?? this.isActive,
    );
  }

  factory DiaryAspect.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['aspect_id'] ?? '').toString();
    final title = (json['aspect_category'] ?? json['title'] ?? '').toString();
    final rawShort = json['short_label']?.toString().trim() ?? '';
    final rawIconName = json['icon_name']?.toString().trim() ?? '';
    final resolvedIcon =
        DiaryIconRegistry.lookup(rawIconName) ?? _resolveIcon(id, title);

    return DiaryAspect(
      aspectId: id,
      shortLabel: rawShort.isNotEmpty ? rawShort : _deriveShortLabel(title),
      title: title,
      question: json['question']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      icon: resolvedIcon,
      iconName: rawIconName.isNotEmpty ? rawIconName : 'edit_note',
      maxChar: json['max_char'] as int? ?? 1000,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': aspectId,
      'aspect_category': title,
      'question': question,
      'description': description,
      'icon_name': iconName,
      'is_active': isActive,
    };
  }
}
