import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../core/utils/storage_path_helper.dart';
import '../models/counseling/counseling_booking.dart';
import '../models/mail/mail_message.dart';

abstract class MailboxService {
  static const int maxMessageLength = 500;
  static const int maxAttachmentsPerMessage = 3;

  /// Format angka badge unread: 1..99 tampil angka, > 99 tampil '99+'.
  static String formatUnreadBadge(int count) => count > 99 ? '99+' : '$count';

  /// Menghitung jumlah pesan belum dibaca pada 1 sesi (untuk tombol Mail di Detail Sesi).
  Future<int> getUnreadCountForSession(String sessionId);

  /// Menghitung jumlah pesan belum dibaca untuk banyak sesi sekaligus dalam 1 query
  /// (untuk badge di daftar kartu CounselingScreen / CounselorSessionsScreen).
  Future<Map<String, int>> getUnreadCountsForSessions(List<String> sessionIds);

  /// Menandai seluruh pesan dari lawan bicara pada sesi ini menjadi `is_read = true`.
  Future<void> markSessionMessagesAsRead(String sessionId);

  /// Menandai 1 pesan spesifik dari lawan bicara menjadi `is_read = true`.
  Future<void> markMessageAsRead(String messageId);

  Future<List<MailMessage>> getMessagesForSession(CounselingBooking booking);

  /// Mengambil 1 pesan spesifik beserta lampirannya (dipakai saat Realtime append).
  Future<MailMessage?> getMessageById(String messageId);

  Future<MailMessage> sendMessage({
    required CounselingBooking booking,
    required String senderId,
    required String senderName,
    required String senderAvatarAsset,
    required String body,
    List<MailAttachment> attachments = const [],
  });

  /// Berlangganan pesan baru pada ruang sesi tertentu.
  /// Mengirimkan `messageId` baris yang baru masuk untuk di-append secara inkremental.
  /// Mengembalikan fungsi `unsubscribe` untuk dipanggil saat `dispose()`.
  VoidCallback subscribeToSession({
    required String sessionId,
    required ValueChanged<String> onNewMessageId,
  });
}

/// Implementasi Supabase-native untuk tabel `mail_rooms`, `mail_messages`,
/// `mail_attachments`, Storage privat `mail-attachments`, dan Supabase Realtime.
class SupabaseMailboxService implements MailboxService {
  static const String _attachmentsBucket = 'mail-attachments';
  static const String _messageSelectQuery =
      'id, mail_room_counseling_session_id, sender_user_data_id, content, created_at, '
      'sender:user_data(full_name, avatar_asset), '
      'mail_attachments(id, file_url, file_name, file_type, created_at)';

  final SupabaseClient _client;

