import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../core/l10n/app_i18n.dart';
import '../core/l10n/locale_controller.dart';
import '../core/utils/storage_path_helper.dart';
import '../models/common/app_settings.dart';
import '../models/counseling/verification_doc.dart';
import '../models/user/user_profile.dart';

abstract class ProfileService {
  Future<UserProfile> getProfile(String userId);
  Future<UserProfile> updateProfile(UserProfile updated);
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    String fileExt = 'jpg',
  });
  Future<List<VerificationDoc>> getVerificationDocs(String counselorId);
  Future<List<VerificationDoc>> uploadVerificationDocs({
    required String counselorId,
    required List<PendingVerificationDoc> docs,
  });
  Future<void> deleteVerificationDoc(VerificationDoc doc);
  Future<String> getVerificationDocSignedUrl(String fileUrl);
  Future<void> changePassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  });
  Future<AppSettings> getSettings(String userId);
  Future<AppSettings> updateSettings({
    required String userId,
    required AppSettings settings,
  });
}

/// Implementasi Supabase-native untuk [ProfileService]
/// (`user_data`, `user_roles`, `counselor_details`, `counselor_verification_status_view`,
/// `verification_requests`, `verification_docs`, `user_settings`, `storage`, & `auth`).
class SupabaseProfileService implements ProfileService {
  static const String _avatarBucket = 'avatars';
  static const String _verifDocsBucket = 'verification-documents';

  final SupabaseClient _client;

  SupabaseProfileService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  /// Batas akhir bulan berjalan pukul 23:59:59 WIB (UTC+7) dalam UTC.
  static DateTime endOfCurrentMonthWibUtc() {
    final nowWib = DateTime.now().toUtc().add(const Duration(hours: 7));
    final lastDayOfMonth = DateTime.utc(nowWib.year, nowWib.month + 1, 0);
    return DateTime.utc(
      lastDayOfMonth.year,
      lastDayOfMonth.month,
      lastDayOfMonth.day,
      23,
      59,
      59,
    ).subtract(const Duration(hours: 7));
  }

