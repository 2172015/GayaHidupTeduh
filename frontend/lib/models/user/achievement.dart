/// Model pencapaian (gamifikasi) beserta status keterbukaan dan hadiah voucher.
library;

import 'package:flutter/widgets.dart';

import '../../core/l10n/app_date_formatter.dart';
import '../../core/l10n/app_i18n.dart';

enum AchievementRuleType {
  moodStreak,
  diaryCount,
  other;

  static AchievementRuleType fromDb(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'mood_streak':
        return AchievementRuleType.moodStreak;
      case 'diary_count':
        return AchievementRuleType.diaryCount;
      default:
        return AchievementRuleType.other;
    }
  }
}

class Achievement {
  final String id;
  final String name;
  final String description;
  final String? iconUrl;
  final AchievementRuleType ruleType;
  final int ruleValue;
  final String? rewardVoucherTitle;
  final String? rewardVoucherCode;
  final DateTime? acquiredAt;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    this.iconUrl,
    required this.ruleType,
    required this.ruleValue,
    this.rewardVoucherTitle,
    this.rewardVoucherCode,
    this.acquiredAt,
  });

  bool get isUnlocked => acquiredAt != null;

  bool get hasReward =>
      rewardVoucherTitle != null && rewardVoucherTitle!.trim().isNotEmpty;

  String localizedName(BuildContext context) {
    final key = 'ach_name_${id.toLowerCase()}';
    final translated = context.tr(key);
    return translated == key ? name : translated;
  }

  String localizedDescription(BuildContext context) {
    final key = 'ach_desc_${id.toLowerCase()}';
    final translated = context.tr(key);
    return translated == key ? description : translated;
  }

  String get formattedAcquiredDate {
    if (acquiredAt == null) return '';
    return AppDateFormatter.formatRelativeDay(acquiredAt!.toLocal());
  }
}
