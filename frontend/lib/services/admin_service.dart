/// Layanan Supabase-native khusus POV Admin (ROL003).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../core/l10n/app_i18n.dart';
import '../core/utils/storage_path_helper.dart';
import '../models/admin/admin_models.dart';
import '../models/common/payment_method_type.dart';
import '../models/counseling/verification_doc.dart';
import '../models/user/user_gender.dart';
import '../models/user/user_profile.dart';

abstract class AdminService {
  Future<AdminDashboardStats> getDashboardStats();

  // Manajemen User & Verifikasi Konselor
  Future<List<UserProfile>> getUsers({
    String? roleId,
    String? verificationStatus,
    String? searchQuery,
  });
  Future<UserProfile> getUserById(String userId);
  Future<String> createUser({
    required String email,
    required String password,
    required String username,
    required String fullName,
    required String roleId,
    required UserGender gender,
    String phone = '',
    String bio = '',
    String? professionTitle,
    String? specialty,
    int? defaultFee,
    CounselorVerificationStatus verificationStatus =
        CounselorVerificationStatus.verified,
  });
  Future<UserProfile> updateUser({
    required String userId,
    required String fullName,
    required String username,
    required String phone,
    required UserGender gender,
    String? bio,
    bool isCounselor = false,
    String? professionTitle,
    String? specialty,
    int? defaultFee,
  });
  Future<void> deleteUser(String userId);
  Future<List<VerificationDoc>> getCounselorVerificationDocs(
    String counselorId,
  );
  Future<List<VerificationRequest>> getCounselorVerificationRequests(
    String counselorId,
  );
  Future<String> getVerificationDocSignedUrl(String fileUrl);
  Future<UserProfile> reviewCounselorVerification({
    required String counselorId,
    required bool approve,
    String? note,
  });

  // Transaksi (Read-Only) & Activity Logs
  Future<List<AdminTransaction>> getTransactions({
    String? paymentStatus,
    String? clientId,
    String? counselorId,
    String? sessionId,
    String? searchQuery,
  });
  Future<List<AdminActivityLog>> getUserActivityLogs(
    String userId, {
    int limit = 100,
  });

  // Master Data (Diary Aspects & Mood Dimensions CRUD; Vouchers toggle aktif/nonaktif)
  Future<String> uploadMasterAssetImage({
    required String folder,
    required Uint8List bytes,
  });

  Future<List<AdminDiaryAspect>> getDiaryAspects();
  Future<AdminDiaryAspect> saveDiaryAspect({
    String? id,
    required String aspectCategory,
    required String question,
    required String description,
    required String iconName,
    required bool isActive,
  });
  Future<void> toggleDiaryAspectActive(String id, bool isActive);

  Future<List<AdminMoodDimension>> getMoodDimensions();
  Future<AdminMoodDimension> saveMoodDimension({
    String? id,
    required String dimension,
    required String question,
    required String imageUrl,
    required bool isNegative,
    required bool isActive,
  });
  Future<void> toggleMoodDimensionActive(String id, bool isActive);

  Future<List<AdminVoucher>> getVouchers();
  Future<void> toggleVoucherActive(String id, bool isActive);
}

class SupabaseAdminService implements AdminService {
  static const String _verifDocsBucket = 'verification-documents';
  static const String _masterAssetsBucket = 'master-assets';

  static const String _transactionSelectQuery = '''
    id, user_data_id, payment_method, discount_amount, total_payment,
    payment_status, paid_at, created_at,
    client:user_data!transactions_user_data_id_fkey(id, user_code, full_name, username),
    transaction_details(
      subtotal_price, counseling_session_id,
      counseling_sessions(
        id, status,
        counseling_schedules(schedule_date, start_time, end_time),
        counselor:user_data!counseling_sessions_counselor_user_data_id_fkey(
          id, user_code, full_name, username
        )
      )
    ),
    used_vouchers(
      user_vouchers(
        vouchers(code, title)
      )
    )
  ''';

  final SupabaseClient _client;

