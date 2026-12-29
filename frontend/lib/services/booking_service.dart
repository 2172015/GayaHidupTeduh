/// Layanan Supabase-native khusus pencarian konselor, keranjang slot, dan pembuatan booking awal.
library;

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/common/payment_method_type.dart';
import '../models/counseling/booking_slot_item.dart';
import '../models/counseling/counseling_booking.dart';
import '../models/counseling/counseling_session_status.dart';
import '../models/counseling/counselor_detail.dart';
import '../models/counseling/counselor_review.dart';
import '../models/counseling/verification_doc.dart';
import '../models/user/role_model.dart';
import '../models/user/user_profile.dart';

abstract class BookingService {
  Future<List<UserProfile>> fetchCounselors();
  List<UserProfile> getCounselors();
  List<BookingSlotItem> getCartItems();

  /// Konselor aktif yang terkunci di keranjang saat ini (1 konselor per checkout).
  UserProfile? get activeCartCounselor;

  void toggleCartSlot({
    required UserProfile counselor,
    required DateTime date,
    required String timeSlot,
  });
  void removeCartSlot(String slotItemId);
  void clearCart();

  Future<CounselingBooking> createPendingBooking({
    required String userId,
    required List<BookingSlotItem> items,
    required Map<String, String> messages,
    required PaymentMethodType paymentMethod,
    int discountAmount = 0,
    String? appliedUserVoucherId,
  });
}

class SupabaseBookingService implements BookingService {
  static final List<BookingSlotItem> _cart = [];
  static List<UserProfile> _cachedCounselors = [];

  final SupabaseClient _client;

  SupabaseBookingService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  String _formatTimeRange(String startRaw, String endRaw) {
    final start = startRaw.length >= 5 ? startRaw.substring(0, 5) : startRaw;
    final end = endRaw.length >= 5 ? endRaw.substring(0, 5) : endRaw;
    return '$start -$end';
  }

  String _buildSlotId(String counselorId, DateTime date, String timeSlot) {
    final dateKey = CounselorDetail.dateKey(date);
    return '$counselorId-$dateKey-$timeSlot';
  }

  Future<void> _expireOverdueSafely() async {
    try {
      await _client.rpc('expire_overdue_pending_transactions');
    } catch (e) {
      debugPrint('SupabaseBookingService expireOverdue warning: $e');
    }
  }

  @override
  List<UserProfile> getCounselors() => List.unmodifiable(_cachedCounselors);

