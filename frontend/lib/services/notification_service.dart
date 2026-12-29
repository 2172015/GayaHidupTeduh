/// Kontrak, implementasi Supabase-native, dan mock untuk pengelolaan notifikasi pengguna.
library;

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/common/app_notification.dart';

abstract class NotificationService {
  Future<List<AppNotification>> getNotifications(String userId);
  Future<List<AppNotification>> getUnreadNotifications(String userId);
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead(String userId);
  Future<void> deleteNotification(String notificationId);
  Future<void> deleteAllRead(String userId);

  /// Menandai notifikasi berdasarkan tipe (dan opsional referenceId) sebagai terbaca.
  Future<void> markAsReadByType({
    required String userId,
    required List<String> types,
    String? referenceId,
  });

  /// Berlangganan perubahan notifikasi pengguna secara realtime.
  /// Mengembalikan fungsi `unsubscribe` untuk dipanggil di `dispose()`.
  VoidCallback subscribeToNotifications({
    required String userId,
    required VoidCallback onChanged,
  });
}

/// Implementasi Supabase-native untuk tabel `public.notifications`.
class SupabaseNotificationService implements NotificationService {
  final SupabaseClient _client;

  SupabaseNotificationService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  String _resolveUserId(String userId) {
    final trimmed = userId.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return _client.auth.currentUser?.id ?? '';
  }

  @override
  Future<void> markAsReadByType({
    required String userId,
    required List<String> types,
    String? referenceId,
  }) async {
    final targetId = _resolveUserId(userId);
    if (targetId.isEmpty || types.isEmpty) return;

    var query = _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_data_id', targetId)
        .inFilter('type', types)
        .eq('is_read', false)
        .isFilter('deleted_at', null);

    if (referenceId != null && referenceId.trim().isNotEmpty) {
      query = query.eq('reference_id', referenceId.trim());
    }

    await query;
  }

  @override
  Future<List<AppNotification>> getNotifications(String userId) async {
    final targetId = _resolveUserId(userId);
    if (targetId.isEmpty) return [];

    final rows = await _client
        .from('notifications')
        .select('id, title, body, type, reference_id, is_read, created_at')
        .eq('user_data_id', targetId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((row) => AppNotification.fromSupabase(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AppNotification>> getUnreadNotifications(String userId) async {
    final targetId = _resolveUserId(userId);
    if (targetId.isEmpty) return [];

    final rows = await _client
        .from('notifications')
        .select('id, title, body, type, reference_id, is_read, created_at')
        .eq('user_data_id', targetId)
        .eq('is_read', false)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((row) => AppNotification.fromSupabase(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    if (notificationId.trim().isEmpty) return;
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    final targetId = _resolveUserId(userId);
    if (targetId.isEmpty) return;

    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_data_id', targetId)
        .eq('is_read', false)
        .isFilter('deleted_at', null);
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    if (notificationId.trim().isEmpty) return;
    await _client
        .from('notifications')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', notificationId);
  }

  @override
  Future<void> deleteAllRead(String userId) async {
    final targetId = _resolveUserId(userId);
    if (targetId.isEmpty) return;

    await _client
        .from('notifications')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('user_data_id', targetId)
        .eq('is_read', true)
        .isFilter('deleted_at', null);
  }

  @override
  VoidCallback subscribeToNotifications({
    required String userId,
    required VoidCallback onChanged,
  }) {
    final targetId = _resolveUserId(userId);
    if (targetId.isEmpty) return () {};

    final channelName =
        'notifications-$targetId-${DateTime.now().millisecondsSinceEpoch}';
    final channel = _client.channel(channelName);

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_data_id',
            value: targetId,
          ),
          callback: (_) => onChanged(),
        )
        .subscribe();

    return () {
      _client.removeChannel(channel);
    };
  }
}

class MockNotificationService implements NotificationService {
  static final List<AppNotification> _notifications = [
    AppNotification(
      id: 'notif-1',
      category: NotificationCategory.mail,
      title: 'Pesan Baru dari Clara Elson, Psikolog',
      message: 'Subjek: Weekly reflection checklist — "I\'ve completed the mindfulness reflection we discussed..."',
      createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
      isRead: false,
      referenceId: 'mail-1',
    ),
    AppNotification(
      id: 'notif-2',
      category: NotificationCategory.counseling,
      title: 'Jadwal Konseling Hari Ini',
      message: 'Sesi konseling onlinemu bersama Clara Elson, Psikolog dimulai pukul 02:30 PM.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
    ),
    AppNotification(
      id: 'notif-3',
      category: NotificationCategory.voucher,
      title: 'Voucher Apresiasi 30% Tersedia!',
      message: 'Selamat! Kamu mendapatkan kode TEDUHSTREAK30 untuk potongan sesi konseling berikutnya.',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
      referenceId: 'v1',
    ),
    AppNotification(
      id: 'notif-4',
      category: NotificationCategory.streak,
      title: '30 Hari Streak Tercapai!',
      message: 'Pohon Kehidupanmu kini mencapai tahap bercahaya. Jaga ritme check-in harianmu!',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: false,
    ),
    AppNotification(
      id: 'notif-5',
      category: NotificationCategory.mail,
      title: 'Pesan dari Clara Elson, Psikolog',
      message: 'Subjek: Next Session Preparation — Silakan hubungi jika ada topik khusus yang ingin dibahas.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
      referenceId: 'mail-2',
    ),
  ];

  @override
  Future<void> markAsReadByType({
    required String userId,
    required List<String> types,
    String? referenceId,
  }) async {}

  @override
  Future<List<AppNotification>> getNotifications(String userId) async {
    await Future.delayed(const Duration(milliseconds: 180));
    final sorted = List<AppNotification>.from(_notifications)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<List<AppNotification>> getUnreadNotifications(String userId) async {
    final all = await getNotifications(userId);
    return all.where((n) => !n.isRead).toList();
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
  }

  @override
  Future<void> deleteAllRead(String userId) async {
    _notifications.removeWhere((n) => n.isRead);
  }

  @override
  VoidCallback subscribeToNotifications({
    required String userId,
    required VoidCallback onChanged,
  }) => () {};
}
