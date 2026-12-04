import '../models/counseling/booking_slot_item.dart';
import '../models/counseling/counseling_booking.dart';
import '../models/counseling/counseling_schedule.dart';
import '../models/counseling/counseling_session_status.dart';
import '../models/counseling/counselor_detail.dart';
import '../models/counseling/counselor_note.dart';
import '../models/counseling/counselor_schedule_template.dart';
import '../models/common/payment_method_type.dart';
import '../models/user/user_profile.dart';
import 'profile_service.dart';

abstract class CounselingService {
  Future<CounselingBooking> cancelBooking(String sessionId);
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
  void loadBookingIntoCart(CounselingBooking booking);
  void clearCart();

  Future<List<CounselingBooking>> getUserBookings(String userId);
  Future<CounselingBooking> createPendingBooking({
    required String userId,
    required List<BookingSlotItem> items,
    required Map<String, String> messages,
    required PaymentMethodType paymentMethod,
    String? existingPendingSessionId,
  });
  Future<void> confirmPayment(String sessionId);
  Future<CounselingBooking> submitSessionReview({
    required String sessionId,
    required int rating,
    required String reviewText,
  });

  // Kontrak method POV Counselor
  Future<List<CounselingBooking>> getCounselorBookings(String counselorId);
  Future<CounselingBooking?> getBookingBySessionId(String sessionId);
  Future<CounselingBooking> completeSession(String sessionId);
  Future<CounselingBooking> addCounselorNote({
    required String sessionId,
    required String content,
  });
  Future<CounselingBooking> updateMeetLink({
    required String sessionId,
    required String meetLink,
  });
  Future<UserProfile> updateCounselorSchedule({
    required String counselorId,
    required Map<String, List<String>> scheduleByDate,
  });