  @override
  Future<List<UserProfile>> fetchCounselors() async {
    // Lepaskan terlebih dahulu slot reserved yang melewati batas 15 menit
    await _expireOverdueSafely();

    final today = DateTime.now();
    final todayStr = CounselorDetail.dateKey(today);

    final (ratingsRows, profileRows, scheduleRows, reviewRows) = await (
      _client
          .from('counselor_ratings_view')
          .select('*')
          .order('is_verified', ascending: false)
          .order('average_rating', ascending: false),
      _client
          .from('user_data')
          .select(
            'id, user_code, username, full_name, phone, gender, avatar_asset, bio',
          )
          .eq('user_role_id', 'ROL002')
          .isFilter('deleted_at', null),
      _client
          .from('counseling_schedules')
          .select(
            'id, user_data_id, schedule_date, start_time, end_time, fee, status',
          )
          .gte('schedule_date', todayStr)
          .isFilter('deleted_at', null)
          .order('schedule_date', ascending: true)
          .order('start_time', ascending: true),
      _client
          .from('counseling_sessions')
          .select(
            'id, counselor_user_data_id, user_rating, user_review, updated_at, '
            'client:user_data!counseling_sessions_client_user_data_id_fkey(full_name)',
          )
          .eq('status', 'completed')
          .not('user_rating', 'is', null)
          .order('updated_at', ascending: false),
    ).wait;

    final profileById = <String, Map<String, dynamic>>{
      for (final row in (profileRows as List<dynamic>))
        row['id'].toString(): row as Map<String, dynamic>,
    };

    final scheduleMapByCounselor = <String, Map<String, List<String>>>{};

    for (final raw in (scheduleRows as List<dynamic>)) {
      final row = raw as Map<String, dynamic>;
      final cid = row['user_data_id']?.toString() ?? '';
      final dateStr = row['schedule_date']?.toString() ?? '';
      final status = row['status']?.toString().toLowerCase() ?? '';
      if (cid.isEmpty || dateStr.isEmpty || status != 'available') continue;

      final slotLabel = _formatTimeRange(
        row['start_time']?.toString() ?? '09:00',
        row['end_time']?.toString() ?? '10:00',
      );

      final byDate = scheduleMapByCounselor.putIfAbsent(cid, () => {});
      final list = byDate.putIfAbsent(dateStr, () => []);
      if (!list.contains(slotLabel)) {
        list.add(slotLabel);
      }
    }

    final reviewsByCounselor = <String, List<CounselorReview>>{};
    for (final raw in (reviewRows as List<dynamic>)) {
      final row = raw as Map<String, dynamic>;
      final cid = row['counselor_user_data_id']?.toString() ?? '';
      if (cid.isEmpty) continue;
      final clientMap = row['client'] is Map<String, dynamic>
          ? row['client'] as Map<String, dynamic>
          : null;
      final reviewerName = clientMap?['full_name']?.toString() ?? 'Client';
      final comment = row['user_review']?.toString().trim() ?? '';
      if (comment.isEmpty) continue;

      reviewsByCounselor
          .putIfAbsent(cid, () => [])
          .add(
            CounselorReview(
              id: row['id']?.toString() ?? '',
              reviewerName: reviewerName,
              rating: (row['user_rating'] as num?)?.toInt() ?? 5,
              comment: comment,
              createdAt:
                  DateTime.tryParse(row['updated_at']?.toString() ?? '')
                      ?.toLocal() ??
                  DateTime.now(),
            ),
          );
    }

    final counselors = <UserProfile>[];
    for (final raw in (ratingsRows as List<dynamic>)) {
      final row = raw as Map<String, dynamic>;
      final cid = row['counselor_user_data_id']?.toString() ?? '';
      if (cid.isEmpty) continue;

      final prof = profileById[cid];
      final gender = UserProfile.parseGender(prof?['gender']?.toString());
      final rawAvatar =
          row['avatar_asset']?.toString().trim() ??
          prof?['avatar_asset']?.toString().trim() ??
          '';
      final professionTitle =
          row['profession_title']?.toString().trim() ?? 'Counselor';
      final specialty = row['specialty']?.toString().trim() ?? '';
      final bio = prof?['bio']?.toString().trim() ?? '';
      final reviews = reviewsByCounselor[cid] ?? const <CounselorReview>[];

      counselors.add(
        UserProfile(
          id: cid,
          userCode:
              row['user_code']?.toString() ??
              prof?['user_code']?.toString() ??
              '',
          username: prof?['username']?.toString() ?? '',
          email: '',
          fullName:
              row['full_name']?.toString() ??
              prof?['full_name']?.toString() ??
              '',
          phoneNumber: prof?['phone']?.toString() ?? '',
          gender: gender,
          avatarAsset: rawAvatar.isNotEmpty
              ? rawAvatar
              : UserProfile.defaultAvatarForGender(gender),
          bio: bio,
          role: RoleModel.counselor,
          counselorDetail: CounselorDetail(
            userId: cid,
            professionTitle: professionTitle,
            specialty: specialty,
            bio: bio,
            feePerSession: (row['default_fee'] as num?)?.toInt() ?? 0,
            verificationStatus: CounselorVerificationStatus.fromDbValue(
              row['verification_status']?.toString(),
            ),
            verifiedGraceUntil: DateTime.tryParse(
              row['verified_grace_until']?.toString() ?? '',
            )?.toLocal(),
            rating: (row['average_rating'] as num?)?.toDouble() ?? 0.0,
            reviewCount:
                (row['total_reviews'] as num?)?.toInt() ?? reviews.length,
            reviews: reviews,
            dailyTimeSlots: const [],
            scheduleByDate: scheduleMapByCounselor[cid] ?? const {},
            bookedSlots: const [],
          ),
        ),
      );
    }

    _cachedCounselors = counselors;
    return counselors;
  }

  @override
  List<BookingSlotItem> getCartItems() => List.unmodifiable(_cart);

  @override
  UserProfile? get activeCartCounselor =>
      _cart.isEmpty ? null : _cart.first.counselor;

  @override
  void toggleCartSlot({
    required UserProfile counselor,
    required DateTime date,
    required String timeSlot,
  }) {
    final detail = counselor.counselorDetail;
    if (detail == null) return;
    if (detail.isSlotBooked(timeSlot)) return;
    if (!detail.isSlotWithinLeadTime(date, timeSlot)) return;

    if (_cart.isNotEmpty && _cart.first.counselor.id != counselor.id) {
      return;
    }

    final id = _buildSlotId(counselor.id, date, timeSlot);
    final existingIdx = _cart.indexWhere((item) => item.id == id);

    if (existingIdx != -1) {
      _cart.removeAt(existingIdx);
    } else {
      _cart.add(
        BookingSlotItem(
          id: id,
          counselor: counselor,
          date: DateTime(date.year, date.month, date.day),
          timeSlot: timeSlot,
        ),
      );
    }
  }

