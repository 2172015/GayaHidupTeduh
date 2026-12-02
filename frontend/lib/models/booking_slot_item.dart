import 'counselor.dart';

class BookingSlotItem {
  final String id;
  final Counselor counselor;
  final DateTime date;
  final String timeSlot;

  const BookingSlotItem({
    required this.id,
    required this.counselor,
    required this.date,
    required this.timeSlot,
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
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  int get fee => counselor.feePerSession;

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