  /// Mencari pengajuan verifikasi yang masih pending (belum memiliki `verification_reviews`).
  Future<String?> _findActivePendingRequestId(String counselorId) async {
    final row = await _client
        .from('verification_requests')
        .select('id, verification_reviews(verification_request_id)')
        .eq('counselor_detail_user_data_id', counselorId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (row == null) return null;

    final rawRev = row['verification_reviews'];
    final hasReview =
        (rawRev is Map && rawRev.isNotEmpty) ||
        (rawRev is List && rawRev.isNotEmpty);

    if (hasReview) return null;
    final reqId = row['id']?.toString() ?? '';
    return reqId.isEmpty ? null : reqId;
  }

  /// Memakai ulang `verification_requests` yang masih pending (Opsi A),
  /// atau membuat pengajuan baru jika belum ada / pengajuan terakhir sudah diputus Admin.
  Future<String> _ensurePendingVerificationRequest(String counselorId) async {
    final existingPendingId = await _findActivePendingRequestId(counselorId);
    if (existingPendingId != null) {
      await _client
          .from('verification_requests')
          .update({'updated_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', existingPendingId);
      return existingPendingId;
    }

    final created = await _client
        .from('verification_requests')
        .insert({'counselor_detail_user_data_id': counselorId})
        .select('id')
        .single();

    return created['id'].toString();
  }

  Map<String, dynamic> _mergeCounselorVerificationRow(
    Map<String, dynamic> userRow,
    Map<String, dynamic>? verifRow,
  ) {
    if (verifRow == null) return userRow;

    final rawDetail = userRow['counselor_details'];
    Map<String, dynamic>? detailMap;
    if (rawDetail is Map<String, dynamic>) {
      detailMap = Map<String, dynamic>.from(rawDetail);
    } else if (rawDetail is List &&
        rawDetail.isNotEmpty &&
        rawDetail.first is Map<String, dynamic>) {
      detailMap = Map<String, dynamic>.from(
        rawDetail.first as Map<String, dynamic>,
      );
    }

    if (detailMap == null) return userRow;

    detailMap['verification_status'] = verifRow['verification_status'];
    detailMap['verified_grace_until'] = verifRow['verified_grace_until'];
    detailMap['verification_note'] = verifRow['verification_note'];
    detailMap['is_verified'] = verifRow['is_verified'];
    detailMap['latest_request_id'] = verifRow['latest_request_id'];
    detailMap['latest_review_admin_name'] =
        verifRow['latest_review_admin_name'];
    detailMap['latest_reviewed_at'] = verifRow['latest_reviewed_at'];

    final merged = Map<String, dynamic>.from(userRow);
    merged['counselor_details'] = detailMap;
    return merged;
  }

  @override
  Future<UserProfile> getProfile(String userId) async {
    final targetId = userId.trim().isNotEmpty
        ? userId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) {
      throw Exception(AppI18n.t('profil_galat_sesi'));
    }

    final row = await _client
        .from('user_data')
        .select('*, user_roles(*), counselor_details(*)')
        .eq('id', targetId)
        .isFilter('deleted_at', null)
        .single();

    Map<String, dynamic> hydratedRow = row;
    if (row['counselor_details'] != null) {
      final verifRow = await _client
          .from('counselor_verification_status_view')
          .select('*')
          .eq('user_data_id', targetId)
          .maybeSingle();
      hydratedRow = _mergeCounselorVerificationRow(row, verifRow);
    }

    final authUser = _client.auth.currentUser;
    final email = (authUser != null && authUser.id == targetId)
        ? (authUser.email ?? '')
        : '';

    return UserProfile.fromSupabase(hydratedRow, email: email);
  }

  @override
  Future<UserProfile> updateProfile(UserProfile updated) async {
    try {
      await _client
          .from('user_data')
          .update(updated.toProfileUpdateMap())
          .eq('id', updated.id);

      if (updated.isCounselor && updated.counselorDetail != null) {
        final nextDetail = updated.counselorDetail!;
        final nextProf = nextDetail.professionTitle.trim();
        final nextSpec = nextDetail.specialty.trim();

        final existing = await _client
            .from('counselor_details')
            .select('profession_title, specialty')
            .eq('user_data_id', updated.id)
            .maybeSingle();

        final oldProf = existing?['profession_title']?.toString().trim() ?? '';
        final oldSpec = existing?['specialty']?.toString().trim() ?? '';
        final credentialChanged = oldProf != nextProf || oldSpec != nextSpec;

        await _client
            .from('counselor_details')
            .update({
              'profession_title': nextProf,
              'specialty': nextSpec,
              'default_fee': nextDetail.feePerSession,
            })
            .eq('user_data_id', updated.id);

        if (credentialChanged) {
          await _ensurePendingVerificationRequest(updated.id);
        }
      }

      return await getProfile(updated.id);
    } on PostgrestException catch (e) {
      final msg = e.message.toLowerCase();
      if (e.code == '23505' || msg.contains('username')) {
        throw Exception(AppI18n.t('auth_galat_username_terpakai'));
      }
      throw Exception(AppI18n.t('profil_galat_simpan'));
    }
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    String fileExt = 'jpg',
  }) async {
    final targetId = userId.trim().isNotEmpty
        ? userId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) {
      throw Exception(AppI18n.t('profil_galat_sesi'));
    }

    final objectPath = StoragePathHelper.buildObjectPath(
      folder: targetId,
      fallbackExtension: fileExt,
    );
    final contentType = StoragePathHelper.resolveContentType(objectPath);