  @override
  void removeCartSlot(String slotItemId) {
    _cart.removeWhere((item) => item.id == slotItemId);
  }

  @override
  void clearCart() => _cart.clear();

  @override
  Future<CounselingBooking> createPendingBooking({
    required String userId,
    required List<BookingSlotItem> items,
    required Map<String, String> messages,
    required PaymentMethodType paymentMethod,
    int discountAmount = 0,
    String? appliedUserVoucherId,
  }) async {
    final targetUserId = userId.trim().isNotEmpty
        ? userId.trim()
        : (_client.auth.currentUser?.id ?? '');
    if (targetUserId.isEmpty || items.isEmpty) {
      throw Exception('Data pengguna atau jadwal tidak valid.');
    }

    await _expireOverdueSafely();

    // 1. Validasi ketersediaan seluruh slot terlebih dahulu sebelum insert
    final resolvedSlots =
        <({BookingSlotItem item, String scheduleId, int fee})>[];
    for (final item in items) {
      final dateStr = CounselorDetail.dateKey(item.date);
      final startTimeStr = '${item.timeSlot.split('-').first.trim()}:00';

      final scheduleRow = await _client
          .from('counseling_schedules')
          .select('id, fee, status')
          .eq('user_data_id', item.counselor.id)
          .eq('schedule_date', dateStr)
          .eq('start_time', startTimeStr)
          .eq('status', 'available')
          .isFilter('deleted_at', null)
          .maybeSingle();

      if (scheduleRow == null) {
        throw StateError('SLOT_UNAVAILABLE');
      }

      resolvedSlots.add((
        item: item,
        scheduleId: scheduleRow['id'].toString(),
        fee: (scheduleRow['fee'] as num?)?.toInt() ?? item.fee,
      ));
    }

    // 2. Buat sesi konseling (pending_payment) & kunci slot jadwal (reserved)
    final createdSessionIds = <String>[];
    final subtotalBySession = <String, int>{};

    for (final slot in resolvedSlots) {
      final note = messages[slot.item.counselor.id]?.trim();

      final sessionRow = await _client
          .from('counseling_sessions')
          .insert({
            'counseling_schedule_id': slot.scheduleId,
            'client_user_data_id': targetUserId,
            'counselor_user_data_id': slot.item.counselor.id,
            'client_notes': (note == null || note.isEmpty) ? null : note,
            'status': 'pending_payment',
          })
          .select('id')
          .single();

      final sessionId = sessionRow['id'].toString();
      createdSessionIds.add(sessionId);
      subtotalBySession[sessionId] = slot.fee;

      await _client
          .from('counseling_schedules')
          .update({'status': 'reserved'})
          .eq('id', slot.scheduleId);
    }

    // 3. Buat transaksi pending dengan batas awal 15 menit
    final subtotal = subtotalBySession.values.fold<int>(0, (s, v) => s + v);
    final safeDiscount = discountAmount.clamp(0, subtotal);
    final totalPayment = subtotal - safeDiscount;
    final resolvedMethod = totalPayment == 0
        ? 'voucher_full'
        : paymentMethod.dbValue;
    final initialExpiresAt = DateTime.now().add(const Duration(minutes: 15));

    final trxRow = await _client
        .from('transactions')
        .insert({
          'user_data_id': targetUserId,
          'payment_method': resolvedMethod,
          'discount_amount': safeDiscount,
          'total_payment': totalPayment,
          'payment_status': 'pending',
          'expires_at': initialExpiresAt.toUtc().toIso8601String(),
        })
        .select('id')
        .single();

    final trxId = trxRow['id'].toString();

    await _client.from('transaction_details').insert([
      for (final sid in createdSessionIds)
        {
          'transaction_id': trxId,
          'counseling_session_id': sid,
          'subtotal_price': subtotalBySession[sid] ?? 0,
        },
    ]);

    if (appliedUserVoucherId != null &&
        appliedUserVoucherId.trim().isNotEmpty) {
      await _client.from('used_vouchers').insert({
        'transaction_id': trxId,
        'user_voucher_id': appliedUserVoucherId,
      });
      await _client
          .from('user_vouchers')
          .update({'is_used': true})
          .eq('id', appliedUserVoucherId);
    }

    clearCart();

    return CounselingBooking(
      sessionId: createdSessionIds.first,
      userId: targetUserId,
      items: List<BookingSlotItem>.from(items),
      counselorMessages: Map<String, String>.from(messages),
      paymentMethod: paymentMethod,
      status: CounselingSessionStatus.pendingPayment,
      createdAt: DateTime.now(),
      transactionId: trxId,
      discountAmount: safeDiscount,
      totalPayment: totalPayment,
      paymentExpiresAt: initialExpiresAt,
    );
  }
}
