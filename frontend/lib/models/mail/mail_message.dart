/// Model pesan percakapan 1-on-1 dan lampiran file pada fitur Mail.
library;

import 'dart:typed_data';

import '../../core/l10n/app_date_formatter.dart';

/// Merepresentasikan satu file lampiran dengan batas ukuran maksimal 2 MB.
class MailAttachment {
  static const int maxFileSizeBytes = 2 * 1024 * 1024;

  final String id;
  final String fileName;

  /// Path aset lokal (untuk fallback/mock) atau path storage bucket.
  final String assetPath;

  /// URL bertanda tangan (*signed URL*) sementara dari Supabase Storage.
  final String? signedUrl;

  /// MIME type file (contoh: `image/jpeg`, `application/pdf`).
  final String fileType;

  /// Ukuran file dalam satuan *byte* (`0` jika tidak disimpan di database).
  final int sizeInBytes;

  /// Bytes file lokal sebelum diunggah ke Supabase Storage.
  final Uint8List? localBytes;

  const MailAttachment({
    required this.id,
    required this.fileName,
    this.assetPath = '',
    this.signedUrl,
    this.fileType = 'image/jpeg',
    this.sizeInBytes = 0,
    this.localBytes,
  });

  bool get isWithinSizeLimit => sizeInBytes <= maxFileSizeBytes;

  bool get isImage {
    final mime = fileType.toLowerCase();
    if (mime.startsWith('image/')) return true;
    final lower = fileName.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');
  }

  bool get isPdf {
    return fileType.toLowerCase() == 'application/pdf' ||
        fileName.toLowerCase().endsWith('.pdf');
  }

  bool get hasSignedUrl => signedUrl != null && signedUrl!.trim().isNotEmpty;

  String get formattedSize {
    if (sizeInBytes <= 0) return '';
    if (sizeInBytes >= 1024 * 1024) {
      final mb = sizeInBytes / (1024 * 1024);
      return '${mb.toStringAsFixed(1)} MB';
    }
    final kb = (sizeInBytes / 1024).ceil();
    return '$kb KB';
  }
}

/// Merepresentasikan satu pesan di dalam ruang percakapan Mail 1-on-1
/// antara klien dan konselor.
class MailMessage {
  final String id;
  final String sessionId;
  final String senderId;
  final String senderName;
  final String senderAvatarAsset;
  final String body;
  final List<MailAttachment> attachments;
  final DateTime sentAt;

  const MailMessage({
    required this.id,
    required this.sessionId,
    required this.senderId,
    required this.senderName,
    required this.senderAvatarAsset,
    required this.body,
    this.attachments = const [],
    required this.sentAt,
  });

  bool isSentBy(String currentUserId) => senderId == currentUserId;

  String get formattedTimestamp {
    final local = sentAt.toLocal();
    final dayLabel = AppDateFormatter.formatRelativeDay(local);
    final timeLabel = AppDateFormatter.formatTime(local);
    return '$dayLabel, $timeLabel';
  }
}
