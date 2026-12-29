import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../core/l10n/app_i18n.dart';
import '../core/l10n/locale_controller.dart';
import '../core/utils/session_timeout_manager.dart';
import '../models/user/user_model.dart';

abstract class AuthService {
  Future<UserModel?> getCurrentUser();
  Future<UserModel> register(UserModel user);
  Future<UserModel> login(String identifier, String password);
  Future<void> logout();
}

class SupabaseAuthService implements AuthService {
  final SupabaseClient _client;

  SupabaseAuthService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  Future<UserModel?> _fetchUserProfile(User authUser) async {
    final row = await _client
        .from('user_data')
        .select(
          '*, user_roles(*), counselor_details(*), user_settings(settings)',
        )
        .eq('id', authUser.id)
        .isFilter('deleted_at', null)
        .maybeSingle();

    if (row == null) return null;

    final rawSettingsWrap = row['user_settings'];
    Map<String, dynamic>? settingsMap;
    if (rawSettingsWrap is Map<String, dynamic>) {
      final inner = rawSettingsWrap['settings'];
      if (inner is Map<String, dynamic>) settingsMap = inner;
    } else if (rawSettingsWrap is List && rawSettingsWrap.isNotEmpty) {
      final first = rawSettingsWrap.first;
      if (first is Map<String, dynamic> &&
          first['settings'] is Map<String, dynamic>) {
        settingsMap = first['settings'] as Map<String, dynamic>;
      }
    }

    final savedLang = settingsMap?['language']?.toString();
    if (savedLang != null && savedLang.isNotEmpty) {
      await LocaleController.instance.applyFromRemote(savedLang);
    }

    return UserModel.fromJson({
      ...row,
      'email': authUser.email ?? '',
      if (settingsMap?['accepts_promo_emails'] is bool)
        'accepts_promo_emails': settingsMap!['accepts_promo_emails'],
    });
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final isSessionValid = await SessionTimeoutManager.validateOrExpireSession(
      client: _client,
    );
    if (!isSessionValid) return null;

    final authUser = _client.auth.currentUser;
    if (authUser == null) return null;

    try {
      final profile = await _fetchUserProfile(authUser);
      if (profile == null) {
        await SessionTimeoutManager.clear();
        await _client.auth.signOut();
        return null;
      }
      return profile;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserModel> login(String identifier, String password) async {
    final trimmed = identifier.trim();

    try {
      String emailToUse = trimmed;

      if (!trimmed.contains('@')) {
        final resolvedEmail = await _client.rpc(
          'get_email_by_username',
          params: {'p_username': trimmed},
        );

        if (resolvedEmail == null || resolvedEmail.toString().trim().isEmpty) {
          throw Exception(AppI18n.t('auth_galat_kredensial'));
        }
        emailToUse = resolvedEmail.toString().trim();
      }

      final authRes = await _client.auth.signInWithPassword(
        email: emailToUse,
        password: password,
      );

      final authUser = authRes.user;
      if (authUser == null) {
        throw Exception(AppI18n.t('auth_galat_masuk_umum'));
      }

      final profile = await _fetchUserProfile(authUser);
      if (profile == null) {
        await SessionTimeoutManager.clear();
        await _client.auth.signOut();
        throw Exception(AppI18n.t('auth_galat_profil_kosong'));
      }

      await SessionTimeoutManager.markLogin();
      return profile;
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        throw Exception(AppI18n.t('auth_galat_kredensial'));
      }
      if (msg.contains('email not confirmed')) {
        throw Exception(AppI18n.t('auth_galat_email_belum_konfirmasi'));
      }
      throw Exception(e.message);
    } on PostgrestException catch (e) {
      debugPrint('Supabase login PostgrestException: ${e.code} | ${e.message}');
      if (e.code == '401' ||
          e.message.toLowerCase().contains('invalid api key')) {
        throw Exception(AppI18n.t('auth_galat_api_key'));
      }
      throw Exception(AppI18n.t('auth_galat_server'));
    }
  }

  @override
  Future<UserModel> register(UserModel user) async {
    final password = user.password ?? '';
    if (password.isEmpty) {
      throw Exception(AppI18n.t('auth_galat_sandi_kosong'));
    }

    try {
      final existingEmail = await _client.rpc(
        'get_email_by_username',
        params: {'p_username': user.username.trim()},
      );
      if (existingEmail != null && existingEmail.toString().isNotEmpty) {
        throw Exception(AppI18n.t('auth_galat_username_terpakai'));
      }

      final authRes = await _client.auth.signUp(
        email: user.email.trim(),
        password: password,
        data: user.toSupabaseMetadata(),
      );

      final authUser = authRes.user;
      if (authUser == null) {
        throw Exception(AppI18n.t('auth_galat_daftar_umum'));
      }

      await _client
          .from('user_settings')
          .update({
            'settings': {
              'daily_reminder': true,
              'reminder_time': '20:00',
              'theme': 'teduh_light',
              'language': LocaleController.instance.value.code,
              'accepts_promo_emails': user.acceptsPromoEmails ?? false,
            },
          })
          .eq('user_data_id', authUser.id);

      if (authRes.session != null) {
        await SessionTimeoutManager.markLogin();
      }

      final profile = await _fetchUserProfile(authUser);
      if (profile != null) {
        return profile.copyWith(acceptsPromoEmails: user.acceptsPromoEmails);
      }

      return user.copyWith(id: authUser.id);
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('already registered') ||
          msg.contains('already exists')) {
        throw Exception(AppI18n.t('auth_galat_email_terdaftar'));
      }
      throw Exception(e.message);
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw Exception(AppI18n.t('auth_galat_duplikat'));
      }
      throw Exception(
        AppI18n.t('auth_galat_simpan_profil', params: {'detail': e.message}),
      );
    }
  }

  @override
  Future<void> logout() async {
    await SessionTimeoutManager.clear();
    await _client.auth.signOut();
  }
}