  // Sistem Jadwal Preset & Slot Individual
  Future<List<CounselorScheduleTemplate>> getSavedScheduleTemplates(
    String counselorId,
  );
  Future<CounselorScheduleTemplate?> getTemplateById(String templateId);
  Future<List<CounselingSchedule>> getCounselorSchedules(String counselorId);
  Future<List<CounselingSchedule>> createSchedulesFromTemplate({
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

class MockCounselingService implements CounselingService {
  static bool _seeded = false;

  static final List<BookingSlotItem> _cart = [];
  static final List<CounselorScheduleTemplate> _templates = [];
  static final List<CounselingSchedule> _schedules = [];
  static final List<CounselingBooking> _bookings = [];

  MockCounselingService() {
    _ensureSeeded();
  }

  void _ensureSeeded() {
    if (_seeded) return;
    _seeded = true;

    final c1 = MockProfileService.getUserByIdSync('c1')!;
    final c2 = MockProfileService.getUserByIdSync('c2')!;
    final c3 = MockProfileService.getUserByIdSync('c3')!;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dayAfter = today.add(const Duration(days: 2));

    _bookings.addAll([
      CounselingBooking(
        sessionId: '#CS-2089202611',
        userId: '278392',
        items: [
          BookingSlotItem(
            id: 'init-1',
            counselor: c1,
            date: DateTime(2026, 11, 29),
            timeSlot: '08:00 - 10:00',
          ),
        ],
        status: CounselingSessionStatus.pendingPayment,
        paymentMethod: PaymentMethodType.bcaVirtualAccount,
        createdAt: DateTime(2026, 11, 25, 10, 0),
      ),
      CounselingBooking(
        sessionId: '#CS-2089202612',
        userId: '278392',
        items: [
          BookingSlotItem(
            id: 'init-2',
            counselor: c2,
            date: tomorrow,
            timeSlot: '10:00 - 11:00',
          ),
        ],
        status: CounselingSessionStatus.scheduled,
        meetLink: 'https://meet.google.com/teduh-clara-aktif',
        notes: [
          CounselorNote(
            id: 'n1',
            date: DateTime(2026, 11, 19),
            content: 'Klien sudah mulai mampu mengenali pemicu stres harian dengan baik.',
          ),
        ],
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      CounselingBooking(
        sessionId: '#CS-2089202609',
        userId: '278392',
        items: [
          BookingSlotItem(
            id: 'init-3',
            counselor: c3,
            date: DateTime(2026, 8, 17),
            timeSlot: '08:00 - 10:00',
          ),
        ],
        status: CounselingSessionStatus.cancelled,
        createdAt: DateTime(2026, 8, 15, 9, 0),
      ),
      CounselingBooking(
        sessionId: '#CS-2089202610',
        userId: '278392',
        items: [
          BookingSlotItem(
            id: 'init-4',
            counselor: c2,
            date: DateTime(2026, 11, 18),
            timeSlot: '10:00 - 12:00',
          ),
        ],
        status: CounselingSessionStatus.completed,
        meetLink: 'https://meet.google.com/teduh-cs-2089',
        notes: [
          CounselorNote(
            id: 'n1',
            date: DateTime(2026, 11, 19),
            content: 'The patient is very good at handling his own emotions, but need to be open to others about his feelings',
          ),
          CounselorNote(
            id: 'n2',
            date: DateTime(2026, 11, 23),
            content: 'Great improvement, the patient has a better understanding of his emotion, and has opened up his feelings',
          ),
        ],
        createdAt: DateTime(2026, 11, 16, 11, 0),
      ),
    ]);

    final weekdayTemplate = CounselorScheduleTemplate(
      id: 'tpl-c2-reguler',
      counselorId: 'c2',
      title: 'Jadwal Reguler Pagi & Sore',
      durationMinutes: 60,
      defaultPrice: 250500,
      repeatType: ScheduleRepeatType.weeklyForever,
      startDate: today,
      weeklyRules: {
        for (final wd in [1, 2, 3, 4, 5])
          wd: const [
            ScheduleTimeWindow(startMinutes: 9 * 60, endMinutes: 12 * 60),
            ScheduleTimeWindow(startMinutes: 15 * 60, endMinutes: 17 * 60),
          ],
      },
      isSaved: true,
    );

    _templates.add(weekdayTemplate);

    _schedules.addAll([
      CounselingSchedule(
        id: 'sch-seed-1',
        templateId: weekdayTemplate.id,
        startAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9, 0),
        endAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 10, 0),
        price: 250500,
        status: CounselingScheduleStatus.available,
      ),
      CounselingSchedule(
        id: 'sch-seed-2',
        templateId: weekdayTemplate.id,
        startAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 10, 0),
        endAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 11, 0),
        price: 250500,
        status: CounselingScheduleStatus.booked,
        bookingSessionId: '#CS-2089202612',
      ),
      CounselingSchedule(
        id: 'sch-seed-3',
        templateId: weekdayTemplate.id,
        startAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 15, 0),
        endAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 16, 0),
        price: 250500,
        status: CounselingScheduleStatus.available,
      ),
      CounselingSchedule(
        id: 'sch-seed-4',
        templateId: weekdayTemplate.id,
        startAt: DateTime(dayAfter.year, dayAfter.month, dayAfter.day, 10, 0),
        endAt: DateTime(dayAfter.year, dayAfter.month, dayAfter.day, 11, 0),
        price: 250500,
        status: CounselingScheduleStatus.available,
      ),
      CounselingSchedule(
        id: 'sch-seed-5',
        templateId: weekdayTemplate.id,
        startAt: DateTime(dayAfter.year, dayAfter.month, dayAfter.day, 16, 0),
        endAt: DateTime(dayAfter.year, dayAfter.month, dayAfter.day, 17, 0),
        price: 275000,
        status: CounselingScheduleStatus.available,
      ),
    ]);

    _syncCounselorScheduleMap('c2');
  }

  void _autoCompleteExpiredSessions() {
    final now = DateTime.now();

    for (int i = 0; i < _bookings.length; i++) {
      final b = _bookings[i];
      if (b.status == CounselingSessionStatus.scheduled &&
          now.isAfter(b.sessionEndAt)) {
        _bookings[i] = b.copyWith(status: CounselingSessionStatus.completed);
      }
    }

    for (int i = 0; i < _schedules.length; i++) {
      final s = _schedules[i];
      if (s.status != CounselingScheduleStatus.completed &&
          now.isAfter(s.endAt)) {
        _schedules[i] = s.copyWith(status: CounselingScheduleStatus.completed);
      }
    }
  }

  String? _ownerCounselorIdOf(CounselingSchedule schedule) {
    final tpl = _templates
        .where((t) => t.id == schedule.templateId)
        .firstOrNull;
    return tpl?.counselorId;
  }

  void _syncCounselorScheduleMap(String counselorId) {
    final user = MockProfileService.getUserByIdSync(counselorId);
    final detail = user?.counselorDetail;
    if (user == null || detail == null) return;

    final map = <String, List<String>>{};
    for (final s in _schedules) {
      if (_ownerCounselorIdOf(s) != counselorId) continue;
      if (s.status != CounselingScheduleStatus.available) continue;
      final key = CounselorDetail.dateKey(s.startAt);
      map.putIfAbsent(key, () => []).add(s.timeSlotLabel);
    }

    for (final list in map.values) {
      list.sort();
    }

    MockProfileService.saveUserSync(
      user.copyWith(counselorDetail: detail.copyWith(scheduleByDate: map)),
    );
  }

  @override
  List<UserProfile> getCounselors() => MockProfileService.getCounselorsSync();

  @override
  List<BookingSlotItem> getCartItems() => List.unmodifiable(_cart);

  @override
  UserProfile? get activeCartCounselor =>
      _cart.isEmpty ? null : _cart.first.counselor;

  String _buildSlotId(String counselorId, DateTime date, String timeSlot) {
    final dateKey = '${date.year}${date.month}${date.day}';
    return '$counselorId-$dateKey-$timeSlot';
  }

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
  void loadBookingIntoCart(CounselingBooking booking) {
    _cart
      ..clear()
      ..addAll(booking.items);
  }

  @override
  void clearCart() => _cart.clear();

  @override
  Future<List<CounselingBooking>> getUserBookings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _autoCompleteExpiredSessions();
    return _bookings.where((b) => b.userId == userId).toList();
  }

  @override
  Future<CounselingBooking> createPendingBooking({
    required String userId,
    required List<BookingSlotItem> items,
    required Map<String, String> messages,
    required PaymentMethodType paymentMethod,
    String? existingPendingSessionId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (existingPendingSessionId != null) {
      final idx = _bookings.indexWhere(
        (b) => b.sessionId == existingPendingSessionId,
      );
      if (idx != -1) {
        final updated = _bookings[idx].copyWith(
          items: List<BookingSlotItem>.from(items),
          counselorMessages: Map<String, String>.from(messages),
          paymentMethod: paymentMethod,
          status: CounselingSessionStatus.pendingPayment,
        );
        _bookings[idx] = updated;
        clearCart();
        return updated;
      }
    }

    final newSessionId =
        '#CS-${DateTime.now().millisecondsSinceEpoch.toString().substring(3)}';
    final created = CounselingBooking(
      sessionId: newSessionId,
      userId: userId,
      items: List<BookingSlotItem>.from(items),
      counselorMessages: Map<String, String>.from(messages),
      paymentMethod: paymentMethod,
      status: CounselingSessionStatus.pendingPayment,
      createdAt: DateTime.now(),
    );

    _bookings.insert(0, created);
    clearCart();
    return created;
  }

  @override
  Future<void> confirmPayment(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _bookings.indexWhere((b) => b.sessionId == sessionId);
    if (idx == -1) return;

    final pendingOrder = _bookings[idx];
    _bookings.removeAt(idx);

    for (int i = 0; i < pendingOrder.items.length; i++) {
      final slot = pendingOrder.items[i];
      final individualId = pendingOrder.items.length == 1
          ? pendingOrder.sessionId
          : '${pendingOrder.sessionId}-${i + 1}';

      _bookings.insert(
        0,
        CounselingBooking(
          sessionId: individualId,
          userId: pendingOrder.userId,
          items: [slot],
          counselorMessages: pendingOrder.counselorMessages,
          paymentMethod: pendingOrder.paymentMethod,
          status: CounselingSessionStatus.scheduled,
          meetLink: '',
          createdAt: DateTime.now(),
        ),
      );
    }
  }

  @override
  Future<CounselingBooking> submitSessionReview({
    required String sessionId,
    required int rating,
    required String reviewText,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _bookings.indexWhere((b) => b.sessionId == sessionId);
    final updated = _bookings[idx].copyWith(
      userRating: rating,
      userReview: reviewText.trim(),
    );
    _bookings[idx] = updated;
    return updated;
  }

  @override
  Future<CounselingBooking> cancelBooking(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final idx = _bookings.indexWhere((b) => b.sessionId == sessionId);
    final updated = _bookings[idx].copyWith(
      status: CounselingSessionStatus.cancelled,
    );
    _bookings[idx] = updated;
    return updated;
  }

  @override
  Future<List<CounselingBooking>> getCounselorBookings(
    String counselorId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _autoCompleteExpiredSessions();
    return _bookings
        .where((b) => b.items.any((item) => item.counselor.id == counselorId))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<CounselingBooking?> getBookingBySessionId(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _autoCompleteExpiredSessions();
    return _bookings.where((b) => b.sessionId == sessionId).firstOrNull;
  }

  @override
  Future<CounselingBooking> completeSession(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 350));
    final idx = _bookings.indexWhere((b) => b.sessionId == sessionId);
    final updated = _bookings[idx].copyWith(
      status: CounselingSessionStatus.completed,
    );
    _bookings[idx] = updated;

    for (int i = 0; i < _schedules.length; i++) {
      if (_schedules[i].bookingSessionId == sessionId) {
        _schedules[i] = _schedules[i].copyWith(
          status: CounselingScheduleStatus.completed,
        );
      }
    }
    return updated;
  }

  @override
  Future<CounselingBooking> addCounselorNote({
    required String sessionId,
    required String content,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final idx = _bookings.indexWhere((b) => b.sessionId == sessionId);
    final newNote = CounselorNote(
      id: 'n-${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      content: content.trim(),
    );
    final updatedNotes = [..._bookings[idx].notes, newNote];
    final updated = _bookings[idx].copyWith(notes: updatedNotes);
    _bookings[idx] = updated;
    return updated;
  }

  @override
  Future<CounselingBooking> updateMeetLink({
    required String sessionId,
    required String meetLink,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final idx = _bookings.indexWhere((b) => b.sessionId == sessionId);
    final updated = _bookings[idx].copyWith(meetLink: meetLink.trim());
    _bookings[idx] = updated;
    return updated;
  }

  @override
  Future<UserProfile> updateCounselorSchedule({
    required String counselorId,
    required Map<String, List<String>> scheduleByDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final user = MockProfileService.getUserByIdSync(counselorId)!;
    final detail = user.counselorDetail!;
    final cloned = {
      for (final entry in scheduleByDate.entries)
        entry.key: List<String>.from(entry.value),
    };
    return MockProfileService.saveUserSync(
      user.copyWith(counselorDetail: detail.copyWith(scheduleByDate: cloned)),
    );
  }

  @override
  Future<List<CounselorScheduleTemplate>> getSavedScheduleTemplates(
    String counselorId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _templates
        .where(
          (t) =>
              t.counselorId == counselorId && t.isSaved && t.deletedAt == null,
        )
        .toList();
  }

  @override
  Future<CounselorScheduleTemplate?> getTemplateById(String templateId) async {
    return _templates.where((t) => t.id == templateId).firstOrNull;
  }

  @override
  Future<List<CounselingSchedule>> getCounselorSchedules(
    String counselorId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 180));
    _autoCompleteExpiredSessions();
    return _schedules
        .where((s) => _ownerCounselorIdOf(s) == counselorId)
        .toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  }

  @override
  Future<List<CounselingSchedule>> createSchedulesFromTemplate({
    required CounselorScheduleTemplate template,
    List<DateTime> excludedDates = const [],
    bool overwriteConflicts = false,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _autoCompleteExpiredSessions();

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
    final candidates = <CounselingSchedule>[];
    int seq = 0;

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
          candidates.add(
            CounselingSchedule(
              id: 'sch-${DateTime.now().millisecondsSinceEpoch}-${seq++}',
              templateId: template.id,
              startAt: slotStart,
              endAt: slotEnd,
              price: template.defaultPrice,
              status: CounselingScheduleStatus.available,
            ),
          );
          cursor += template.durationMinutes;
        }
      }
    }

    if (candidates.isEmpty) {
      throw StateError(
        'Tidak ada slot yang terbentuk. Periksa rentang jam, durasi sesi, dan tanggal libur.',
      );
    }

    final existingActive = _schedules
        .where(
          (s) =>
              _ownerCounselorIdOf(s) == template.counselorId &&
              s.status != CounselingScheduleStatus.completed,
        )
        .toList();

    final conflictingExisting = <CounselingSchedule>[];
    final nonConflictingCandidates = <CounselingSchedule>[];

    for (final cand in candidates) {
      final hits = existingActive
          .where(
            (existing) => cand.overlapsWith(existing.startAt, existing.endAt),
          )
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
      // Tetap simpan slot yang tidak bentrok, lalu beri warning dengan daftar bentrok
      if (nonConflictingCandidates.isNotEmpty) {
        if (!_templates.any((t) => t.id == template.id)) {
          _templates.add(template);
        }
        _schedules.addAll(nonConflictingCandidates);
        _syncCounselorScheduleMap(template.counselorId);
      }
      conflictingExisting.sort((a, b) => a.startAt.compareTo(b.startAt));
      throw ScheduleOverlapException(conflictingExisting);
    }

    if (overwriteConflicts && conflictingExisting.isNotEmpty) {
      final removableIds = conflictingExisting
          .where((s) => s.status == CounselingScheduleStatus.available)
          .map((s) => s.id)
          .toSet();
      _schedules.removeWhere((s) => removableIds.contains(s.id));
    }

    // Filter ulang kandidat jika ada slot `booked` yang tidak boleh ditimpa
    final finalToInsert = candidates.where((cand) {
      final hitsBooked = _schedules.any(
        (existing) =>
            _ownerCounselorIdOf(existing) == template.counselorId &&
            existing.status == CounselingScheduleStatus.booked &&
            cand.overlapsWith(existing.startAt, existing.endAt),
      );
      return !hitsBooked;
    }).toList();

    if (!_templates.any((t) => t.id == template.id)) {
      _templates.add(template);
    }
    _schedules.addAll(finalToInsert);
    _syncCounselorScheduleMap(template.counselorId);
    return finalToInsert;
  }

  @override
  Future<CounselingSchedule> updateIndividualSchedule({
    required String scheduleId,
    DateTime? startAt,
    DateTime? endAt,
    int? price,
  }) async {
    await Future.delayed(const Duration(milliseconds: 220));
    final idx = _schedules.indexWhere((s) => s.id == scheduleId);
    if (idx == -1) throw StateError('Jadwal tidak ditemukan.');

    final current = _schedules[idx];
    if (current.status != CounselingScheduleStatus.available) {
      throw StateError(
        'Jadwal yang sudah dipesan atau selesai tidak dapat diubah.',
      );
    }

    final nextStart = startAt ?? current.startAt;
    final nextEnd = endAt ?? current.endAt;
    final counselorId = _ownerCounselorIdOf(current);

    if (counselorId != null) {
      final conflicts = _schedules
          .where(
            (s) =>
                s.id != current.id &&
                _ownerCounselorIdOf(s) == counselorId &&
                s.status != CounselingScheduleStatus.completed &&
                s.overlapsWith(nextStart, nextEnd),
          )
          .toList();
      if (conflicts.isNotEmpty) {
        throw ScheduleOverlapException(conflicts);
      }
    }

    final updated = current.copyWith(
      startAt: nextStart,
      endAt: nextEnd,
      price: price ?? current.price,
    );
    _schedules[idx] = updated;
    if (counselorId != null) _syncCounselorScheduleMap(counselorId);
    return updated;
  }

  @override
  Future<void> deleteIndividualSchedule(String scheduleId) async {
    await Future.delayed(const Duration(milliseconds: 180));
    final idx = _schedules.indexWhere((s) => s.id == scheduleId);
    if (idx == -1) return;

    final target = _schedules[idx];
    if (target.status != CounselingScheduleStatus.available) {
      throw StateError('Sesi yang sudah dipesan klien tidak dapat dihapus.');
    }

    final counselorId = _ownerCounselorIdOf(target);
    _schedules.removeAt(idx);
    if (counselorId != null) _syncCounselorScheduleMap(counselorId);
  }

  @override
  Future<void> deleteScheduleTemplate(String templateId) async {
    await Future.delayed(const Duration(milliseconds: 220));
    final idx = _templates.indexWhere((t) => t.id == templateId);
    if (idx == -1) return;

    final counselorId = _templates[idx].counselorId;

    _templates[idx] = _templates[idx].copyWith(deletedAt: DateTime.now());
    _schedules.removeWhere(
      (s) =>
          s.templateId == templateId &&
          s.status == CounselingScheduleStatus.available,
    );
    _syncCounselorScheduleMap(counselorId);
  }
}