  SupabaseAdminService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  Future<void> _logAdminAction(String action, String description) async {
    final adminId = _client.auth.currentUser?.id;
    if (adminId == null || adminId.isEmpty) return;
    try {
      await _client.from('user_activity_logs').insert({
        'user_data_id': adminId,
        'action': action,
        'description': description.length > 255
            ? description.substring(0, 255)
            : description,
      });
    } catch (e) {
      debugPrint('SupabaseAdminService logAdminAction warning: $e');
    }
  }

  String _formatTimeRange(String? startRaw, String? endRaw) {
    final s = (startRaw ?? '').trim();
    final e = (endRaw ?? '').trim();
    if (s.isEmpty || e.isEmpty) return '';
    final start = s.length >= 5 ? s.substring(0, 5) : s;
    final end = e.length >= 5 ? e.substring(0, 5) : e;
    return '$start - $end';
  }

  Map<String, dynamic> _attachVerificationStatus(
    Map<String, dynamic> userRow,
    Map<String, Map<String, dynamic>> verifByUserId,
  ) {
    final userId = userRow['id']?.toString() ?? '';
    final verifRow = verifByUserId[userId];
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

  Future<Map<String, Map<String, dynamic>>> _fetchVerificationStatusMap(
    List<String> counselorIds,
  ) async {
    final ids = counselorIds
        .where((id) => id.trim().isNotEmpty)
        .toSet()
        .toList();
    if (ids.isEmpty) return const {};

    final rows = await _client
        .from('counselor_verification_status_view')
        .select('*')
        .inFilter('user_data_id', ids);

    final map = <String, Map<String, dynamic>>{};
    for (final raw in rows as List<dynamic>) {
      if (raw is! Map<String, dynamic>) continue;
      final uid = raw['user_data_id']?.toString() ?? '';
      if (uid.isNotEmpty) map[uid] = raw;
    }
    return map;
  }

  // ===========================================================================
  // DASHBOARD KPI
  // ===========================================================================

  @override
  Future<AdminDashboardStats> getDashboardStats() async {
    final nowLocal = DateTime.now();
    final monthStartUtc = DateTime(
      nowLocal.year,
      nowLocal.month,
      1,
    ).toUtc().toIso8601String();

    final (userRows, verifRows, trxRows, activeSessionRows) = await (
      _client
          .from('user_data')
          .select('*, user_roles(*), counselor_details(*)')
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false),
      _client.from('counselor_verification_status_view').select('*'),
      _client
          .from('transactions')
          .select('id, payment_status, total_payment, paid_at, created_at')
          .isFilter('deleted_at', null),
      _client.from('counseling_sessions').select('id').inFilter(
        'status',
        const ['scheduled', 'ongoing'],
      ),
    ).wait;

    final verifMap = <String, Map<String, dynamic>>{};
    for (final raw in verifRows as List<dynamic>) {
      if (raw is! Map<String, dynamic>) continue;
      final uid = raw['user_data_id']?.toString() ?? '';
      if (uid.isNotEmpty) verifMap[uid] = raw;
    }

    int clients = 0;
    int counselors = 0;
    int admins = 0;
    final pendingCounselors = <UserProfile>[];

    for (final raw in (userRows as List<dynamic>)) {
      if (raw is! Map<String, dynamic>) continue;
      final hydrated = _attachVerificationStatus(raw, verifMap);
      final profile = UserProfile.fromSupabase(hydrated);
      if (profile.isClient) {
        clients++;
      } else if (profile.isCounselor) {
        counselors++;
        if (profile.counselorDetail?.verificationStatus ==
            CounselorVerificationStatus.pending) {
          pendingCounselors.add(profile);
        }
      } else if (profile.isAdmin) {
        admins++;
      }
    }

    int paidThisMonth = 0;
    int revenueThisMonth = 0;
    int pendingTrx = 0;
    final monthStart = DateTime.parse(monthStartUtc);

    for (final raw in (trxRows as List<dynamic>)) {
      if (raw is! Map<String, dynamic>) continue;
      final status = raw['payment_status']?.toString().toLowerCase() ?? '';
      if (status == 'pending') {
        pendingTrx++;
      } else if (status == 'paid') {
        final ts = DateTime.tryParse(
          (raw['paid_at'] ?? raw['created_at'])?.toString() ?? '',
        )?.toUtc();
        if (ts != null && !ts.isBefore(monthStart)) {
          paidThisMonth++;
          revenueThisMonth += (raw['total_payment'] as num?)?.toInt() ?? 0;
        }
      }
    }

    return AdminDashboardStats(
      totalClients: clients,
      totalCounselors: counselors,
      totalAdmins: admins,
      pendingVerifications: pendingCounselors.length,
      paidTransactionsThisMonth: paidThisMonth,
      pendingTransactionsCount: pendingTrx,
      revenueThisMonth: revenueThisMonth,
      activeSessionsCount: (activeSessionRows as List<dynamic>).length,
      pendingCounselors: pendingCounselors,
    );
  }