  SupabaseMailboxService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  String _normalizeStoragePath(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.startsWith('$_attachmentsBucket/')) {
      return trimmed.substring(_attachmentsBucket.length + 1);
    }
    return trimmed;
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    return const <String, dynamic>{};
  }

  Future<String?> _tryCreateSignedUrl(String rawPath) async {
    final path = _normalizeStoragePath(rawPath);
    if (path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    try {
      return await _client.storage
          .from(_attachmentsBucket)
          .createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }

  Future<MailMessage> _mapMessageRow(Map<String, dynamic> row) async {
    final senderMap = row['sender'] is Map<String, dynamic>
        ? row['sender'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawAttachments = row['mail_attachments'] is List
        ? (row['mail_attachments'] as List<dynamic>)
              .whereType<Map<String, dynamic>>()
              .toList()
        : const <Map<String, dynamic>>[];

    final attachments = await Future.wait(
      rawAttachments.map((rawAtt) async {
        final storagePath = rawAtt['file_url']?.toString() ?? '';
        final signedUrl = await _tryCreateSignedUrl(storagePath);

        return MailAttachment(
          id: rawAtt['id']?.toString() ?? '',
          fileName: rawAtt['file_name']?.toString() ?? 'file',
          assetPath: storagePath,
          signedUrl: signedUrl,
          fileType:
              rawAtt['file_type']?.toString() ?? 'application/octet-stream',
        );
      }),
    );

    return MailMessage(
      id: row['id']?.toString() ?? '',
      sessionId: row['mail_room_counseling_session_id']?.toString() ?? '',
      senderId: row['sender_user_data_id']?.toString() ?? '',
      senderName: senderMap['full_name']?.toString() ?? '',
      senderAvatarAsset: senderMap['avatar_asset']?.toString() ?? '',
      body: row['content']?.toString() ?? '',
      attachments: attachments,
      sentAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  @override
  Future<int> getUnreadCountForSession(String sessionId) async {
    final trimmed = sessionId.trim();
    final currentUserId = _client.auth.currentUser?.id ?? '';
    if (trimmed.isEmpty || currentUserId.isEmpty) return 0;

    final response = await _client
        .from('mail_messages')
        .select('id')
        .eq('mail_room_counseling_session_id', trimmed)
        .neq('sender_user_data_id', currentUserId)
        .eq('is_read', false)
        .count(CountOption.exact);

    return response.count;
  }

  @override
  Future<Map<String, int>> getUnreadCountsForSessions(
    List<String> sessionIds,
  ) async {
    final currentUserId = _client.auth.currentUser?.id ?? '';
    final cleanedIds = sessionIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    if (cleanedIds.isEmpty || currentUserId.isEmpty) return {};

    final rows = await _client
        .from('mail_messages')
        .select('mail_room_counseling_session_id')
        .inFilter('mail_room_counseling_session_id', cleanedIds)
        .neq('sender_user_data_id', currentUserId)
        .eq('is_read', false);

    final counts = <String, int>{};
    for (final raw in (rows as List<dynamic>)) {
      if (raw is! Map<String, dynamic>) continue;
      final sid = raw['mail_room_counseling_session_id']?.toString() ?? '';
      if (sid.isNotEmpty) {
        counts[sid] = (counts[sid] ?? 0) + 1;
      }
    }
    return counts;
  }

  @override
  Future<void> markSessionMessagesAsRead(String sessionId) async {
    final trimmed = sessionId.trim();
    final currentUserId = _client.auth.currentUser?.id ?? '';
    if (trimmed.isEmpty || currentUserId.isEmpty) return;

    await _client
        .from('mail_messages')
        .update({'is_read': true})
        .eq('mail_room_counseling_session_id', trimmed)
        .neq('sender_user_data_id', currentUserId)
        .eq('is_read', false);
  }

  @override
  Future<void> markMessageAsRead(String messageId) async {
    final trimmed = messageId.trim();
    final currentUserId = _client.auth.currentUser?.id ?? '';
    if (trimmed.isEmpty || currentUserId.isEmpty) return;

    await _client
        .from('mail_messages')
        .update({'is_read': true})
        .eq('id', trimmed)
        .neq('sender_user_data_id', currentUserId)
        .eq('is_read', false);
  }

  @override
  Future<List<MailMessage>> getMessagesForSession(
    CounselingBooking booking,
  ) async {
    final sessionId = booking.sessionId.trim();
    if (sessionId.isEmpty) return [];

    final rows = await _client
        .from('mail_messages')
        .select(_messageSelectQuery)
        .eq('mail_room_counseling_session_id', sessionId)
        .order('created_at', ascending: true)
        .order('id', ascending: true);

    final mapRows = (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();

    return Future.wait(mapRows.map(_mapMessageRow));
  }

  @override
  Future<MailMessage?> getMessageById(String messageId) async {
    final trimmed = messageId.trim();
    if (trimmed.isEmpty) return null;

    final row = await _client
        .from('mail_messages')
        .select(_messageSelectQuery)
        .eq('id', trimmed)
        .maybeSingle();

    if (row == null) return null;
    return _mapMessageRow(row);
  }

  @override
  Future<MailMessage> sendMessage({
    required CounselingBooking booking,
    required String senderId,
    required String senderName,
    required String senderAvatarAsset,
    required String body,
    List<MailAttachment> attachments = const [],
  }) async {
    if (booking.isMailReadOnly) {
      throw StateError(
        'Sesi telah berakhir lebih dari 48 jam. Pengiriman pesan ditutup.',
      );
    }
    if (attachments.length > MailboxService.maxAttachmentsPerMessage) {
      throw StateError(
        'Maksimal ${MailboxService.maxAttachmentsPerMessage} file lampiran dalam sekali pengiriman.',
      );
    }
    for (final file in attachments) {
      if (!file.isWithinSizeLimit) {
        throw StateError('Ukuran file melebihi batas maksimal 2 MB.');
      }
    }

    final sessionId = booking.sessionId.trim();
    final effectiveSenderId = _client.auth.currentUser?.id ?? senderId.trim();
    if (sessionId.isEmpty || effectiveSenderId.isEmpty) {
      throw Exception('Sesi percakapan atau akun pengirim tidak valid.');
    }

    // 1. Unggah seluruh lampiran ke bucket privat dengan nama acak non-kolisi
    final uploadedPayloads =
        <
          ({
            String storagePath,
            String fileName,
            String fileType,
            String? signedUrl,
            int sizeInBytes,
          })
        >[];

    for (final att in attachments) {
      final bytes = att.localBytes;
      if (bytes == null || bytes.isEmpty) continue;

      final storagePath = StoragePathHelper.buildObjectPath(
        folder: sessionId,
        originalFileName: att.fileName,
        mimeType: att.fileType,
      );
      final contentType = StoragePathHelper.resolveContentType(storagePath);

      await _client.storage
          .from(_attachmentsBucket)
          .uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );

      final signedUrl = await _tryCreateSignedUrl(storagePath);
      uploadedPayloads.add((
        storagePath: storagePath,
        fileName: att.fileName.length > 150
            ? att.fileName.substring(0, 150)
            : att.fileName,
        fileType: contentType,
        signedUrl: signedUrl,
        sizeInBytes: att.sizeInBytes,
      ));
    }

    // 2. Insert pesan + seluruh lampiran dalam 1 transaksi atomik via RPC
    final rpcResponse = await _client.rpc(
      'send_mail_message_with_attachments',
      params: {
        'p_session_id': sessionId,
        'p_content': body.trim(),
        'p_attachments': [
          for (final item in uploadedPayloads)
            {
              'file_url': item.storagePath,
              'file_name': item.fileName,
              'file_type': item.fileType,
            },
        ],
      },
    );

    final result = _asMap(rpcResponse);
    final messageId = result['id']?.toString() ?? '';
    final sentAt =
        DateTime.tryParse(result['created_at']?.toString() ?? '')?.toLocal() ??
        DateTime.now();

    final savedAttachments = <MailAttachment>[];
    final rawAtts = result['attachments'];
    if (rawAtts is List) {
      for (int i = 0; i < rawAtts.length; i++) {
        final row = _asMap(rawAtts[i]);
        final payload = i < uploadedPayloads.length
            ? uploadedPayloads[i]
            : null;
        savedAttachments.add(
          MailAttachment(
            id: row['id']?.toString() ?? '',
            fileName: row['file_name']?.toString() ?? '',
            assetPath: row['file_url']?.toString() ?? '',
            signedUrl: payload?.signedUrl,
            fileType: row['file_type']?.toString() ?? 'image/jpeg',
            sizeInBytes: payload?.sizeInBytes ?? 0,
          ),
        );
      }
    }

    return MailMessage(
      id: messageId,
      sessionId: sessionId,
      senderId: effectiveSenderId,
      senderName: senderName,
      senderAvatarAsset: senderAvatarAsset,
      body: body.trim(),
      attachments: savedAttachments,
      sentAt: sentAt,
    );
  }

  @override
  VoidCallback subscribeToSession({
    required String sessionId,
    required ValueChanged<String> onNewMessageId,
  }) {
    final trimmed = sessionId.trim();
    if (trimmed.isEmpty) return () {};

    final channelName =
        'mail-room-$trimmed-${DateTime.now().millisecondsSinceEpoch}';
    final channel = _client.channel(channelName);

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'mail_messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'mail_room_counseling_session_id',
            value: trimmed,
          ),
          callback: (payload) {
            final newId = payload.newRecord['id']?.toString().trim() ?? '';
            if (newId.isNotEmpty) {
              onNewMessageId(newId);
            }
          },
        )
        .subscribe();

    return () {
      _client.removeChannel(channel);
    };
  }
}

class MockMailboxService implements MailboxService {
  static final Map<String, List<MailMessage>> _store = {};

  @override
  Future<int> getUnreadCountForSession(String sessionId) async => 0;

  @override
  Future<Map<String, int>> getUnreadCountsForSessions(
    List<String> sessionIds,
  ) async => {};

  @override
  Future<void> markSessionMessagesAsRead(String sessionId) async {}

  @override
  Future<void> markMessageAsRead(String messageId) async {}

  @override
  Future<List<MailMessage>> getMessagesForSession(
    CounselingBooking booking,
  ) async {
    await Future.delayed(const Duration(milliseconds: 180));
    return List.unmodifiable(_store[booking.sessionId] ?? const []);
  }

  @override
  Future<MailMessage?> getMessageById(String messageId) async {
    for (final list in _store.values) {
      for (final msg in list) {
        if (msg.id == messageId) return msg;
      }
    }
    return null;
  }

  @override
  Future<MailMessage> sendMessage({
    required CounselingBooking booking,
    required String senderId,
    required String senderName,
    required String senderAvatarAsset,
    required String body,
    List<MailAttachment> attachments = const [],
  }) async {
    await Future.delayed(const Duration(milliseconds: 220));
    final created = MailMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      sessionId: booking.sessionId,
      senderId: senderId,
      senderName: senderName,
      senderAvatarAsset: senderAvatarAsset,
      body: body.trim(),
      attachments: List<MailAttachment>.from(attachments),
      sentAt: DateTime.now(),
    );
    _store.putIfAbsent(booking.sessionId, () => []).add(created);
    return created;
  }

  @override
  VoidCallback subscribeToSession({
    required String sessionId,
    required ValueChanged<String> onNewMessageId,
  }) => () {};
}
