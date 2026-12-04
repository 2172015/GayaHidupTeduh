/// Lencana status sesi konseling yang mewarisi [Pill].
library;

import 'package:flutter/material.dart';

import '../../../../models/counseling/counseling_session_status.dart';
import '../../../../widgets/display/pill.dart';

/// Menampilkan status [CounselingSessionStatus] dalam bentuk [Pill] standar.
class CounselingStatusPill extends Pill {
  /// Status sesi konseling yang ditampilkan.
  final CounselingSessionStatus status;

  CounselingStatusPill({
    super.key,
    required this.status,
    super.borderRadius = 12,
    super.fontSize = 11.5,
    super.fontWeight = FontWeight.w600,
    super.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  }) : super(
         label: status.label,
         backgroundColor: status.backgroundColor,
         foregroundColor: status.textColor,
       );
}
