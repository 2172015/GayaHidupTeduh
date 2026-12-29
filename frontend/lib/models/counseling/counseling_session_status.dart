import 'package:flutter/material.dart';

import '../../core/l10n/app_i18n.dart';

enum CounselingSessionStatus {
  pendingPayment(
    dbValue: 'pending_payment',
    label: 'Pending Payment',
    labelKey: 'konseling_status_pending',
    backgroundColor: Color(0xFFF5DFB5),
    textColor: Color(0xFFB36B16),
  ),
  scheduled(
    dbValue: 'scheduled',
    label: 'Scheduled',
    labelKey: 'konseling_status_scheduled',
    backgroundColor: Color(0xFFD3E3FD),
    textColor: Color(0xFF3367D6),
  ),
  completed(
    dbValue: 'completed',
    label: 'Completed',
    labelKey: 'konseling_status_completed',
    backgroundColor: Color(0xFFD8E8C8),
    textColor: Color(0xFF4A7729),
  ),
  cancelled(
    dbValue: 'cancelled',
    label: 'Cancelled',
    labelKey: 'konseling_status_cancelled',
    backgroundColor: Color(0xFFF8C6C6),
    textColor: Color(0xFFC63D3D),
  );

  final String dbValue;
  final String label;
  final String labelKey;
  final Color backgroundColor;
  final Color textColor;

  const CounselingSessionStatus({
    required this.dbValue,
    required this.label,
    required this.labelKey,
    required this.backgroundColor,
    required this.textColor,
  });

  String localizedLabel([BuildContext? context]) =>
      context != null ? context.tr(labelKey) : AppI18n.t(labelKey);

  bool get isOngoing =>
      this == CounselingSessionStatus.pendingPayment ||
      this == CounselingSessionStatus.scheduled;

  static CounselingSessionStatus fromDbValue(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'pending_payment' => CounselingSessionStatus.pendingPayment,
      'scheduled' || 'ongoing' => CounselingSessionStatus.scheduled,
      'completed' => CounselingSessionStatus.completed,
      'cancelled' => CounselingSessionStatus.cancelled,
      _ => CounselingSessionStatus.pendingPayment,
    };
  }
}