  // ===========================================================================
  // MANAJEMEN USER & VERIFIKASI KONSELOR
  // ===========================================================================

  @override
  Future<List<UserProfile>> getUsers({
    String? roleId,
    String? verificationStatus,
    String? searchQuery,
  }) async {
    var query = _client
        .from('user_data')
        .select('*, user_roles(*), counselor_details(*)')
        .isFilter('deleted_at', null);

    if (roleId != null && roleId.trim().isNotEmpty) {
      query = query.eq('user_role_id', roleId.trim());
    }

    final rows = await query.order('created_at', ascending: false);
    final rawList = (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();

    final counselorIds = rawList
        .where((r) => r['counselor_details'] != null)
        .map((r) => r['id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toList();
    final verifMap = await _fetchVerificationStatusMap(counselorIds);

    final q = searchQuery?.trim().toLowerCase() ?? '';
    final verifFilter = verificationStatus?.trim().toLowerCase() ?? '';

    final result = <UserProfile>[];
    for (final raw in rawList) {
      final hydrated = _attachVerificationStatus(raw, verifMap);
      final profile = UserProfile.fromSupabase(hydrated);

      if (verifFilter.isNotEmpty) {
        if (!profile.isCounselor) continue;
        final status =
            profile.counselorDetail?.verificationStatus.dbValue ?? 'unverified';
        if (status != verifFilter) continue;
      }

      if (q.isNotEmpty) {
        final haystack = [
          profile.fullName,
          profile.username,
          profile.userCode,
          profile.phoneNumber,
          profile.counselorDetail?.professionTitle ?? '',
          profile.counselorDetail?.specialty ?? '',
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) continue;
      }

      result.add(profile);
    }

    return result;
  }

  @override
  Future<UserProfile> getUserById(String userId) async {
    final row = await _client
        .from('user_data')
        .select('*, user_roles(*), counselor_details(*)')
        .eq('id', userId)
        .isFilter('deleted_at', null)
        .single();

    Map<String, dynamic> hydrated = row;
    if (row['counselor_details'] != null) {
      final verifMap = await _fetchVerificationStatusMap([userId]);
      hydrated = _attachVerificationStatus(row, verifMap);
    }

    return UserProfile.fromSupabase(hydrated);
  }

  @override
  Future<String> createUser({
    required String email,
    required String password,
    required String username,
    required String fullName,
    required String roleId,
    required UserGender gender,
    String phone = '',
    String bio = '',
    String? professionTitle,
    String? specialty,
    int? defaultFee,
    CounselorVerificationStatus verificationStatus =
        CounselorVerificationStatus.verified,
  }) async {
    try {
      final result = await _client.rpc(
        'admin_create_user',
        params: {
          'p_email': email.trim(),
          'p_password': password,
          'p_username': username.trim(),
          'p_full_name': fullName.trim(),
          'p_user_role_id': roleId,
          'p_gender': UserProfile.genderToDbValue(gender),
          'p_phone': phone.trim(),
          'p_bio': bio.trim(),
          'p_profession_title': professionTitle?.trim() ?? 'Konselor',
          'p_specialty': specialty?.trim() ?? '',
          'p_default_fee': defaultFee ?? 150000,
          'p_verification_status': verificationStatus.dbValue,
        },
      );

      final createdId = result?.toString() ?? '';
      if (createdId.isEmpty) {
        throw Exception(AppI18n.t('admin_galat_buat_user'));
      }
      return createdId;
    } on PostgrestException catch (e) {
      throw Exception(
        e.message.isNotEmpty ? e.message : AppI18n.t('admin_galat_buat_user'),
      );
    }
  }

  @override
  Future<UserProfile> updateUser({
    required String userId,
    required String fullName,
    required String username,
    required String phone,
    required UserGender gender,
    String? bio,
    bool isCounselor = false,
    String? professionTitle,
    String? specialty,
    int? defaultFee,
  }) async {
    try {
      final trimmedBio = bio?.trim();
      await _client
          .from('user_data')
          .update({
            'full_name': fullName.trim(),
            'username': username.trim(),
            'phone': phone.trim(),
            'gender': UserProfile.genderToDbValue(gender),
            'bio': (trimmedBio == null || trimmedBio.isEmpty)
                ? null
                : trimmedBio,
          })
          .eq('id', userId);

      if (isCounselor) {
        final payload = <String, dynamic>{};
        if (professionTitle != null && professionTitle.trim().isNotEmpty) {
          payload['profession_title'] = professionTitle.trim();
        }
        if (specialty != null) {
          payload['specialty'] = specialty.trim();
        }
        if (defaultFee != null && defaultFee >= 0) {
          payload['default_fee'] = defaultFee;
        }
        if (payload.isNotEmpty) {
          await _client
              .from('counselor_details')
              .update(payload)
              .eq('user_data_id', userId);
        }
      }

      await _logAdminAction(
        'UPDATE_USER',
        'Memperbarui data pengguna ${fullName.trim()} (@${username.trim()}).',
      );
      return await getUserById(userId);
    } on PostgrestException catch (e) {
      if (e.code == '23505' || e.message.toLowerCase().contains('username')) {
        throw Exception(AppI18n.t('auth_galat_username_terpakai'));
      }
      throw Exception(AppI18n.t('profil_galat_simpan'));
    }
  }

  @override
  Future<void> deleteUser(String userId) async {
    final currentAdminId = _client.auth.currentUser?.id;
    if (currentAdminId == userId) {
      throw Exception(AppI18n.t('admin_galat_hapus_diri'));
    }

    try {
      await _client.rpc(
        'admin_soft_delete_user',
        params: {'p_target_user_id': userId},
      );
    } on PostgrestException catch (e) {
      throw Exception(
        e.message.isNotEmpty ? e.message : AppI18n.t('admin_galat_muat'),
      );
    }
  }

  @override
  Future<List<VerificationRequest>> getCounselorVerificationRequests(
    String counselorId,
  ) async {
    final rows = await _client
        .from('verification_requests')
        .select(
          'id, counselor_detail_user_data_id, created_at, updated_at, '
          'verification_reviews('
          '  verification_request_id, admin_user_data_id, decision, note, reviewed_at, '
          '  admin:user_data!verification_reviews_admin_user_data_id_fkey(full_name)'
          '), '
          'verification_docs(id, verification_request_id, file_url, file_name, file_type, created_at)',
        )
        .eq('counselor_detail_user_data_id', counselorId)
        .order('created_at', ascending: false);

    return [
      for (final row in rows as List<dynamic>)
        if (row is Map<String, dynamic>) VerificationRequest.fromJson(row),
    ];
  }

  @override
  Future<List<VerificationDoc>> getCounselorVerificationDocs(
    String counselorId,
  ) async {
    final requests = await getCounselorVerificationRequests(counselorId);
    if (requests.isEmpty) return [];

    // Prioritaskan dokumen pengajuan terbaru; jika kosong, tampilkan dokumen terakhir yang tersedia
    if (requests.first.docs.isNotEmpty) {
      return requests.first.docs;
    }
    return [for (final req in requests) ...req.docs];
  }

  @override
  Future<String> getVerificationDocSignedUrl(String fileUrl) async {
    return _client.storage
        .from(_verifDocsBucket)
        .createSignedUrl(fileUrl, 60 * 15);
  }

  @override
  Future<UserProfile> reviewCounselorVerification({
    required String counselorId,
    required bool approve,
    String? note,
  }) async {
    final adminId = _client.auth.currentUser?.id ?? '';
    if (adminId.isEmpty) {
      throw Exception(AppI18n.t('profil_galat_sesi'));
    }

    final trimmedNote = note?.trim();

    // Cari apakah konselor punya verification_request pending (belum direview)
    final latestReq = await _client
        .from('verification_requests')
        .select('id, verification_reviews(verification_request_id)')
        .eq('counselor_detail_user_data_id', counselorId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    String? targetRequestId;
    if (latestReq != null) {
      final rawRev = latestReq['verification_reviews'];
      final hasReview =
          (rawRev is Map && rawRev.isNotEmpty) ||
          (rawRev is List && rawRev.isNotEmpty);
      if (!hasReview) {
        targetRequestId = latestReq['id']?.toString();
      }
    }

    // Jika Admin memverifikasi/menolak langsung tanpa request pending (mis. status unverified/ubah keputusan),
    // buat record verification_requests baru agar audit trail tetap konsisten.
    if (targetRequestId == null || targetRequestId.isEmpty) {
      final createdReq = await _client
          .from('verification_requests')
          .insert({'counselor_detail_user_data_id': counselorId})
          .select('id')
          .single();
      targetRequestId = createdReq['id'].toString();
    }

    await _client.from('verification_reviews').insert({
      'verification_request_id': targetRequestId,
      'admin_user_data_id': adminId,
      'decision': approve ? 'approved' : 'rejected',
      'note': (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
    });

    final updated = await getUserById(counselorId);
    await _logAdminAction(
      approve ? 'VERIFY_COUNSELOR' : 'REJECT_COUNSELOR',
      approve
          ? 'Menyetujui verifikasi konselor ${updated.fullName} ($targetRequestId).'
          : 'Menolak verifikasi konselor ${updated.fullName} ($targetRequestId).',
    );
    return updated;
  }

  // ===========================================================================
  // TRANSAKSI (READ-ONLY) & ACTIVITY LOGS
  // ===========================================================================

  @override
  Future<List<AdminTransaction>> getTransactions({
    String? paymentStatus,
    String? clientId,
    String? counselorId,
    String? sessionId,
    String? searchQuery,
  }) async {
    var query = _client
        .from('transactions')
        .select(_transactionSelectQuery)
        .isFilter('deleted_at', null);

    if (paymentStatus != null && paymentStatus.trim().isNotEmpty) {
      query = query.eq('payment_status', paymentStatus.trim().toLowerCase());
    }
    if (clientId != null && clientId.trim().isNotEmpty) {
      query = query.eq('user_data_id', clientId.trim());
    }

    final rows = await query.order('created_at', ascending: false);
    final q = searchQuery?.trim().toLowerCase() ?? '';

    final result = <AdminTransaction>[];
    for (final raw in (rows as List<dynamic>)) {
      if (raw is! Map<String, dynamic>) continue;

      final clientMap = raw['client'] is Map<String, dynamic>
          ? raw['client'] as Map<String, dynamic>
          : const <String, dynamic>{};

      final details = <AdminTransactionDetail>[];
      final rawDetails = raw['transaction_details'];
      if (rawDetails is List) {
        for (final item in rawDetails.whereType<Map<String, dynamic>>()) {
          final sesMap = item['counseling_sessions'] is Map<String, dynamic>
              ? item['counseling_sessions'] as Map<String, dynamic>
              : const <String, dynamic>{};
          final schMap = sesMap['counseling_schedules'] is Map<String, dynamic>
              ? sesMap['counseling_schedules'] as Map<String, dynamic>
              : const <String, dynamic>{};
          final cnsMap = sesMap['counselor'] is Map<String, dynamic>
              ? sesMap['counselor'] as Map<String, dynamic>
              : const <String, dynamic>{};

          details.add(
            AdminTransactionDetail(
              sessionId:
                  sesMap['id']?.toString() ??
                  item['counseling_session_id']?.toString() ??
                  '',
              sessionStatus: sesMap['status']?.toString() ?? '',
              subtotalPrice: (item['subtotal_price'] as num?)?.toInt() ?? 0,
              counselorId: cnsMap['id']?.toString() ?? '',
              counselorName: cnsMap['full_name']?.toString() ?? '-',
              counselorCode: cnsMap['user_code']?.toString() ?? '',
              scheduleDate: DateTime.tryParse(
                schMap['schedule_date']?.toString() ?? '',
              ),
              timeSlot: _formatTimeRange(
                schMap['start_time']?.toString(),
                schMap['end_time']?.toString(),
              ),
            ),
          );
        }
      }

      final voucherCodes = <String>[];
      final rawUsedVouchers = raw['used_vouchers'];
      if (rawUsedVouchers is List) {
        for (final uv in rawUsedVouchers.whereType<Map<String, dynamic>>()) {
          final userVoucherMap = uv['user_vouchers'];
          if (userVoucherMap is Map<String, dynamic>) {
            final vMap = userVoucherMap['vouchers'];
            if (vMap is Map<String, dynamic>) {
              final code = vMap['code']?.toString().trim() ?? '';
              if (code.isNotEmpty) voucherCodes.add(code);
            }
          }
        }
      }

      final rawMethod = raw['payment_method']?.toString() ?? '';
      final trx = AdminTransaction(
        id: raw['id']?.toString() ?? '',
        clientId:
            clientMap['id']?.toString() ??
            raw['user_data_id']?.toString() ??
            '',
        clientName: clientMap['full_name']?.toString() ?? '-',
        clientCode: clientMap['user_code']?.toString() ?? '',
        clientUsername: clientMap['username']?.toString() ?? '',
        paymentMethod: PaymentMethodType.fromDbValue(rawMethod),
        rawPaymentMethod: rawMethod,
        discountAmount: (raw['discount_amount'] as num?)?.toInt() ?? 0,
        totalPayment: (raw['total_payment'] as num?)?.toInt() ?? 0,
        paymentStatus: raw['payment_status']?.toString() ?? 'pending',
        paidAt: DateTime.tryParse(raw['paid_at']?.toString() ?? '')?.toLocal(),
        createdAt:
            DateTime.tryParse(raw['created_at']?.toString() ?? '')?.toLocal() ??
            DateTime.now(),
        details: details,
        usedVoucherCodes: voucherCodes,
      );

      if (counselorId != null &&
          counselorId.trim().isNotEmpty &&
          !trx.involvesCounselor(counselorId.trim())) {
        continue;
      }

      if (sessionId != null &&
          sessionId.trim().isNotEmpty &&
          !trx.involvesSession(sessionId.trim())) {
        continue;
      }

      if (q.isNotEmpty) {
        final haystack = [
          trx.id,
          trx.clientName,
          trx.clientUsername,
          trx.clientCode,
          ...trx.details.map(
            (d) => '${d.sessionId} ${d.counselorName} ${d.counselorCode}',
          ),
          ...trx.usedVoucherCodes,
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) continue;
      }

      result.add(trx);
    }

    return result;
  }

  @override
  Future<List<AdminActivityLog>> getUserActivityLogs(
    String userId, {
    int limit = 100,
  }) async {
    final rows = await _client
        .from('user_activity_logs')
        .select('*')
        .eq('user_data_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(AdminActivityLog.fromJson)
        .toList();
  }

  // ===========================================================================
  // MASTER DATA (DIARY ASPECTS & MOOD DIMENSIONS CRUD; VOUCHERS TOGGLE ONLY)
  // ===========================================================================

  @override
  Future<String> uploadMasterAssetImage({
    required String folder,
    required Uint8List bytes,
  }) async {
    final cleanFolder = folder.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    final path = StoragePathHelper.buildObjectPath(
      folder: cleanFolder,
      mimeType: 'image/png',
      fallbackExtension: 'png',
    );

    await _client.storage
        .from(_masterAssetsBucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/png',
            upsert: false,
          ),
        );

    return _client.storage.from(_masterAssetsBucket).getPublicUrl(path);
  }

  @override
  Future<List<AdminDiaryAspect>> getDiaryAspects() async {
    final rows = await _client
        .from('diary_aspects')
        .select('*')
        .order('id', ascending: true);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(AdminDiaryAspect.fromJson)
        .toList();
  }

  @override
  Future<AdminDiaryAspect> saveDiaryAspect({
    String? id,
    required String aspectCategory,
    required String question,
    required String description,
    required String iconName,
    required bool isActive,
  }) async {
    final payload = {
      'aspect_category': aspectCategory.trim(),
      'question': question.trim(),
      'description': description.trim(),
      'icon_name': iconName.trim().isEmpty ? 'edit_note' : iconName.trim(),
      'is_active': isActive,
    };

    final Map<String, dynamic> row;
    if (id != null && id.trim().isNotEmpty) {
      row = await _client
          .from('diary_aspects')
          .update(payload)
          .eq('id', id.trim())
          .select('*')
          .single();
      await _logAdminAction(
        'UPDATE_MASTER',
        'Memperbarui aspek diary $id (${aspectCategory.trim()}).',
      );
    } else {
      row = await _client
          .from('diary_aspects')
          .insert(payload)
          .select('*')
          .single();
      await _logAdminAction(
        'CREATE_MASTER',
        'Menambahkan aspek diary baru: ${aspectCategory.trim()}.',
      );
    }
    return AdminDiaryAspect.fromJson(row);
  }

  @override
  Future<void> toggleDiaryAspectActive(String id, bool isActive) async {
    await _client
        .from('diary_aspects')
        .update({'is_active': isActive})
        .eq('id', id);
    await _logAdminAction(
      'UPDATE_MASTER',
      'Mengubah status aspek diary $id menjadi ${isActive ? 'aktif' : 'nonaktif'}.',
    );
  }

  @override
  Future<List<AdminMoodDimension>> getMoodDimensions() async {
    final rows = await _client
        .from('mood_dimensions')
        .select('*')
        .order('id', ascending: true);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(AdminMoodDimension.fromJson)
        .toList();
  }

  @override
  Future<AdminMoodDimension> saveMoodDimension({
    String? id,
    required String dimension,
    required String question,
    required String imageUrl,
    required bool isNegative,
    required bool isActive,
  }) async {
    final trimmedImg = imageUrl.trim();
    final payload = {
      'dimension': dimension.trim(),
      'question': question.trim(),
      'image_url': trimmedImg.isEmpty ? null : trimmedImg,
      'is_negative': isNegative,
      'is_active': isActive,
    };

    final Map<String, dynamic> row;
    if (id != null && id.trim().isNotEmpty) {
      row = await _client
          .from('mood_dimensions')
          .update(payload)
          .eq('id', id.trim())
          .select('*')
          .single();
      await _logAdminAction(
        'UPDATE_MASTER',
        'Memperbarui dimensi mood $id (${dimension.trim()}).',
      );
    } else {
      row = await _client
          .from('mood_dimensions')
          .insert(payload)
          .select('*')
          .single();
      await _logAdminAction(
        'CREATE_MASTER',
        'Menambahkan dimensi mood baru: ${dimension.trim()}.',
      );
    }
    return AdminMoodDimension.fromJson(row);
  }

  @override
  Future<void> toggleMoodDimensionActive(String id, bool isActive) async {
    await _client
        .from('mood_dimensions')
        .update({'is_active': isActive})
        .eq('id', id);
    await _logAdminAction(
      'UPDATE_MASTER',
      'Mengubah status dimensi mood $id menjadi ${isActive ? 'aktif' : 'nonaktif'}.',
    );
  }

  @override
  Future<List<AdminVoucher>> getVouchers() async {
    final rows = await _client
        .from('vouchers')
        .select('*')
        .order('id', ascending: true);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(AdminVoucher.fromJson)
        .toList();
  }

  @override
  Future<void> toggleVoucherActive(String id, bool isActive) async {
    await _client.from('vouchers').update({'is_active': isActive}).eq('id', id);
    await _logAdminAction(
      'UPDATE_MASTER',
      'Mengubah status distribusi voucher $id menjadi ${isActive ? 'aktif' : 'nonaktif'}.',
    );
  }
}
