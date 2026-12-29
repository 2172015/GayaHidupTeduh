/// Model pengajuan, ulasan admin, dan dokumen pendukung verifikasi konselor
/// (`verification_requests`, `verification_reviews`, `verification_docs`).
library;

import 'dart:typed_data';

enum CounselorVerificationStatus {
  unverified,
  pending,
  verified,
  rejected;

  String get dbValue => name;

  static CounselorVerificationStatus fromDbValue(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'pending':
        return CounselorVerificationStatus.pending;
      case 'verified':
      case 'approved':
        return CounselorVerificationStatus.verified;
      case 'rejected':
        return CounselorVerificationStatus.rejected;
      default:
        return CounselorVerificationStatus.unverified;
    }
  }
}

class VerificationDoc {
  final String id;
  final String verificationRequestId;
  final String counselorId;
  final String fileUrl;
  final String fileName;
  final String fileType;
  final DateTime createdAt;

  const VerificationDoc({
    required this.id,
    required this.verificationRequestId,
    this.counselorId = '',
    required this.fileUrl,
    required this.fileName,
    required this.fileType,
    required this.createdAt,
  });

  bool get isPdf =>
      fileType.toLowerCase().contains('pdf') ||
      fileName.toLowerCase().endsWith('.pdf');

  factory VerificationDoc.fromJson(
    Map<String, dynamic> json, {
    String? fallbackCounselorId,
  }) {
    final reqMap = json['verification_requests'] is Map<String, dynamic>
        ? json['verification_requests'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return VerificationDoc(
      id: json['id']?.toString() ?? '',
      verificationRequestId:
          json['verification_request_id']?.toString() ??
          reqMap['id']?.toString() ??
          '',
      counselorId:
          reqMap['counselor_detail_user_data_id']?.toString() ??
          json['counselor_detail_user_data_id']?.toString() ??
          fallbackCounselorId ??
          '',
      fileUrl: json['file_url']?.toString() ?? '',
      fileName: json['file_name']?.toString() ?? '',
      fileType: json['file_type']?.toString() ?? 'application/octet-stream',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }
}

class VerificationReview {
  final String verificationRequestId;
  final String adminUserId;
  final String adminName;
  final String decision; // 'approved' | 'rejected'
  final String? note;
  final DateTime reviewedAt;

  const VerificationReview({
    required this.verificationRequestId,
    required this.adminUserId,
    this.adminName = '',
    required this.decision,
    this.note,
    required this.reviewedAt,
  });

  bool get isApproved => decision.trim().toLowerCase() == 'approved';

  factory VerificationReview.fromJson(Map<String, dynamic> json) {
    final adminMap = json['admin'] is Map<String, dynamic>
        ? json['admin'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return VerificationReview(
      verificationRequestId: json['verification_request_id']?.toString() ?? '',
      adminUserId: json['admin_user_data_id']?.toString() ?? '',
      adminName: adminMap['full_name']?.toString() ?? '',
      decision: json['decision']?.toString() ?? 'rejected',
      note: json['note']?.toString(),
      reviewedAt:
          DateTime.tryParse(json['reviewed_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }
}

class VerificationRequest {
  final String id;
  final String counselorId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final VerificationReview? review;
  final List<VerificationDoc> docs;

  const VerificationRequest({
    required this.id,
    required this.counselorId,
    required this.createdAt,
    required this.updatedAt,
    this.review,
    this.docs = const [],
  });

  bool get isPending => review == null;

  CounselorVerificationStatus get status {
    if (review == null) return CounselorVerificationStatus.pending;
    return review!.isApproved
        ? CounselorVerificationStatus.verified
        : CounselorVerificationStatus.rejected;
  }

  factory VerificationRequest.fromJson(Map<String, dynamic> json) {
    final counselorId = json['counselor_detail_user_data_id']?.toString() ?? '';

    VerificationReview? parsedReview;
    final rawReview = json['verification_reviews'];
    if (rawReview is Map<String, dynamic>) {
      parsedReview = VerificationReview.fromJson(rawReview);
    } else if (rawReview is List &&
        rawReview.isNotEmpty &&
        rawReview.first is Map<String, dynamic>) {
      parsedReview = VerificationReview.fromJson(
        rawReview.first as Map<String, dynamic>,
      );
    }

    final rawDocs = json['verification_docs'];
    final parsedDocs = <VerificationDoc>[
      if (rawDocs is List)
        for (final item in rawDocs)
          if (item is Map<String, dynamic>)
            VerificationDoc.fromJson(item, fallbackCounselorId: counselorId),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return VerificationRequest(
      id: json['id']?.toString() ?? '',
      counselorId: counselorId,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      review: parsedReview,
      docs: parsedDocs,
    );
  }
}

/// Dokumen lokal yang baru dipilih lewat `file_picker` / `image_picker` sebelum disimpan ke Supabase.
class PendingVerificationDoc {
  final String fileName;
  final String fileExt;
  final String mimeType;
  final Uint8List bytes;

  const PendingVerificationDoc({
    required this.fileName,
    required this.fileExt,
    required this.mimeType,
    required this.bytes,
  });

  bool get isPdf => fileExt.toLowerCase() == 'pdf';
}
