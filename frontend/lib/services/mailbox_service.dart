/// Layanan percakapan Mail 1-on-1 antara klien dan konselor.
library;

import '../models/counseling/counseling_booking.dart';
import '../models/mail/mail_message.dart';

abstract class MailboxService {
  /// Batas maksimal karakter teks per pengiriman pesan.
  static const int maxMessageLength = 500;

  /// Batas maksimal jumlah file lampiran dalam sekali pengiriman.
  static const int maxAttachmentsPerMessage = 3;

  /// Batas maksimal ukuran per file lampiran (`2 MB`).
  static const int maxAttachmentSizeBytes = MailAttachment.maxFileSizeBytes;

  /// Mengambil seluruh riwayat pesan 1-on-1 pada sesi/konselor terkait.
  Future<List<MailMessage>> getMessagesForSession(CounselingBooking booking);

  /// Mengirim pesan baru beserta maksimal 3 lampiran (maks. 2 MB/file).
  Future<MailMessage> sendMessage({
    required CounselingBooking booking,
    required String senderId,
    required String senderName,
    required String senderAvatarAsset,
    required String body,
    List<MailAttachment> attachments = const [],
  });
}

class MockMailboxService implements MailboxService {
  static final List<MailMessage> _messages = [
    MailMessage(
      id: 'msg-1',
      sessionId: '#CS-2089202612',
      senderId: 'c2',
      senderName: 'Clara Elson, Psikolog',
      senderAvatarAsset: 'assets/images/profilepicture/pp2.png',
      body: 'Halo Dave, saya sudah meninjau catatan persiapanmu. Jika ada hal spesifik yang ingin kamu ceritakan sebelum sesi dimulai, silakan kirimkan di sini ya.',
      sentAt: DateTime(2026, 11, 19, 10, 0),
    ),
    MailMessage(
      id: 'msg-2',
      sessionId: '#CS-2089202612',
      senderId: '278392',
      senderName: 'Dave Andrew',
      senderAvatarAsset: 'assets/images/profilepicture/pp1.png',
      body: 'Terima kasih Kak Clara, ini catatan refleksi mingguan dan latihan pernapasan yang sudah saya coba minggu ini.',
      attachments: const [
        MailAttachment(
          id: 'att-1',
          fileName: 'refleksi_mingguan.png',
          assetPath: 'assets/images/homepage/Streak3-png.png',
          sizeInBytes: 840 * 1024,
        ),
        MailAttachment(
          id: 'att-2',
          fileName: 'catatan_harian.png',
          assetPath: 'assets/images/homepage/Streak4-png.png',
          sizeInBytes: 1250 * 1024,
        ),
      ],
      sentAt: DateTime(2026, 11, 19, 10, 6),
    ),
    MailMessage(
      id: 'msg-3',
      sessionId: '#CS-2089202610',
      senderId: 'c2',
      senderName: 'Clara Elson, Psikolog',
      senderAvatarAsset: 'assets/images/profilepicture/pp2.png',
      body: 'Terima kasih sudah berbagi cerita pada sesi hari ini. Jangan lupa luangkan jeda istirahat di sela aktivitasmu.',
      sentAt: DateTime(2026, 11, 18, 12, 15),
    ),
  ];

  static final Set<String> _seededCheckoutNoteSessions = {};

  @override
  Future<List<MailMessage>> getMessagesForSession(
    CounselingBooking booking,
  ) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final counselor = booking.primaryItem.counselor;
    final checkoutNote = booking.counselorMessages[counselor.id]?.trim() ?? '';

    if (checkoutNote.isNotEmpty &&
        !_seededCheckoutNoteSessions.contains(booking.sessionId)) {
      _seededCheckoutNoteSessions.add(booking.sessionId);
      _messages.add(
        MailMessage(
          id: 'msg-init-${booking.sessionId}',
          sessionId: booking.sessionId,
          senderId: booking.userId,
          senderName: 'Dave Andrew',
          senderAvatarAsset: 'assets/images/profilepicture/pp1.png',
          body: checkoutNote,
          sentAt: booking.createdAt,
        ),
      );
    }

    final sessionMessages =
        _messages.where((m) => m.sessionId == booking.sessionId).toList()
          ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

    return sessionMessages;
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
    if (attachments.length > MailboxService.maxAttachmentsPerMessage) {
      throw StateError(
        'Maksimal ${MailboxService.maxAttachmentsPerMessage} file dalam sekali pengiriman.',
      );
    }

    for (final file in attachments) {
      if (!file.isWithinSizeLimit) {
        throw StateError(
          'Ukuran file "${file.fileName}" melebihi batas maksimal 2 MB.',
        );
      }
    }

    final trimmedBody = body.trim();
    if (trimmedBody.length > MailboxService.maxMessageLength) {
      throw StateError(
        'Pesan melebihi batas maksimal ${MailboxService.maxMessageLength} karakter.',
      );
    }

    await Future.delayed(const Duration(milliseconds: 250));
    final now = DateTime.now();

    final created = MailMessage(
      id: 'msg-${now.millisecondsSinceEpoch}',
      sessionId: booking.sessionId,
      senderId: senderId,
      senderName: senderName,
      senderAvatarAsset: senderAvatarAsset,
      body: trimmedBody,
      attachments: List<MailAttachment>.from(attachments),
      sentAt: now,
    );

    _messages.add(created);
    return created;
  }
}
