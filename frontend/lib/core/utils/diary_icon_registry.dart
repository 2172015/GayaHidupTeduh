/// Registry statis ikon Material untuk master data Diary Aspects.
library;

import 'package:flutter/material.dart';

class DiaryIconOption {
  final String key;
  final IconData icon;

  const DiaryIconOption(this.key, this.icon);
}

class DiaryIconRegistry {
  DiaryIconRegistry._();

  static const List<DiaryIconOption> options = [
    DiaryIconOption('auto_awesome', Icons.auto_awesome_rounded),
    DiaryIconOption('favorite', Icons.favorite_outline_rounded),
    DiaryIconOption(
      'sentiment_satisfied',
      Icons.sentiment_satisfied_alt_rounded,
    ),
    DiaryIconOption('spa', Icons.spa_outlined),
    DiaryIconOption(
      'local_fire_department',
      Icons.local_fire_department_outlined,
    ),
    DiaryIconOption('edit_note', Icons.edit_note_rounded),
    DiaryIconOption('self_improvement', Icons.self_improvement_rounded),
    DiaryIconOption('wb_sunny', Icons.wb_sunny_outlined),
    DiaryIconOption('bedtime', Icons.bedtime_outlined),
    DiaryIconOption('psychology', Icons.psychology_outlined),
    DiaryIconOption('groups', Icons.groups_outlined),
    DiaryIconOption('family_restroom', Icons.family_restroom_rounded),
    DiaryIconOption('volunteer_activism', Icons.volunteer_activism_outlined),
    DiaryIconOption('fitness_center', Icons.fitness_center_rounded),
    DiaryIconOption('restaurant', Icons.restaurant_outlined),
    DiaryIconOption('menu_book', Icons.menu_book_outlined),
    DiaryIconOption('work_outline', Icons.work_outline_rounded),
    DiaryIconOption('school', Icons.school_outlined),
    DiaryIconOption('palette', Icons.palette_outlined),
    DiaryIconOption('music_note', Icons.music_note_outlined),
    DiaryIconOption('savings', Icons.savings_outlined),
    DiaryIconOption('eco', Icons.eco_outlined),
    DiaryIconOption('emoji_objects', Icons.emoji_objects_outlined),
    DiaryIconOption('star_outline', Icons.star_outline_rounded),
  ];

  static final Map<String, IconData> _byKey = {
    for (final opt in options) opt.key: opt.icon,
  };

  static IconData? lookup(String? key) {
    final normalized = key?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) return null;
    return _byKey[normalized];
  }

  static IconData resolve(String? key) =>
      lookup(key) ?? Icons.edit_note_rounded;
}
