import 'package:flutter/material.dart';

import 'app_dictionary.dart';
import 'locale_controller.dart';

class AppI18n {
  AppI18n._();

  /// Digunakan di luar BuildContext (FormValidator, Service, Model).
  static String t(String key, {Map<String, Object?>? params}) {
    return _resolve(
      key,
      languageCode: LocaleController.instance.resolvedLanguageCode,
      params: params,
    );
  }

  static String _resolve(
    String key, {
    required String languageCode,
    Map<String, Object?>? params,
  }) {
    final entry = AppDictionary.entries[key];
    String result;

    if (entry == null) {
      result = key;
    } else if (languageCode == 'en') {
      final enText = entry['en'];
      result = (enText != null && enText.isNotEmpty)
          ? enText
          : (entry['id'] ?? key);
    } else {
      result = entry['id'] ?? key;
    }

    if (params != null && params.isNotEmpty) {
      params.forEach((paramKey, val) {
        result = result.replaceAll('{$paramKey}', '${val ?? ''}');
      });
    }

    return result;
  }
}

extension TeduhI18nContext on BuildContext {
  /// Digunakan di dalam Widget agar otomatis rebuild saat bahasa berubah.
  String tr(String key, {Map<String, Object?>? params}) {
    final lang = Localizations.localeOf(this).languageCode;
    return AppI18n._resolve(key, languageCode: lang, params: params);
  }
}
