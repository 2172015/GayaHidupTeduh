/// Model pesan percakapan 1-on-1 dan lampiran file pada fitur Mail.
library;

/// Merepresentasikan satu file lampiran dengan batas ukuran maksimal 2 MB.
class MailAttachment {
  /// Batas maksimal ukuran per file (`2 MB`).
  static const int maxFileSizeBytes = 2 * 1024 * 1024;

  /// ID unik lampiran.
  final String id;

  /// Nama file lampiran.
  final String fileName;

  /// Path aset atau file lokal gambar/dokumen.
  final String assetPath;

  /// Ukuran file dalam satuan *byte*.
  final int sizeInBytes;

  const MailAttachment({
    required this.id,
    required this.fileName,
    required this.assetPath,
    required this.sizeInBytes,
  });

  /// Mengecek apakah ukuran file memenuhi batas maksimal 2 MB.
  bool get isWithinSizeLimit => sizeInBytes <= maxFileSizeBytes;

  /// Label ukuran file yang mudah dibaca (contoh: `'1.4 MB'` atau `'640 KB'`).
  String get formattedSize {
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
  /// ID unik pesan.
  final String id;

  /// ID sesi konseling terkait.
  final String sessionId;

  /// ID akun pengirim pesan (digunakan untuk menentukan [SenderBubble] vs [ReceiverBubble]).
  final String senderId;

  /// Nama tampilan pengirim.
  final String senderName;

  /// Path avatar pengirim.
  final String senderAvatarAsset;

  /// Isi teks pesan.
  final String body;

  /// Daftar lampiran file (maksimal 3 file per pengiriman, masing-masing maks. 2 MB).
  final List<MailAttachment> attachments;

  /// Waktu pengiriman pesan.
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

  /// Mengembalikan `true` jika pesan dikirim oleh pengguna yang sedang membuka layar
  /// (berlaku baik dari sudut pandang klien maupun konselor).
  bool isSentBy(String currentUserId) => senderId == currentUserId;

  String get formattedTimestamp {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hour12 = sentAt.hour == 0
        ? 12
        : (sentAt.hour > 12 ? sentAt.hour - 12 : sentAt.hour);
    final minute = sentAt.minute.toString().padLeft(2, '0');
    final period = sentAt.hour >= 12 ? 'PM' : 'AM';
    return '${months[sentAt.month - 1]} ${sentAt.day}, ${hour12.toString().padLeft(2, '0')}:$minute $period';
  }
}
