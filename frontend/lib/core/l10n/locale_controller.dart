import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan mode bahasa aplikasi Gaya Hidup Teduh.
enum AppLanguageMode {
  system('system'),
  id('id'),
  en('en');

  final String code;
  const AppLanguageMode(this.code);

  static AppLanguageMode fromCode(String? code) {
    return AppLanguageMode.values.firstWhere(
      (mode) => mode.code == code,
      orElse: () => AppLanguageMode.system,
    );
  }

  /// Jika `system`, mengembalikan `null` agar MaterialApp mengikuti bahasa HP.
  Locale? toLocale() => switch (this) {
    AppLanguageMode.system => null,
    AppLanguageMode.id => const Locale('id'),
    AppLanguageMode.en => const Locale('en'),
  };
}

class LocaleController extends ValueNotifier<AppLanguageMode> {
  static const String _prefsKey = 'teduh_language_mode';

  LocaleController._() : super(AppLanguageMode.system);
  static final LocaleController instance = LocaleController._();

  /// Muat preferensi bahasa tersimpan saat aplikasi pertama kali dijalankan.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_prefsKey);
    value = AppLanguageMode.fromCode(savedCode);
  }

  /// Kode bahasa aktif yang terpakai sekarang ('id' atau 'en').
  /// Jika bahasa perangkat bukan 'en', otomatis fallback ke 'id'.
  String get resolvedLanguageCode {
    if (value == AppLanguageMode.en) return 'en';
    if (value == AppLanguageMode.id) return 'id';

    final systemLang =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return systemLang == 'en' ? 'en' : 'id';
  }

  bool get isEnglish => resolvedLanguageCode == 'en';

  /// Mengubah bahasa aktif dan menyimpannya ke penyimpanan lokal perangkat.
  Future<void> setLanguage(AppLanguageMode mode) async {
    if (value == mode) return;
    value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, mode.code);
  }

  /// Sinkronisasi bahasa dari `user_settings.settings['language']` di Supabase
  /// saat user login atau sesi dipulihkan.
  Future<void> applyFromRemote(String? remoteCode) async {
    if (remoteCode == null || remoteCode.trim().isEmpty) return;
    await setLanguage(AppLanguageMode.fromCode(remoteCode.trim()));
  }
}
