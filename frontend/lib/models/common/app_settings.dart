import 'package:flutter/material.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/l10n/locale_controller.dart';

enum AppLanguage {
  system(
    code: 'system',
    label: 'Same as System',
    subtitle: 'Mengikuti pengaturan bahasa perangkat',
    labelKey: 'bahasa_sistem',
    subtitleKey: 'pengaturan_bahasa_sistem_sub',
  ),
  indonesian(
    code: 'id',
    label: 'Bahasa Indonesia',
    subtitle: 'Tampilkan teks dalam Bahasa Indonesia',
    labelKey: 'bahasa_id',
    subtitleKey: 'pengaturan_bahasa_id_sub',
  ),
  english(
    code: 'en',
    label: 'English',
    subtitle: 'Display interface text in English',
    labelKey: 'bahasa_en',
    subtitleKey: 'pengaturan_bahasa_en_sub',
  );

  final String code;
  final String label;
  final String subtitle;
  final String labelKey;
  final String subtitleKey;

  const AppLanguage({
    required this.code,
    required this.label,
    required this.subtitle,
    required this.labelKey,
    required this.subtitleKey,
  });

  String localizedLabel(BuildContext context) => context.tr(labelKey);
  String localizedSubtitle(BuildContext context) => context.tr(subtitleKey);

  AppLanguageMode toLanguageMode() => switch (this) {
    AppLanguage.system => AppLanguageMode.system,
    AppLanguage.indonesian => AppLanguageMode.id,
    AppLanguage.english => AppLanguageMode.en,
  };

  static AppLanguage fromCode(String? code) {
    return switch (code?.trim().toLowerCase()) {
      'id' => AppLanguage.indonesian,
      'en' => AppLanguage.english,
      _ => AppLanguage.system,
    };
  }

  static AppLanguage fromLanguageMode(AppLanguageMode mode) => switch (mode) {
    AppLanguageMode.system => AppLanguage.system,
    AppLanguageMode.id => AppLanguage.indonesian,
    AppLanguageMode.en => AppLanguage.english,
  };
}

class AppSettings {
  final bool chatNotificationsEnabled;
  final bool reminderNotificationsEnabled;
  final bool promoEmailsEnabled;
  final bool showEmailToCounselor;
  final AppLanguage language;

  const AppSettings({
    this.chatNotificationsEnabled = true,
    this.reminderNotificationsEnabled = true,
    this.promoEmailsEnabled = false,
    this.showEmailToCounselor = true,
    this.language = AppLanguage.system,
  });

  factory AppSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AppSettings();

    return AppSettings(
      chatNotificationsEnabled: json['chat_notifications'] as bool? ?? true,
      reminderNotificationsEnabled: json['daily_reminder'] as bool? ?? true,
      promoEmailsEnabled: json['promo_emails'] as bool? ?? false,
      showEmailToCounselor: json['show_email_to_counselor'] as bool? ?? true,
      language: AppLanguage.fromCode(json['language']?.toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chat_notifications': chatNotificationsEnabled,
      'daily_reminder': reminderNotificationsEnabled,
      'promo_emails': promoEmailsEnabled,
      'show_email_to_counselor': showEmailToCounselor,
      'language': language.code,
    };
  }

  AppSettings copyWith({
    bool? chatNotificationsEnabled,
    bool? reminderNotificationsEnabled,
    bool? promoEmailsEnabled,
    bool? showEmailToCounselor,
    AppLanguage? language,
  }) {
    return AppSettings(
      chatNotificationsEnabled:
          chatNotificationsEnabled ?? this.chatNotificationsEnabled,
      reminderNotificationsEnabled:
          reminderNotificationsEnabled ?? this.reminderNotificationsEnabled,
      promoEmailsEnabled: promoEmailsEnabled ?? this.promoEmailsEnabled,
      showEmailToCounselor: showEmailToCounselor ?? this.showEmailToCounselor,
      language: language ?? this.language,
    );
  }
}
