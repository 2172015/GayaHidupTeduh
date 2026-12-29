/// Pengontrol waktu aplikasi untuk kebutuhan testing & demo (dengan sinkronisasi server opsional).
///
/// Ubah [AppClock.isActive] menjadi `false` saat rilis produksi agar:
/// 1. Tombol floating demo tidak pernah dirender,
/// 2. [AppClock.now()] selalu mengembalikan `DateTime.now()` nyata,
/// 3. Seluruh aksi pengubahan tanggal nonaktif otomatis.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/supabase_config.dart';

class AppClock extends ChangeNotifier {
  AppClock._();

  static final AppClock instance = AppClock._();

  /// Saklar tunggal untuk mengaktifkan/menonaktifkan modul demo tanggal.
  static const bool isActive = false;

  static const String _prefKeyOffsetSeconds = 'app_demo_clock_offset_seconds';

  Duration _offset = Duration.zero;
  bool _isSyncing = false;
  bool _isServerSynced = false;

  /// Waktu lokal aplikasi saat ini (mengikuti offset simulasi bila [isActive] = true).
  static DateTime now() {
    if (!isActive) return DateTime.now();
    return DateTime.now().add(instance._offset);
  }

  /// Waktu UTC aplikasi saat ini.
  static DateTime utcNow() => now().toUtc();

  /// Tanggal lokal hari ini pada pukul 00:00:00.
  static DateTime today() {
    final current = now();
    return DateTime(current.year, current.month, current.day);
  }

  /// Apakah tanggal saat ini sedang disimulasikan (berbeda dari tanggal nyata).
  static bool get isSimulated => isActive && instance._offset != Duration.zero;

  /// Offset durasi aktif terhadap waktu sistem nyata.
  static Duration get currentOffset =>
      isActive ? instance._offset : Duration.zero;

  bool get isSyncing => _isSyncing;
  bool get isServerSynced => _isServerSynced;

  /// Jumlah selisih hari kalender antara tanggal simulasi dan tanggal sistem nyata.
  int get dayDelta {
    if (!isSimulated) return 0;
    final realNow = DateTime.now();
    final realDay = DateTime(realNow.year, realNow.month, realNow.day);
    final simDay = today();
    return simDay.difference(realDay).inDays;
  }

  /// Muat offset tersimpan dari lokal dan sinkronkan dengan server (`demo.runtime_clock`).
  Future<void> init() async {
    if (!isActive) {
      _offset = Duration.zero;
      _isServerSynced = false;
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final localSeconds = prefs.getInt(_prefKeyOffsetSeconds) ?? 0;
      _offset = Duration(seconds: localSeconds);
    } catch (e) {
      debugPrint('AppClock init local warning: $e');
    }

    await refreshFromServer();
  }

  /// Menarik offset terbaru dari Supabase agar seluruh perangkat/role sinkron.
  Future<void> refreshFromServer() async {
    if (!isActive) return;
    try {
      final result = await SupabaseConfig.client.rpc('get_app_clock_offset');
      final remoteSeconds = (result as num?)?.toInt() ?? 0;
      final nextOffset = Duration(seconds: remoteSeconds);

      _isServerSynced = true;
      if (nextOffset != _offset) {
        _offset = nextOffset;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_prefKeyOffsetSeconds, remoteSeconds);
        notifyListeners();
      }
    } catch (e) {
      _isServerSynced = false;
      debugPrint('AppClock refreshFromServer warning: $e');
    }
  }

  /// Mengatur tanggal simulasi ke [targetDate] sambil mempertahankan jam/menit/detik berjalan.
  Future<void> setSimulatedDate(DateTime targetDate) async {
    if (!isActive) return;

    final realNow = DateTime.now();
    final isSameRealDay =
        targetDate.year == realNow.year &&
        targetDate.month == realNow.month &&
        targetDate.day == realNow.day;

    if (isSameRealDay) {
      await reset();
      return;
    }

    final targetLocal = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
      realNow.hour,
      realNow.minute,
      realNow.second,
    );
    await setOffset(targetLocal.difference(realNow));
  }

  /// Menggeser tanggal simulasi sebanyak [days] hari dari tanggal simulasi saat ini.
  Future<void> shiftDays(int days) async {
    if (!isActive || days == 0) return;
    final currentSim = today();
    await setSimulatedDate(
      DateTime(currentSim.year, currentSim.month, currentSim.day + days),
    );
  }

  /// Melompat ke tanggal 1 bulan berikutnya (untuk demo grace period & voucher bulanan).
  Future<void> jumpToNextMonthStart() async {
    if (!isActive) return;
    final currentSim = today();
    await setSimulatedDate(DateTime(currentSim.year, currentSim.month + 1, 1));
  }

  /// Mengembalikan waktu aplikasi dan server ke tanggal nyata hari ini.
  Future<void> reset() async {
    if (!isActive) return;
    await setOffset(Duration.zero);
  }

  Future<void> setOffset(Duration nextOffset) async {
    if (!isActive) return;

    final seconds = nextOffset.inSeconds;
    _offset = Duration(seconds: seconds);
    _isSyncing = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      if (seconds == 0) {
        await prefs.remove(_prefKeyOffsetSeconds);
      } else {
        await prefs.setInt(_prefKeyOffsetSeconds, seconds);
      }
    } catch (e) {
      debugPrint('AppClock persist local warning: $e');
    }

    try {
      await SupabaseConfig.client.rpc(
        'set_app_clock_offset',
        params: {'p_offset_seconds': seconds},
      );
      _isServerSynced = true;
    } catch (e) {
      _isServerSynced = false;
      debugPrint('AppClock sync server warning: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}
