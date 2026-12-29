/// Layanan Supabase-native khusus sesi konseling (Client & Counselor) serta manajemen jadwal konselor.
library;

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/common/payment_method_type.dart';
import '../models/counseling/booking_slot_item.dart';
import '../models/counseling/counseling_booking.dart';
import '../models/counseling/counseling_schedule.dart';
import '../models/counseling/counseling_session_status.dart';
import '../models/counseling/counselor_detail.dart';
import '../models/counseling/counselor_note.dart';
import '../models/counseling/counselor_schedule_template.dart';
import '../models/counseling/verification_doc.dart';
import '../models/user/role_model.dart';
import '../models/user/user_profile.dart';
import 'payment_service.dart';

abstract class CounselingService {
  // Sesi Konseling (Client & Counselor)
  Future<List<CounselingBooking>> getUserBookings(String userId);
  Future<List<CounselingBooking>> getCounselorBookings(String counselorId);
  Future<CounselingBooking?> getBookingBySessionId(String sessionId);
  Future<CounselingBooking> cancelBooking(String sessionId);
  Future<CounselingBooking> submitSessionReview({
    required String sessionId,
    required int rating,
    required String reviewText,
  });
  Future<CounselingBooking> completeSession(String sessionId);
  Future<CounselingBooking> addCounselorNote({
    required String sessionId,
    required String content,
  });
  Future<CounselingBooking> updateMeetLink({
    required String sessionId,
    required String meetLink,
  });

  // Sistem Jadwal Preset & Slot Individual (POV Counselor)
  Future<List<CounselorScheduleTemplate>> getAllScheduleTemplates(
    String counselorId,
  );
  Future<List<CounselorScheduleTemplate>> getSavedScheduleTemplates(
    String counselorId,
  );
  Future<CounselorScheduleTemplate?> getTemplateById(String templateId);
  Future<void> removeSavedPreset(String templateId);
  Future<List<CounselingSchedule>> getCounselorSchedules(String counselorId);
  Future<List<CounselingSchedule>> createSchedulesFromTemplate({
    required CounselorScheduleTemplate template,
    List<DateTime> excludedDates = const [],
    bool overwriteConflicts = false,
  });
  Future<List<CounselingSchedule>> updateScheduleGroup({
    required CounselorScheduleTemplate template,
    List<DateTime> excludedDates = const [],
    bool overwriteConflicts = false,
  });
  Future<CounselingSchedule> updateIndividualSchedule({
    required String scheduleId,
    DateTime? startAt,
    DateTime? endAt,
    int? price,
  });
  Future<void> deleteIndividualSchedule(String scheduleId);
  Future<void> deleteScheduleTemplate(String templateId);
}

class SupabaseCounselingService implements CounselingService {
  static const String _sessionSelectQuery = '''
    id, counseling_schedule_id, client_user_data_id, counselor_user_data_id,
    client_notes, meet_link, status, user_rating, user_review, created_at,
    counseling_schedules(id, schedule_date, start_time, end_time, fee, status),
    counselor:user_data!counseling_sessions_counselor_user_data_id_fkey(
      id, user_code, username, full_name, phone, gender, avatar_asset, bio,
      counselor_details(
        profession_title, specialty, default_fee
      )
    ),
    counseling_notes(id, content, created_at),
    transaction_details(
      transaction_id, subtotal_price,
      transactions(
        id, payment_method, payment_status,
        discount_amount, total_payment, expires_at, created_at
      )
    )
  ''';

  final SupabaseClient _client;
  final PaymentService _paymentService;

  SupabaseCounselingService({
    SupabaseClient? client,
    PaymentService? paymentService,
  }) : _client = client ?? SupabaseConfig.client,
       _paymentService =
           paymentService ?? SupabasePaymentService(client: client);

  String _formatTimeRange(String startRaw, String endRaw) {
    final start = startRaw.length >= 5 ? startRaw.substring(0, 5) : startRaw;
    final end = endRaw.length >= 5 ? endRaw.substring(0, 5) : endRaw;
    return '$start - $end';
  }