    try {
      await _client.storage
          .from(_avatarBucket)
          .uploadBinary(
            objectPath,
            bytes,
            fileOptions: FileOptions(
              cacheControl: '3600',
              upsert: false,
              contentType: contentType,
            ),
          );

      return _client.storage.from(_avatarBucket).getPublicUrl(objectPath);
    } on StorageException catch (e) {
      debugPrint('Supabase uploadAvatar StorageException: ${e.message}');
      throw Exception(AppI18n.t('avatar_galat_unggah'));
    } catch (e) {
      debugPrint('Supabase uploadAvatar error: $e');
      throw Exception(AppI18n.t('avatar_galat_unggah'));
    }
  }

  /// Mengambil dokumen pada pengajuan verifikasi yang sedang pending (masih dapat diedit/dihapus).
  @override
  Future<List<VerificationDoc>> getVerificationDocs(String counselorId) async {
    final targetId = counselorId.trim().isNotEmpty
        ? counselorId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) return [];

    final pendingRequestId = await _findActivePendingRequestId(targetId);
    if (pendingRequestId == null) return [];

    final rows = await _client
        .from('verification_docs')
        .select('*')
        .eq('verification_request_id', pendingRequestId)
        .order('created_at', ascending: false);

    return [
      for (final row in rows as List<dynamic>)
        if (row is Map<String, dynamic>)
          VerificationDoc.fromJson(row, fallbackCounselorId: targetId),
    ];
  }

  @override
  Future<List<VerificationDoc>> uploadVerificationDocs({
    required String counselorId,
    required List<PendingVerificationDoc> docs,
  }) async {
    if (docs.isEmpty) return [];
    final targetId = counselorId.trim().isNotEmpty
        ? counselorId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) {
      throw Exception(AppI18n.t('profil_galat_sesi'));
    }

    final uploaded = <VerificationDoc>[];

    try {
      final requestId = await _ensurePendingVerificationRequest(targetId);

      for (final doc in docs) {
        final objectPath = StoragePathHelper.buildObjectPath(
          folder: targetId,
          originalFileName: doc.fileName,
          mimeType: doc.mimeType,
          fallbackExtension: doc.fileExt,
        );
        final contentType = StoragePathHelper.resolveContentType(objectPath);

        await _client.storage
            .from(_verifDocsBucket)
            .uploadBinary(
              objectPath,
              doc.bytes,
              fileOptions: FileOptions(
                cacheControl: '3600',
                upsert: false,
                contentType: contentType,
              ),
            );

        final inserted = await _client
            .from('verification_docs')
            .insert({
              'verification_request_id': requestId,
              'file_url': objectPath,
              'file_name': doc.fileName.length > 150
                  ? doc.fileName.substring(0, 150)
                  : doc.fileName,
              'file_type': contentType,
            })
            .select('*')
            .single();

        uploaded.add(
          VerificationDoc.fromJson(inserted, fallbackCounselorId: targetId),
        );
      }

      return uploaded;
    } catch (e) {
      debugPrint('Supabase uploadVerificationDocs error: $e');
      throw Exception(AppI18n.t('verif_dokumen_galat_unggah'));
    }
  }

  @override
  Future<void> deleteVerificationDoc(VerificationDoc doc) async {
    try {
      await _client.from('verification_docs').delete().eq('id', doc.id);

      if (doc.fileUrl.trim().isNotEmpty) {
        try {
          await _client.storage.from(_verifDocsBucket).remove([doc.fileUrl]);
        } catch (e) {
          debugPrint('Ignore storage remove warning: $e');
        }
      }
    } catch (e) {
      debugPrint('Supabase deleteVerificationDoc error: $e');
      throw Exception(AppI18n.t('verif_dokumen_galat_hapus'));
    }
  }

  @override
  Future<String> getVerificationDocSignedUrl(String fileUrl) async {
    return _client.storage
        .from(_verifDocsBucket)
        .createSignedUrl(fileUrl, 60 * 15);
  }

  @override
  Future<void> changePassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    if (oldPassword == newPassword) {
      throw Exception(AppI18n.t('profil_galat_sandi_sama'));
    }

    final currentEmail = _client.auth.currentUser?.email;
    if (currentEmail == null || currentEmail.isEmpty) {
      throw Exception(AppI18n.t('profil_galat_sesi'));
    }

    try {
      await _client.auth.signInWithPassword(
        email: currentEmail,
        password: oldPassword,
      );
    } on AuthException {
      throw Exception(AppI18n.t('profil_galat_sandi_lama'));
    }

    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('same password') || msg.contains('different')) {
        throw Exception(AppI18n.t('profil_galat_sandi_sama'));
      }
      throw Exception(AppI18n.t('profil_galat_ganti_sandi'));
    }
  }

  @override
  Future<AppSettings> getSettings(String userId) async {
    final targetId = userId.trim().isNotEmpty
        ? userId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) return const AppSettings();

    final row = await _client
        .from('user_settings')
        .select('settings')
        .eq('user_data_id', targetId)
        .maybeSingle();

    final rawSettings = row?['settings'] is Map<String, dynamic>
        ? row!['settings'] as Map<String, dynamic>
        : null;
    final parsed = AppSettings.fromJson(rawSettings);

    await LocaleController.instance.applyFromRemote(parsed.language.code);
    return parsed;
  }

  @override
  Future<AppSettings> updateSettings({
    required String userId,
    required AppSettings settings,
  }) async {
    final targetId = userId.trim().isNotEmpty
        ? userId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) {
      throw Exception(AppI18n.t('profil_galat_sesi'));
    }

    final existingRow = await _client
        .from('user_settings')
        .select('settings')
        .eq('user_data_id', targetId)
        .maybeSingle();

    final merged = <String, dynamic>{
      if (existingRow?['settings'] is Map<String, dynamic>)
        ...(existingRow!['settings'] as Map<String, dynamic>),
      ...settings.toJson(),
    };

    await _client
        .from('user_settings')
        .update({'settings': merged})
        .eq('user_data_id', targetId);

    await LocaleController.instance.setLanguage(
      settings.language.toLanguageMode(),
    );
    return settings;
  }
}
