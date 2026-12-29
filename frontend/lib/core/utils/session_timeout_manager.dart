/// Pengelola batas waktu sesi (idle & absolute timeout) lintas Android dan Web.
/// Selalu menggunakan waktu nyata [DateTime.now], bukan [AppClock.now],
/// agar simulasi tanggal demo tidak memutus sesi pengguna.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

class SessionTimeoutManager {
  const SessionTimeoutManager._();

  /// Otomatis logout jika pengguna tidak membuka/berinteraksi > 24 jam.
  static const Duration idleTimeout = Duration(hours: 24);

  /// Otomatis logout jika total durasi sejak login > 7 hari.
  static const Duration absoluteMaxSession = Duration(days: 7);

  static const String _keyLoginAtMs = 'auth_session_login_at_ms';
  static const String _keyLastActiveMs = 'auth_session_last_active_ms';

  /// Panggil saat login atau registrasi berhasil.
  static Future<void> markLogin() async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLoginAtMs, nowMs);
    await prefs.setInt(_keyLastActiveMs, nowMs);
  }

  /// Panggil saat aplikasi dibuka, di-resume, atau berpindah ke background.
  static Future<void> touchActivity() async {
    if (SupabaseConfig.client.auth.currentSession == null) return;
    final prefs = await SharedPreferences.getInstance();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt(_keyLastActiveMs, nowMs);
    if (!prefs.containsKey(_keyLoginAtMs)) {
      await prefs.setInt(_keyLoginAtMs, nowMs);
    }
  }

  /// Panggil saat logout manual atau sesi diputus paksa.
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoginAtMs);
    await prefs.remove(_keyLastActiveMs);
  }

  /// Memvalidasi sesi aktif saat ini:
  /// - Mengembalikan `true` jika sesi masih valid & belum melewati batas waktu.
  /// - Mengembalikan `false` dan memanggil `signOut()` jika idle > 24 jam,
  ///   sesi > 7 hari, atau JWT kedaluwarsa dan gagal di-refresh.
  static Future<bool> validateOrExpireSession({SupabaseClient? client}) async {
    final supabase = client ?? SupabaseConfig.client;
    final session = supabase.auth.currentSession;
    if (session == null) {
      await clear();
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final loginAtMs = prefs.getInt(_keyLoginAtMs);
    final lastActiveMs = prefs.getInt(_keyLastActiveMs);

    final expiresAtSec = session.expiresAt;
    final isJwtExpired =
        expiresAtSec != null &&
        now.millisecondsSinceEpoch >= (expiresAtSec * 1000);

    // 1. Jika belum pernah tercatat timestamp lokal (sesi lama sebelum fitur ini):
    //    bila JWT sudah lewat masa berlakunya, paksa login ulang; bila belum, catat sekarang.
    if (lastActiveMs == null || loginAtMs == null) {
      if (isJwtExpired) {
        await _forceSignOut(supabase);
        return false;
      }
      await markLogin();
    } else {
      final idleDuration = now.difference(
        DateTime.fromMillisecondsSinceEpoch(lastActiveMs),
      );
      final totalDuration = now.difference(
        DateTime.fromMillisecondsSinceEpoch(loginAtMs),
      );

      if (idleDuration > idleTimeout || totalDuration > absoluteMaxSession) {
        await _forceSignOut(supabase);
        return false;
      }
    }

    // 2. Jika JWT sudah kedaluwarsa namun masih dalam batas idle, coba refresh token.
    //    Jika gagal (token sudah tidak valid / dicabut), paksa login ulang.
    if (isJwtExpired) {
      try {
        final refreshed = await supabase.auth.refreshSession();
        if (refreshed.session == null) {
          await _forceSignOut(supabase);
          return false;
        }
      } catch (e) {
        debugPrint('SessionTimeoutManager refresh failed: $e');
        await _forceSignOut(supabase);
        return false;
      }
    }

    await touchActivity();
    return true;
  }

  static Future<void> _forceSignOut(SupabaseClient supabase) async {
    await clear();
    try {
      await supabase.auth.signOut();
    } catch (e) {
      debugPrint('SessionTimeoutManager signOut warning: $e');
    }
  }
}