  String _formatSqlTime(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  String _buildSlotId(String counselorId, DateTime date, String timeSlot) {
    final dateKey = CounselorDetail.dateKey(date);
    return '$counselorId-$dateKey-$timeSlot';
  }

  DateTime _combineDateAndSqlTime(String dateStr, String timeStr) {
    final date = DateTime.tryParse(dateStr) ?? DateTime.now();
    final parts = timeStr.split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 0) : 0;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  /// Mengambil status verifikasi & rating konselor dari `counselor_ratings_view`
  /// (aman diakses oleh Client maupun Counselor tanpa menabrak RLS `verification_requests`).
  Future<Map<String, Map<String, dynamic>>> _fetchCounselorVerificationMap(
    Iterable<String> counselorIds,
  ) async {
    final ids = counselorIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    if (ids.isEmpty) return const {};

    final rows = await _client
        .from('counselor_ratings_view')
        .select(
          'counselor_user_data_id, verification_status, verified_grace_until, '
          'is_verified, average_rating, total_reviews',
        )
        .inFilter('counselor_user_data_id', ids);

    final map = <String, Map<String, dynamic>>{};
    for (final raw in rows as List<dynamic>) {
      if (raw is! Map<String, dynamic>) continue;
      final cid = raw['counselor_user_data_id']?.toString() ?? '';
      if (cid.isNotEmpty) map[cid] = raw;
    }
    return map;
  }

  UserProfile _parseCounselorFromSessionRow(
    Map<String, dynamic> row, {
    Map<String, Map<String, dynamic>> verifByCounselorId = const {},
  }) {
    final counselorMap = row['counselor'] is Map<String, dynamic>
        ? row['counselor'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final id =
        counselorMap['id']?.toString() ??
        row['counselor_user_data_id']?.toString() ??
        '';
    final gender = UserProfile.parseGender(counselorMap['gender']?.toString());
    final rawAvatar = counselorMap['avatar_asset']?.toString().trim() ?? '';
    final bio = counselorMap['bio']?.toString().trim() ?? '';

    final rawDetail = counselorMap['counselor_details'];
    Map<String, dynamic>? detailMap;
    if (rawDetail is Map<String, dynamic>) {
      detailMap = rawDetail;
    } else if (rawDetail is List && rawDetail.isNotEmpty) {
      final first = rawDetail.first;
      if (first is Map<String, dynamic>) detailMap = first;
    }

    final verifMap = verifByCounselorId[id];
    final professionTitle =
        detailMap?['profession_title']?.toString().trim() ?? 'Counselor';
    final specialty = detailMap?['specialty']?.toString().trim() ?? '';

    return UserProfile(
      id: id,
      userCode: counselorMap['user_code']?.toString() ?? '',
      username: counselorMap['username']?.toString() ?? '',
      email: '',
      fullName: counselorMap['full_name']?.toString() ?? 'Counselor',
      phoneNumber: counselorMap['phone']?.toString() ?? '',
      gender: gender,
      avatarAsset: rawAvatar.isNotEmpty
          ? rawAvatar
          : UserProfile.defaultAvatarForGender(gender),
      bio: bio,
      role: RoleModel.counselor,
      counselorDetail: CounselorDetail(
        userId: id,
        professionTitle: professionTitle,
        specialty: specialty,
        bio: bio,
        feePerSession: (detailMap?['default_fee'] as num?)?.toInt() ?? 0,
        verificationStatus: CounselorVerificationStatus.fromDbValue(
          verifMap?['verification_status']?.toString(),
        ),
        verifiedGraceUntil: DateTime.tryParse(
          verifMap?['verified_grace_until']?.toString() ?? '',
        )?.toLocal(),
        rating: (verifMap?['average_rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: (verifMap?['total_reviews'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  ({CounselingBooking booking, String? transactionId}) _parseSessionRow(
    Map<String, dynamic> row, {
    Map<String, Map<String, dynamic>> verifByCounselorId = const {},
  }) {
    final sessionId = row['id']?.toString() ?? '';
    final clientId = row['client_user_data_id']?.toString() ?? '';
    final counselor = _parseCounselorFromSessionRow(
      row,
      verifByCounselorId: verifByCounselorId,
    );

    final scheduleMap = row['counseling_schedules'] is Map<String, dynamic>
        ? row['counseling_schedules'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final dateRaw = scheduleMap['schedule_date']?.toString() ?? '';
    final date = DateTime.tryParse(dateRaw) ?? DateTime.now();
    final timeSlot = _formatTimeRange(
      scheduleMap['start_time']?.toString() ?? '09:00',
      scheduleMap['end_time']?.toString() ?? '10:00',
    );
    final scheduleFee = (scheduleMap['fee'] as num?)?.toInt();

    final slotItem = BookingSlotItem(
      id: _buildSlotId(counselor.id, date, timeSlot),
      counselor: counselor,
      date: DateTime(date.year, date.month, date.day),
      timeSlot: timeSlot,
      customFee: scheduleFee,
    );

    final rawNotes = row['counseling_notes'] is List
        ? row['counseling_notes'] as List<dynamic>
        : const <dynamic>[];
    final notes =
        rawNotes
            .whereType<Map<String, dynamic>>()
            .map(
              (n) => CounselorNote(
                id: n['id']?.toString() ?? '',
                date:
                    DateTime.tryParse(n['created_at']?.toString() ?? '')
                        ?.toLocal() ??
                    DateTime.now(),
                content: n['content']?.toString() ?? '',
              ),
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    String? trxId;
    var paymentMethod = PaymentMethodType.bcaVirtualAccount;
    int discountAmount = 0;
    int? totalPayment;
    DateTime? paymentExpiresAt;

    final rawTrxDetails = row['transaction_details'];
    if (rawTrxDetails is List && rawTrxDetails.isNotEmpty) {
      final firstDetail = rawTrxDetails.first;
      if (firstDetail is Map<String, dynamic>) {
        trxId = firstDetail['transaction_id']?.toString();
        final trxMap = firstDetail['transactions'] is Map<String, dynamic>
            ? firstDetail['transactions'] as Map<String, dynamic>
            : null;
        if (trxMap != null) {
          paymentMethod = PaymentMethodType.fromDbValue(
            trxMap['payment_method']?.toString(),
          );
          discountAmount = (trxMap['discount_amount'] as num?)?.toInt() ?? 0;
          totalPayment = (trxMap['total_payment'] as num?)?.toInt();
          final trxCreated = DateTime.tryParse(
            trxMap['created_at']?.toString() ?? '',
          )?.toLocal();
          paymentExpiresAt =
              DateTime.tryParse(trxMap['expires_at']?.toString() ?? '')
                  ?.toLocal() ??
              trxCreated?.add(const Duration(minutes: 15));
        }
      }
    }

    final clientNote = row['client_notes']?.toString().trim() ?? '';
    final status = CounselingSessionStatus.fromDbValue(
      row['status']?.toString(),
    );

    final booking = CounselingBooking(
      sessionId: sessionId,
      userId: clientId,
      items: [slotItem],
      counselorMessages: clientNote.isNotEmpty
          ? {counselor.id: clientNote}
          : const {},
      paymentMethod: paymentMethod,
      status: status,
      meetLink: row['meet_link']?.toString().trim() ?? '',
      notes: notes,
      userRating: (row['user_rating'] as num?)?.toInt(),
      userReview: row['user_review']?.toString(),
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      transactionId: trxId,
      discountAmount: discountAmount,
      totalPayment: totalPayment,
      paymentExpiresAt: paymentExpiresAt,
    );

    return (booking: booking, transactionId: trxId);
  }

  // ===========================================================================
  // SESI KONSELING (CLIENT & COUNSELOR)
  // ===========================================================================

  @override
  Future<List<CounselingBooking>> getUserBookings(String userId) async {
    final targetUserId = userId.trim().isNotEmpty
        ? userId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetUserId.isEmpty) return [];

    // Batalkan otomatis sesi pending yang melewati batas waktu 15 menit
    await _paymentService.expireOverduePendingTransactions();

    final rows = await _client
        .from('counseling_sessions')
        .select(_sessionSelectQuery)
        .eq('client_user_data_id', targetUserId)
        .order('created_at', ascending: false);

    final rawList = (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();
    final verifMap = await _fetchCounselorVerificationMap(
      rawList.map((r) => r['counselor_user_data_id']?.toString() ?? ''),
    );

    final result = <CounselingBooking>[];
    final pendingByTrx = <String, List<CounselingBooking>>{};

    for (final raw in rawList) {
      final parsed = _parseSessionRow(raw, verifByCounselorId: verifMap);
      final b = parsed.booking;
      final trxId = parsed.transactionId;

      if (b.status == CounselingSessionStatus.pendingPayment &&
          trxId != null &&
          trxId.isNotEmpty) {
        pendingByTrx.putIfAbsent(trxId, () => []).add(b);
      } else {
        result.add(b);
      }
    }

    // Gabungkan sesi pending_payment yang berasal dari 1 transaksi yang sama
    for (final group in pendingByTrx.values) {
      if (group.length == 1) {
        result.add(group.first);
      } else {
        final first = group.first;
        final mergedItems = group.expand((b) => b.items).toList()
          ..sort((a, b) => a.startAt.compareTo(b.startAt));
        final mergedMessages = <String, String>{};
        for (final b in group) {
          mergedMessages.addAll(b.counselorMessages);
        }
        result.add(
          first.copyWith(items: mergedItems, counselorMessages: mergedMessages),
        );
      }
    }

    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  @override
  Future<CounselingBooking?> getBookingBySessionId(String sessionId) async {
    if (sessionId.trim().isEmpty) return null;

    await _paymentService.expireOverduePendingTransactions();

    final row = await _client
        .from('counseling_sessions')
        .select(_sessionSelectQuery)
        .eq('id', sessionId)
        .maybeSingle();

    if (row == null) return null;

    final verifMap = await _fetchCounselorVerificationMap([
      row['counselor_user_data_id']?.toString() ?? '',
    ]);
    final parsed = _parseSessionRow(row, verifByCounselorId: verifMap);
    final booking = parsed.booking;
    final trxId = parsed.transactionId;

    // Jika pending_payment multi-sesi, muat semua sesi saudara dalam transaksi yang sama
    if (booking.status == CounselingSessionStatus.pendingPayment &&
        trxId != null &&
        trxId.isNotEmpty) {
      final detailRows = await _client
          .from('transaction_details')
          .select('counseling_session_id')
          .eq('transaction_id', trxId);

      final siblingIds = (detailRows as List<dynamic>)
          .map((d) => d['counseling_session_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();

      if (siblingIds.length > 1) {
        final siblingRows = await _client
            .from('counseling_sessions')
            .select(_sessionSelectQuery)
            .inFilter('id', siblingIds);

        final siblingRawList = (siblingRows as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .toList();
        final siblingVerifMap = await _fetchCounselorVerificationMap(
          siblingRawList.map(
            (r) => r['counselor_user_data_id']?.toString() ?? '',
          ),
        );

        final siblings = siblingRawList
            .map(
              (r) => _parseSessionRow(
                r,
                verifByCounselorId: siblingVerifMap,
              ).booking,
            )
            .toList();

        if (siblings.isNotEmpty) {
          final mergedItems = siblings.expand((b) => b.items).toList()
            ..sort((a, b) => a.startAt.compareTo(b.startAt));
          final mergedMessages = <String, String>{};
          for (final b in siblings) {
            mergedMessages.addAll(b.counselorMessages);
          }
          return booking.copyWith(
            items: mergedItems,
            counselorMessages: mergedMessages,
          );
        }
      }
    }

    return booking;
  }

  @override
  Future<CounselingBooking> cancelBooking(String sessionId) async {
    final currentRow = await _client
        .from('counseling_sessions')
        .select('id, status, counseling_schedule_id')
        .eq('id', sessionId)
        .single();

    final currentStatus = currentRow['status']?.toString().toLowerCase() ?? '';

    // Jika masih pending_payment, batalkan lewat PaymentService (Midtrans /cancel + DB + voucher)
    if (currentStatus == 'pending_payment') {
      final detailRow = await _client
          .from('transaction_details')
          .select('transaction_id')
          .eq('counseling_session_id', sessionId)
          .maybeSingle();

      final trxId = detailRow?['transaction_id']?.toString().trim() ?? '';
      if (trxId.isNotEmpty) {
        await _paymentService.cancelPendingTransaction(trxId);
        final refreshed = await getBookingBySessionId(sessionId);
        if (refreshed != null) return refreshed;
      }
    }

    // Pembatalan sesi terjadwal (atau fallback bila tanpa transaksi)
    final updated = await _client
        .from('counseling_sessions')
        .update({'status': 'cancelled'})
        .eq('id', sessionId)
        .select('counseling_schedule_id')
        .maybeSingle();

    final scheduleId = updated?['counseling_schedule_id']?.toString();
    if (scheduleId != null && scheduleId.isNotEmpty) {
      await _client
          .from('counseling_schedules')
          .update({'status': 'available'})
          .eq('id', scheduleId);
    }

    final refreshed = await getBookingBySessionId(sessionId);
    if (refreshed != null) return refreshed;

    throw Exception('Gagal memperbarui status sesi.');
  }

  @override
  Future<CounselingBooking> submitSessionReview({
    required String sessionId,
    required int rating,
    required String reviewText,
  }) async {
    await _client
        .from('counseling_sessions')
        .update({'user_rating': rating, 'user_review': reviewText.trim()})
        .eq('id', sessionId);

    final refreshed = await getBookingBySessionId(sessionId);
    if (refreshed != null) return refreshed;

    throw Exception('Gagal memuat ulang detail ulasan.');
  }

  @override
  Future<List<CounselingBooking>> getCounselorBookings(
    String counselorId,
  ) async {
    final targetId = counselorId.trim().isNotEmpty
        ? counselorId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) return [];

    await _paymentService.expireOverduePendingTransactions();

    final rows = await _client
        .from('counseling_sessions')
        .select(_sessionSelectQuery)
        .eq('counselor_user_data_id', targetId)
        .order('created_at', ascending: false);

    final rawList = (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .toList();
    final verifMap = await _fetchCounselorVerificationMap([targetId]);

    final bookings = rawList
        .map(
          (row) => _parseSessionRow(row, verifByCounselorId: verifMap).booking,
        )
        .toList();

    bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return bookings;
  }

  @override
  Future<CounselingBooking> completeSession(String sessionId) async {
    await _client
        .from('counseling_sessions')
        .update({'status': 'completed'})
        .eq('id', sessionId);

    final refreshed = await getBookingBySessionId(sessionId);
    if (refreshed != null) return refreshed;

    throw Exception('Gagal memuat ulang status sesi.');
  }

  @override
  Future<CounselingBooking> addCounselorNote({
    required String sessionId,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Catatan tidak boleh kosong.');
    }

    await _client.from('counseling_notes').insert({
      'counseling_session_id': sessionId,
      'content': trimmed,
    });

    final refreshed = await getBookingBySessionId(sessionId);
    if (refreshed != null) return refreshed;

    throw Exception('Gagal memuat ulang catatan konselor.');
  }

  @override
  Future<CounselingBooking> updateMeetLink({
    required String sessionId,
    required String meetLink,
  }) async {
    final trimmed = meetLink.trim();
    await _client
        .from('counseling_sessions')
        .update({'meet_link': trimmed.isEmpty ? null : trimmed})
        .eq('id', sessionId);

    final refreshed = await getBookingBySessionId(sessionId);
    if (refreshed != null) return refreshed;

    throw Exception('Gagal memperbarui tautan meeting.');
  }

  // ===========================================================================
  // POV COUNSELOR: GRUP JADWAL, PRESET TERSIMPAN & SLOT INDIVIDUAL
  // ===========================================================================

  Future<void> _unsetDuplicateSavedPresets({
    required String counselorId,
    required String title,
    required String excludeTemplateId,
  }) async {
    final normalized = title.trim().toLowerCase();
    if (normalized.isEmpty) return;

    final savedPresets = await getSavedScheduleTemplates(counselorId);
    for (final existing in savedPresets) {
      if (existing.id == excludeTemplateId) continue;
      if (existing.title.trim().toLowerCase() == normalized) {
        final updatedJson = existing.copyWith(isSaved: false).toSlotsJson();
        await _client
            .from('schedule_templates')
            .update({'slots_json': updatedJson})
            .eq('id', existing.id);
      }
    }
  }

  @override
  Future<void> removeSavedPreset(String templateId) async {
    final existing = await getTemplateById(templateId);
    if (existing == null) return;

    final updatedJson = existing.copyWith(isSaved: false).toSlotsJson();
    await _client
        .from('schedule_templates')
        .update({'slots_json': updatedJson})
        .eq('id', existing.id);
  }

  CounselingSchedule _mapScheduleRow(
    Map<String, dynamic> row, {
    Map<String, ({String sessionId, String status})>? sessionByScheduleId,
  }) {
    final id = row['id']?.toString() ?? '';
    final dateStr = row['schedule_date']?.toString() ?? '';
    final startAt = _combineDateAndSqlTime(
      dateStr,
      row['start_time']?.toString() ?? '09:00:00',
    );
    final endAt = _combineDateAndSqlTime(
      dateStr,
      row['end_time']?.toString() ?? '10:00:00',
    );
    final rawStatus = row['status']?.toString().toLowerCase() ?? 'available';
    final linkedSession = sessionByScheduleId?[id];

    final CounselingScheduleStatus status;
    if (linkedSession?.status == 'completed' || DateTime.now().isAfter(endAt)) {
      status = CounselingScheduleStatus.completed;
    } else if (rawStatus == 'booked' || rawStatus == 'reserved') {
      status = CounselingScheduleStatus.booked;
    } else {
      status = CounselingScheduleStatus.available;
    }

    return CounselingSchedule(
      id: id,
      templateId: row['schedule_template_id']?.toString() ?? '',
      startAt: startAt,
      endAt: endAt,
      price: (row['fee'] as num?)?.toInt() ?? 0,
      status: status,
      bookingSessionId: linkedSession?.sessionId,
    );
  }

  List<({DateTime startAt, DateTime endAt, int price})>
  _buildCandidateSlotsFromTemplate({
    required CounselorScheduleTemplate template,
    required List<DateTime> excludedDates,
  }) {
    final now = DateTime.now();
    final startDay = DateTime(
      template.startDate.year,
      template.startDate.month,
      template.startDate.day,
    );

    final DateTime endDay;
    switch (template.repeatType) {
      case ScheduleRepeatType.none:
        endDay = startDay.add(const Duration(days: 6));
      case ScheduleRepeatType.untilDate:
        final rawEnd = template.endDate ?? startDay;
        endDay = DateTime(rawEnd.year, rawEnd.month, rawEnd.day);
      case ScheduleRepeatType.weeklyForever:
        endDay = startDay.add(
          const Duration(
            days: CounselorScheduleTemplate.rollingForeverWeeks * 7 - 1,
          ),
        );
    }

    final excludedKeys = excludedDates.map(CounselorDetail.dateKey).toSet();
    final candidates = <({DateTime startAt, DateTime endAt, int price})>[];

    for (
      DateTime d = startDay;
      !d.isAfter(endDay);
      d = d.add(const Duration(days: 1))
    ) {
      if (excludedKeys.contains(CounselorDetail.dateKey(d))) continue;

      final windows = template.weeklyRules[d.weekday] ?? const [];
      for (final window in windows) {
        if (!window.isValid) continue;
        int cursor = window.startMinutes;
        while (cursor + template.durationMinutes <= window.endMinutes) {
          final slotStart = DateTime(
            d.year,
            d.month,
            d.day,
            cursor ~/ 60,
            cursor % 60,
          );
          final slotEnd = slotStart.add(
            Duration(minutes: template.durationMinutes),
          );
          if (slotStart.isAfter(now)) {
            candidates.add((
              startAt: slotStart,
              endAt: slotEnd,
              price: template.defaultPrice,
            ));
          }
          cursor += template.durationMinutes;
        }
      }
    }
    return candidates;
  }

  Future<List<CounselingSchedule>> _insertSchedulesBatch({
    required String templateId,
    required String counselorId,
    required List<({DateTime startAt, DateTime endAt, int price})> slots,
  }) async {
    if (slots.isEmpty) return [];

    final payload = [
      for (final slot in slots)
        {
          'schedule_template_id': templateId,
          'user_data_id': counselorId,
          'schedule_date': CounselorDetail.dateKey(slot.startAt),
          'start_time': _formatSqlTime(slot.startAt),
          'end_time': _formatSqlTime(slot.endAt),
          'fee': slot.price,
          'status': 'available',
        },
    ];

    final inserted = await _client.rpc(
      'insert_counseling_schedules_batch',
      params: {'p_rows': payload},
    );

    return (inserted as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map((row) => _mapScheduleRow(row))
        .toList();
  }

  Future<String> _ensureTemplateRecord(
    CounselorScheduleTemplate template,
    String counselorId,
  ) async {
    String resolvedId;
    final existingId = template.id.trim();

    if (existingId.isNotEmpty && !existingId.startsWith('tpl-')) {
      final found = await _client
          .from('schedule_templates')
          .select('id')
          .eq('id', existingId)
          .maybeSingle();
      if (found != null) {
        await _client
            .from('schedule_templates')
            .update({
              'name': template.title.trim(),
              'slots_json': template.toSlotsJson(),
            })
            .eq('id', existingId);
        resolvedId = existingId;
      } else {
        final created = await _client
            .from('schedule_templates')
            .insert({
              'user_data_id': counselorId,
              'name': template.title.trim(),
              'slots_json': template.toSlotsJson(),
            })
            .select('id')
            .single();
        resolvedId = created['id'].toString();
      }
    } else {
      final created = await _client
          .from('schedule_templates')
          .insert({
            'user_data_id': counselorId,
            'name': template.title.trim(),
            'slots_json': template.toSlotsJson(),
          })
          .select('id')
          .single();
      resolvedId = created['id'].toString();
    }

    if (template.isSaved) {
      await _unsetDuplicateSavedPresets(
        counselorId: counselorId,
        title: template.title,
        excludeTemplateId: resolvedId,
      );
    }

    return resolvedId;
  }

  @override
  Future<List<CounselorScheduleTemplate>> getAllScheduleTemplates(
    String counselorId,
  ) async {
    final targetId = counselorId.trim().isNotEmpty
        ? counselorId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) return [];

    final rows = await _client
        .from('schedule_templates')
        .select('*')
        .eq('user_data_id', targetId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(CounselorScheduleTemplate.fromDbRow)
        .toList();
  }

  @override
  Future<List<CounselorScheduleTemplate>> getSavedScheduleTemplates(
    String counselorId,
  ) async {
    final all = await getAllScheduleTemplates(counselorId);
    return all.where((t) => t.isSaved).toList();
  }

  @override
  Future<CounselorScheduleTemplate?> getTemplateById(String templateId) async {
    if (templateId.trim().isEmpty) return null;

    final row = await _client
        .from('schedule_templates')
        .select('*')
        .eq('id', templateId.trim())
        .maybeSingle();

    if (row == null) return null;
    return CounselorScheduleTemplate.fromDbRow(row);
  }

  @override
  Future<List<CounselingSchedule>> getCounselorSchedules(
    String counselorId,
  ) async {
    final targetId = counselorId.trim().isNotEmpty
        ? counselorId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetId.isEmpty) return [];

    await _paymentService.expireOverduePendingTransactions();

    final (scheduleRows, sessionRows) = await (
      _client
          .from('counseling_schedules')
          .select(
            'id, schedule_template_id, user_data_id, schedule_date, start_time, end_time, fee, status',
          )
          .eq('user_data_id', targetId)
          .inFilter('status', const ['available', 'reserved', 'booked'])
          .isFilter('deleted_at', null)
          .order('schedule_date', ascending: true)
          .order('start_time', ascending: true),
      _client
          .from('counseling_sessions')
          .select('id, counseling_schedule_id, status')
          .eq('counselor_user_data_id', targetId)
          .neq('status', 'cancelled'),
    ).wait;

    final sessionByScheduleId = <String, ({String sessionId, String status})>{};
    for (final raw in (sessionRows as List<dynamic>)) {
      if (raw is! Map<String, dynamic>) continue;
      final sid = raw['counseling_schedule_id']?.toString() ?? '';
      if (sid.isNotEmpty) {
        sessionByScheduleId[sid] = (
          sessionId: raw['id']?.toString() ?? '',
          status: raw['status']?.toString().toLowerCase() ?? '',
        );
      }
    }

    return (scheduleRows as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(
          (row) =>
              _mapScheduleRow(row, sessionByScheduleId: sessionByScheduleId),
        )
        .toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  }

  @override
  Future<List<CounselingSchedule>> createSchedulesFromTemplate({
    required CounselorScheduleTemplate template,
    List<DateTime> excludedDates = const [],
    bool overwriteConflicts = false,
  }) async {
    final counselorId = template.counselorId.trim().isNotEmpty
        ? template.counselorId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (counselorId.isEmpty) {
      throw StateError('Akun konselor tidak valid.');
    }

    final candidates = _buildCandidateSlotsFromTemplate(
      template: template,
      excludedDates: excludedDates,
    );
    if (candidates.isEmpty) {
      throw StateError(
        'Tidak ada slot yang terbentuk. Periksa rentang jam, durasi sesi, dan tanggal libur.',
      );
    }

    final existingAll = await getCounselorSchedules(counselorId);
    final existingActive = existingAll
        .where((s) => s.status != CounselingScheduleStatus.completed)
        .toList();

    final conflictingExisting = <CounselingSchedule>[];
    final nonConflictingCandidates =
        <({DateTime startAt, DateTime endAt, int price})>[];

    for (final cand in candidates) {
      final hits = existingActive
          .where((e) => e.overlapsWith(cand.startAt, cand.endAt))
          .toList();
      if (hits.isEmpty) {
        nonConflictingCandidates.add(cand);
      } else {
        for (final h in hits) {
          if (!conflictingExisting.any((c) => c.id == h.id)) {
            conflictingExisting.add(h);
          }
        }
      }
    }

    if (conflictingExisting.isNotEmpty && !overwriteConflicts) {
      String? resolvedTemplateId;
      int savedCount = 0;
      if (nonConflictingCandidates.isNotEmpty) {
        resolvedTemplateId = await _ensureTemplateRecord(template, counselorId);
        final saved = await _insertSchedulesBatch(
          templateId: resolvedTemplateId,
          counselorId: counselorId,
          slots: nonConflictingCandidates,
        );
        savedCount = saved.length;
      }
      conflictingExisting.sort((a, b) => a.startAt.compareTo(b.startAt));
      throw ScheduleOverlapException(
        conflictingExisting,
        templateId: resolvedTemplateId,
        savedCount: savedCount,
      );
    }

    final resolvedTemplateId = await _ensureTemplateRecord(
      template,
      counselorId,
    );

    if (overwriteConflicts && conflictingExisting.isNotEmpty) {
      final removableIds = conflictingExisting
          .where((s) => s.status == CounselingScheduleStatus.available)
          .map((s) => s.id)
          .toList();
      if (removableIds.isNotEmpty) {
        await _client
            .from('counseling_schedules')
            .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
            .inFilter('id', removableIds)
            .eq('status', 'available');
      }
    }

    final bookedExisting = existingActive
        .where((e) => e.status == CounselingScheduleStatus.booked)
        .toList();
    final sameTemplateExisting = overwriteConflicts
        ? existingActive
              .where(
                (e) =>
                    e.templateId == resolvedTemplateId &&
                    e.status == CounselingScheduleStatus.available &&
                    !conflictingExisting.any((c) => c.id == e.id),
              )
              .toList()
        : const <CounselingSchedule>[];

    final finalToInsert = candidates.where((cand) {
      final hitsBooked = bookedExisting.any(
        (b) => b.overlapsWith(cand.startAt, cand.endAt),
      );
      final alreadySavedSameTpl = sameTemplateExisting.any(
        (s) => s.overlapsWith(cand.startAt, cand.endAt),
      );
      return !hitsBooked && !alreadySavedSameTpl;
    }).toList();

    return _insertSchedulesBatch(
      templateId: resolvedTemplateId,
      counselorId: counselorId,
      slots: finalToInsert,
    );
  }

  @override
  Future<List<CounselingSchedule>> updateScheduleGroup({
    required CounselorScheduleTemplate template,
    List<DateTime> excludedDates = const [],
    bool overwriteConflicts = false,
  }) async {
    final counselorId = template.counselorId.trim().isNotEmpty
        ? template.counselorId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (counselorId.isEmpty || template.id.trim().isEmpty) {
      throw StateError('Grup jadwal tidak valid.');
    }

    await _client
        .from('schedule_templates')
        .update({
          'name': template.title.trim(),
          'slots_json': template.toSlotsJson(),
        })
        .eq('id', template.id);

    final todayStr = CounselorDetail.dateKey(DateTime.now());
    await _client
        .from('counseling_schedules')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('schedule_template_id', template.id)
        .eq('status', 'available')
        .gte('schedule_date', todayStr)
        .isFilter('deleted_at', null);

    return createSchedulesFromTemplate(
      template: template,
      excludedDates: excludedDates,
      overwriteConflicts: overwriteConflicts,
    );
  }

  @override
  Future<CounselingSchedule> updateIndividualSchedule({
    required String scheduleId,
    DateTime? startAt,
    DateTime? endAt,
    int? price,
  }) async {
    final currentRow = await _client
        .from('counseling_schedules')
        .select('*')
        .eq('id', scheduleId)
        .isFilter('deleted_at', null)
        .maybeSingle();

    if (currentRow == null) {
      throw StateError('Jadwal tidak ditemukan.');
    }

    final current = _mapScheduleRow(currentRow);
    final rawStatus = currentRow['status']?.toString().toLowerCase() ?? '';
    if (rawStatus != 'available') {
      throw StateError(
        'Jadwal yang sudah dipesan atau selesai tidak dapat diubah.',
      );
    }

    final nextStart = startAt ?? current.startAt;
    final nextEnd = endAt ?? current.endAt;
    final counselorId = currentRow['user_data_id']?.toString() ?? '';

    if (counselorId.isNotEmpty) {
      final sameDayRows = await _client
          .from('counseling_schedules')
          .select('*')
          .eq('user_data_id', counselorId)
          .eq('schedule_date', CounselorDetail.dateKey(nextStart))
          .inFilter('status', const ['available', 'reserved', 'booked'])
          .isFilter('deleted_at', null)
          .neq('id', scheduleId);

      final conflicts = (sameDayRows as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map((r) => _mapScheduleRow(r))
          .where((s) => s.overlapsWith(nextStart, nextEnd))
          .toList();

      if (conflicts.isNotEmpty) {
        throw ScheduleOverlapException(conflicts);
      }
    }

    final updatedRow = await _client
        .from('counseling_schedules')
        .update({
          'schedule_date': CounselorDetail.dateKey(nextStart),
          'start_time': _formatSqlTime(nextStart),
          'end_time': _formatSqlTime(nextEnd),
          'fee': price ?? current.price,
        })
        .eq('id', scheduleId)
        .select('*')
        .single();

    return _mapScheduleRow(updatedRow);
  }

  @override
  Future<void> deleteIndividualSchedule(String scheduleId) async {
    final row = await _client
        .from('counseling_schedules')
        .select('status')
        .eq('id', scheduleId)
        .maybeSingle();
    if (row == null) return;

    final status = row['status']?.toString().toLowerCase() ?? '';
    if (status != 'available') {
      throw StateError('Sesi yang sudah dipesan klien tidak dapat dihapus.');
    }

    await _client
        .from('counseling_schedules')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', scheduleId)
        .eq('status', 'available');
  }

  @override
  Future<void> deleteScheduleTemplate(String templateId) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    await _client
        .from('counseling_schedules')
        .update({'deleted_at': nowIso})
        .eq('schedule_template_id', templateId)
        .eq('status', 'available')
        .isFilter('deleted_at', null);

    await _client
        .from('schedule_templates')
        .update({'deleted_at': nowIso})
        .eq('id', templateId);
  }
}
