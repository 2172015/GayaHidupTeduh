/// Helper pembuatan nama file acak kriptografis (non-kolisi) untuk Supabase Storage.
library;

import 'dart:math';

class StoragePathHelper {
  StoragePathHelper._();

  static final Random _secureRandom = Random.secure();

  static const Set<String> _allowedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'pdf',
  };

  /// Menghasilkan nama file unik berbasis timestamp UTC (base36) + 128-bit random hex
  /// sehingga nama file asli tidak terekspos di URL dan tidak pernah bertabrakan.
  static String generateUniqueFileName({
    String? originalFileName,
    String? mimeType,
    String fallbackExtension = 'jpg',
  }) {
    final ext = resolveSafeExtension(
      originalFileName: originalFileName,
      mimeType: mimeType,
      fallbackExtension: fallbackExtension,
    );
    final timeToken = DateTime.now()
        .toUtc()
        .microsecondsSinceEpoch
        .toRadixString(36);
    final randomHex = _generateSecureHex(16); // 16 byte = 32 karakter hex
    return '${timeToken}_$randomHex.$ext';
  }

  /// Membangun path objek Storage sambil mempertahankan folder prefix wajib RLS
  /// (mis. `<userId>/...`, `<sessionId>/...`, `mood-dimensions/...`).
  static String buildObjectPath({
    required String folder,
    String? originalFileName,
    String? mimeType,
    String fallbackExtension = 'jpg',
  }) {
    final cleanFolder = folder.trim().replaceAll(RegExp(r'^/+|/+$'), '');
    final fileName = generateUniqueFileName(
      originalFileName: originalFileName,
      mimeType: mimeType,
      fallbackExtension: fallbackExtension,
    );
    if (cleanFolder.isEmpty) return fileName;
    return '$cleanFolder/$fileName';
  }

  /// Menentukan ekstensi file yang diizinkan dari MIME type atau nama file asli.
  static String resolveSafeExtension({
    String? originalFileName,
    String? mimeType,
    String fallbackExtension = 'jpg',
  }) {
    final normalizedMime = mimeType?.trim().toLowerCase() ?? '';
    switch (normalizedMime) {
      case 'image/jpeg':
      case 'image/jpg':
        return 'jpg';
      case 'image/png':
        return 'png';
      case 'image/webp':
        return 'webp';
      case 'application/pdf':
        return 'pdf';
    }

    final rawName = originalFileName?.trim() ?? '';
    final dotIndex = rawName.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < rawName.length - 1) {
      final ext = rawName.substring(dotIndex + 1).toLowerCase();
      if (ext == 'jpeg') return 'jpg';
      if (_allowedExtensions.contains(ext)) return ext;
    }

    final cleanFallback = fallbackExtension.trim().toLowerCase().replaceAll(
      '.',
      '',
    );
    return _allowedExtensions.contains(cleanFallback) ? cleanFallback : 'jpg';
  }

  /// Mengembalikan MIME type valid sesuai kebijakan bucket Storage.
  static String resolveContentType(String fileNameOrPath) {
    final ext = resolveSafeExtension(originalFileName: fileNameOrPath);
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      default:
        return 'image/jpeg';
    }
  }

  static String _generateSecureHex(int byteLength) {
    final buffer = StringBuffer();
    for (var i = 0; i < byteLength; i++) {
      final byte = _secureRandom.nextInt(256);
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
