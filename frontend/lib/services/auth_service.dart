import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/user/user_model.dart';
import '../models/user/user_profile.dart';

import 'package:flutter/foundation.dart';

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
        .from('profiles')
        .select('*, user_roles(*), counselor_details(*)')
        .eq('id', authUser.id)
        .isFilter('deleted_at', null)
        .maybeSingle();

    if (row == null) return null;

    return UserModel.fromJson({...row, 'email': authUser.email ?? ''});
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final authUser = _client.auth.currentUser;
    if (authUser == null) return null;

    try {
      return await _fetchUserProfile(authUser);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserModel> login(String identifier, String password) async {
    final trimmed = identifier.trim();

    try {
      String emailToUse = trimmed;

      // Jika input bukan email, tukar username -> email via RPC database
      if (!trimmed.contains('@')) {
        final resolvedEmail = await _client.rpc(
          'get_email_by_username',
          params: {'p_username': trimmed},
        );

        if (resolvedEmail == null || resolvedEmail.toString().trim().isEmpty) {
          throw Exception('Username/Email atau kata sandi salah.');
        }
        emailToUse = resolvedEmail.toString().trim();
      }

      final authRes = await _client.auth.signInWithPassword(
        email: emailToUse,
        password: password,
      );

      final authUser = authRes.user;
      if (authUser == null) {
        throw Exception('Gagal masuk ke akun. Silakan coba lagi.');
      }

      final profile = await _fetchUserProfile(authUser);
      if (profile == null) {
        await _client.auth.signOut();
        throw Exception(
          'Data profil akun tidak ditemukan atau sudah nonaktif.',
        );
      }

      return profile;
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        throw Exception('Username/Email atau kata sandi salah.');
      }
      if (msg.contains('email not confirmed')) {
        throw Exception('Email belum dikonfirmasi. Cek kotak masuk emailmu.');
      }
      throw Exception(e.message);
    } on PostgrestException catch (e) {
      debugPrint('Supabase login PostgrestException: ${e.code} | ${e.message}');
      if (e.code == '401' ||
          e.message.toLowerCase().contains('invalid api key')) {
        throw Exception(
          'Koneksi server bermasalah (konfigurasi API key tidak valid).',
        );
      }
      throw Exception('Gagal terhubung ke server. Silakan coba lagi.');
    }
  }

  @override
  Future<UserModel> register(UserModel user) async {
    final password = user.password ?? '';
    if (password.isEmpty) {
      throw Exception('Kata sandi tidak boleh kosong.');
    }

    try {
      // Cek cepat apakah username sudah dipakai sebelum membuat user di auth.users
      final existingEmail = await _client.rpc(
        'get_email_by_username',
        params: {'p_username': user.username.trim()},
      );
      if (existingEmail != null && existingEmail.toString().isNotEmpty) {
        throw Exception(
          'Username sudah digunakan. Silakan pilih username lain.',
        );
      }

      final authRes = await _client.auth.signUp(
        email: user.email.trim(),
        password: password,
        data: user.toSupabaseMetadata(),
      );

      final authUser = authRes.user;
      if (authUser == null) {
        throw Exception('Pendaftaran gagal. Silakan coba beberapa saat lagi.');
      }

      // Simpan preferensi email promosi ke user_settings (baris sudah dibuat oleh trigger)
      if (user.acceptsPromoEmails != null) {
        await _client
            .from('user_settings')
            .update({
              'settings': {
                'daily_reminder': true,
                'reminder_time': '20:00',
                'theme': 'teduh_light',
                'accepts_promo_emails': user.acceptsPromoEmails,
              },
            })
            .eq('user_id', authUser.id);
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
        throw Exception(
          'Email sudah terdaftar. Silakan masuk atau gunakan email lain.',
        );
      }
      throw Exception(e.message);
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw Exception('Username atau email sudah digunakan.');
      }
      throw Exception('Gagal menyimpan profil: ${e.message}');
    }
  }

  @override
  Future<void> logout() async {
    await _client.auth.signOut();
  }
}

class MockAuthService implements AuthService {
  final String _demoClientUsername = 'Client';
  final String _demoClientPassword = 'client123';

  @override
  Future<UserModel?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 900));
    return null;
  }

  @override
  Future<UserModel> register(UserModel user) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final defaultAvatar = UserProfile.defaultAvatarForGender(user.gender);
    return user.copyWith(
      id: user.id.isNotEmpty
          ? user.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      profilePicture: (user.profilePicture ?? '').trim().isNotEmpty
          ? user.profilePicture
          : defaultAvatar,
    );
  }

  @override
  Future<UserModel> login(String identifier, String password) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (identifier == _demoClientUsername && password == _demoClientPassword) {
      return const UserModel(
        id: '1',
        username: 'Client',
        email: 'user@teduh.id',
        fullName: 'User Teduh',
        phoneNumber: '+6281234567890',
        profilePicture: 'assets/images/profilepicture/male_1.jpg',
      );
    }
    throw Exception(
      'Nama pengguna atau kata sandi salah. (Demo: $_demoClientUsername / $_demoClientPassword)',
    );
  }

  @override
  Future<void> logout() async {}
}
