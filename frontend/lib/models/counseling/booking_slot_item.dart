import 'counselor_detail.dart';
import '../user/user_profile.dart';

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

  static const List<String> _shortMonths = [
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

  static const List<String> _fullMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _shortWeekdays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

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

  String get formattedFullMonthYear =>
      '${_fullMonths[date.month - 1]} ${date.year}';

  String get formattedSchedule {
    final dayName = _shortWeekdays[date.weekday - 1];
    final monthName = _shortMonths[date.month - 1];
    return '$dayName | $monthName ${date.day}, ${date.year} ($timeSlot)';
  }

  String get formattedShortDateTime {
    return '${_shortMonths[date.month - 1]} ${date.day}, ${date.year} • $timeSlot';
  }

  String get formattedDateOnly {
    return '${_shortWeekdays[date.weekday - 1]}, ${_shortMonths[date.month - 1]} ${date.day}, ${date.year}';
  }
}
