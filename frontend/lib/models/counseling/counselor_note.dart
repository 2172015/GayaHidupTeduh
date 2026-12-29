import '../../core/l10n/app_date_formatter.dart';

class CounselorNote {
  final String id;
  final DateTime date;
  final String content;

  const CounselorNote({
    required this.id,
    required this.date,
    required this.content,
  });

  String get formattedDate => AppDateFormatter.formatShortDate(date);
}
