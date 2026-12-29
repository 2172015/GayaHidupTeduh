/// Komponen UI bersama untuk seluruh layar POV Admin.
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_date_formatter.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/verification_doc.dart';
import '../../../models/user/role_model.dart';

String formatAdminDateTime(DateTime dt, BuildContext context) {
  final local = dt.toLocal();
  final dateStr = AppDateFormatter.formatShortDate(local, context: context);
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '$dateStr, $hh:$mm';
}

class AdminUserAvatar extends StatelessWidget {
  final String avatarAsset;
  final String fullName;
  final double size;

  const AdminUserAvatar({
    super.key,
    required this.avatarAsset,
    required this.fullName,
    this.size = 46,
  });

  String get _initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = avatarAsset.trim();
    final isNetwork =
        trimmed.startsWith('http://') || trimmed.startsWith('https://');

    Widget fallback() => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: AppColors.softMint,
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: AppColors.forestGreen,
        ),
      ),
    );

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: trimmed.isEmpty
            ? fallback()
            : isNetwork
            ? Image.network(
                trimmed,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback(),
              )
            : Image.asset(
                trimmed,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback(),
              ),
      ),
    );
  }
}

class AdminStatusChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const AdminStatusChip({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  factory AdminStatusChip.role(BuildContext context, RoleModel role) {
    if (role.isAdmin) {
      return AdminStatusChip(
        label: context.tr('admin_user_tab_admin'),
        backgroundColor: AppColors.forestGreen.withValues(alpha: 0.14),
        textColor: AppColors.forestGreen,
      );
    }
    if (role.isCounselor) {
      return AdminStatusChip(
        label: context.tr('admin_user_tab_counselor'),
        backgroundColor: const Color(0xFF1E40AF).withValues(alpha: 0.12),
        textColor: const Color(0xFF1E40AF),
      );
    }
    return AdminStatusChip(
      label: context.tr('admin_user_tab_client'),
      backgroundColor: AppColors.softMint.withValues(alpha: 0.8),
      textColor: AppColors.forestGreen,
    );
  }

  factory AdminStatusChip.verification(
    BuildContext context,
    CounselorVerificationStatus status,
  ) {
    return switch (status) {
      CounselorVerificationStatus.verified => AdminStatusChip(
        label: context.tr('admin_verif_status_verified'),
        backgroundColor: const Color(0xFF15803D).withValues(alpha: 0.14),
        textColor: const Color(0xFF15803D),
        icon: Icons.verified_rounded,
      ),
      CounselorVerificationStatus.pending => AdminStatusChip(
        label: context.tr('admin_verif_status_pending'),
        backgroundColor: const Color(0xFFD97706).withValues(alpha: 0.15),
        textColor: const Color(0xFFB45309),
        icon: Icons.schedule_rounded,
      ),
      CounselorVerificationStatus.rejected => AdminStatusChip(
        label: context.tr('admin_verif_status_rejected'),
        backgroundColor: AppColors.errorRed.withValues(alpha: 0.14),
        textColor: AppColors.errorRed,
        icon: Icons.cancel_outlined,
      ),
      CounselorVerificationStatus.unverified => AdminStatusChip(
        label: context.tr('admin_verif_status_unverified'),
        backgroundColor: AppColors.mutedText.withValues(alpha: 0.14),
        textColor: AppColors.mutedText,
      ),
    };
  }

  factory AdminStatusChip.paymentStatus(BuildContext context, String status) {
    final normalized = status.trim().toLowerCase();
    return switch (normalized) {
      'paid' => AdminStatusChip(
        label: context.tr('admin_trx_status_paid'),
        backgroundColor: const Color(0xFF15803D).withValues(alpha: 0.14),
        textColor: const Color(0xFF15803D),
      ),
      'pending' => AdminStatusChip(
        label: context.tr('admin_trx_status_pending'),
        backgroundColor: const Color(0xFFD97706).withValues(alpha: 0.15),
        textColor: const Color(0xFFB45309),
      ),
      'refunded' => AdminStatusChip(
        label: context.tr('admin_trx_status_refunded'),
        backgroundColor: const Color(0xFF1E40AF).withValues(alpha: 0.12),
        textColor: const Color(0xFF1E40AF),
      ),
      'failed' => AdminStatusChip(
        label: context.tr('admin_trx_status_failed'),
        backgroundColor: AppColors.errorRed.withValues(alpha: 0.14),
        textColor: AppColors.errorRed,
      ),
      _ => AdminStatusChip(
        label: context.tr('admin_trx_status_cancelled'),
        backgroundColor: AppColors.mutedText.withValues(alpha: 0.14),
        textColor: AppColors.mutedText,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminEmptyOrErrorBox extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  const AdminEmptyOrErrorBox({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 40,
              color: AppColors.forestGreen.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.forestGreen,
                  side: const BorderSide(color: AppColors.forestGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(context.tr('admin_coba_lagi')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
