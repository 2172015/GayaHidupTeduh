import '../../core/l10n/app_date_formatter.dart';
import '../user/user_profile.dart';
import 'counselor_detail.dart';

class BookingSlotItem {
  final String id;
  final UserProfile counselor;
  final DateTime date;
  final String timeSlot;
  final int? customFee;

  const BookingSlotItem({
    required this.id,
    required this.counselor,
    required this.date,
    required this.timeSlot,
    this.customFee,
  });

  int get fee => customFee ?? (counselor.counselorDetail?.feePerSession ?? 0);

  DateTime get startAt => CounselorDetail.parseSlotDateTime(date, timeSlot);

  DateTime get endAt {
    final segments = timeSlot.split('-');
    if (segments.length < 2) {
      return startAt.add(const Duration(hours: 1));
    }
    final endSegment = segments[1].trim();
    final endDateTime = CounselorDetail.parseSlotDateTime(date, endSegment);
    if (!endDateTime.isAfter(startAt)) {
      return startAt.add(const Duration(hours: 1));
    }
    return endDateTime;
  }

  String get monthYearKey =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}';

  String get formattedFullMonthYear => AppDateFormatter.formatMonthYear(date);

  String get formattedSchedule =>
      '${AppDateFormatter.weekdayShort(date.weekday)} | '
      '${AppDateFormatter.formatShortDate(date)} ($timeSlot)';

  String get formattedShortDateTime =>
      '${AppDateFormatter.formatShortDate(date)} • $timeSlot';

  String get formattedDateOnly =>
      '${AppDateFormatter.weekdayShort(date.weekday)}, '
      '${AppDateFormatter.formatShortDate(date)}';
}
