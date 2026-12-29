/// Model data notifikasi terpadu untuk aplikasi Gaya Hidup Teduh.
library;

import 'package:flutter/material.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/l10n/locale_controller.dart';
import '../../core/theme/app_colors.dart';

enum NotificationCategory {
  mail(
    label: 'Pesan Konselor',
    labelKey: 'notif_kat_mail',
    icon: Icons.mark_email_unread_rounded,
    accentColor: AppColors.forestGreen,
    badgeBackground: Color(0xFFDCEAD1),
  ),
  counseling(
    label: 'Jadwal Konseling',
    labelKey: 'notif_kat_konseling',
    icon: Icons.event_available_rounded,
    accentColor: AppColors.forestGreen,
    badgeBackground: Color(0xFFE9D8A6),
  ),
  streak(
    label: 'Pohon Kehidupan',
    labelKey: 'notif_kat_streak',
    icon: Icons.local_fire_department_rounded,
    accentColor: AppColors.lightForestGreen,
    badgeBackground: Color(0xFFDCEAD1),
  ),
  voucher(
    label: 'Voucher Baru',
    labelKey: 'notif_kat_voucher',
    icon: Icons.confirmation_number_rounded,
    accentColor: Color(0xFF9C7A3C),
    badgeBackground: Color(0xFFE9D8A6),
  );

  final String label;
  final String labelKey;
  final IconData icon;
  final Color accentColor;
  final Color badgeBackground;

  const NotificationCategory({
    required this.label,
    required this.labelKey,
    required this.icon,
    required this.accentColor,
    required this.badgeBackground,
  });

  String localizedLabel(BuildContext context) => context.tr(labelKey);

  static NotificationCategory fromDbType(String? rawType) {
    return switch (rawType?.trim().toLowerCase()) {
      'mail_message' || 'mail' || 'chat' => NotificationCategory.mail,
      'voucher' || 'promo' || 'reward' => NotificationCategory.voucher,
      'achievement' ||
      'streak' ||
      'mood' ||
      'diary' => NotificationCategory.streak,
      _ => NotificationCategory.counseling,
    };
  }
}

class AppNotification {
  final String id;
  final NotificationCategory category;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? referenceId;

  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.referenceId,
  });

  factory AppNotification.fromSupabase(Map<String, dynamic> json) {
    final parsedDate =
        DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ??
        DateTime.now();

    return AppNotification(
      id: json['id']?.toString() ?? '',
      category: NotificationCategory.fromDbType(json['type']?.toString()),
      title: json['title']?.toString() ?? '',
      message: json['body']?.toString() ?? '',
      createdAt: parsedDate,
      isRead: json['is_read'] as bool? ?? false,
      referenceId: json['reference_id']?.toString(),
    );
  }

  /// Format waktu ringkas dwibahasa (jam jika hari ini, tanggal & bulan singkat jika hari lain).
  String get formattedTime {
    final local = createdAt.toLocal();
    final now = DateTime.now();
    final isToday =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;

    if (isToday) {
      final hour12 = local.hour == 0
          ? 12
          : (local.hour > 12 ? local.hour - 12 : local.hour);
      final minute = local.minute.toString().padLeft(2, '0');
      final period = local.hour >= 12 ? 'PM' : 'AM';
      return '${hour12.toString().padLeft(2, '0')}:$minute $period';
    }

    const monthsId = [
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
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final months = LocaleController.instance.isEnglish ? monthsEn : monthsId;
    return '${local.day} ${months[local.month - 1]}';
  }

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      category: category,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      referenceId: referenceId,
    );
  }
}
