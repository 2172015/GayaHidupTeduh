/// Komponen header standar untuk halaman tab utama aplikasi Gaya Hidup Teduh.
library;

import 'package:flutter/material.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../display/profile_avatar.dart';

/// Header standar untuk layar utama (*Home, Diary, Counseling, Profile*).
class TeduhPageHeader extends StatelessWidget {
  /// Menentukan apakah header ditampilkan (`true`) atau disembunyikan (`false`).
  final bool isActive;

  /// Widget kustom opsional di sisi kiri header (sejajar dengan aksi kanan).
  final Widget? leading;

  /// Widget aksi kustom opsional di sisi kanan header.
  final Widget? trailing;

  /// Judul utama halaman (opsional).
  final String? title;

  /// Subjudul pengantar opsional di bawah [title].
  final String? subtitle;

  /// Menampilkan tombol ikon lonceng notifikasi di kanan atas jika bernilai `true`.
  final bool showNotificationButton;

  /// Jumlah notifikasi belum dibaca; menampilkan titik indikator jika `> 0`.
  final int unreadNotificationCount;

  /// Aksi saat tombol ikon notifikasi diketuk.
  final VoidCallback? onNotificationTap;

  /// Menampilkan foto profil melingkar di sisi kanan atas jika bernilai `true`.
  final bool showProfilePicture;

  /// Path aset atau URL foto profil. Jika `null` saat [isAvatarLoading] bernilai `true`,
  /// ditampilkan placeholder netral alih-alih avatar default.
  final String? avatarAsset;

  /// Menandakan data foto profil sedang dimuat dari server.
  final bool isAvatarLoading;

  /// Ukuran diameter foto profil (default `46`).
  final double avatarSize;

  /// Aksi saat foto profil diketuk (default mengarah ke [AppNavigator.toProfile]).
  final VoidCallback? onProfileTap;

  /// Warna ikon notifikasi (default [AppColors.forestGreen]).
  final Color iconColor;

  /// Warna garis tepi foto profil (default [AppColors.forestGreen]).
  final Color? avatarBorderColor;

  /// Warna latar belakang bar header (opsional).
  final Color? backgroundColor;

  /// Jarak dalam (*padding*) bar header (default [EdgeInsets.zero]).
  final EdgeInsetsGeometry padding;

  const TeduhPageHeader({
    super.key,
    this.isActive = true,
    this.leading,
    this.trailing,
    this.title,
    this.subtitle,
    this.showNotificationButton = false,
    this.unreadNotificationCount = 0,
    this.onNotificationTap,
    this.showProfilePicture = false,
    this.avatarAsset,
    this.isAvatarLoading = false,
    this.avatarSize = 46,
    this.onProfileTap,
    this.iconColor = AppColors.forestGreen,
    this.avatarBorderColor,
    this.backgroundColor,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    if (!isActive) return const SizedBox.shrink();

    final hasTitle = title != null && title!.trim().isNotEmpty;
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;
    final hasLeftContent = leading != null || hasTitle || hasSubtitle;
    final hasRightActions =
        trailing != null || showNotificationButton || showProfilePicture;

    if (!hasLeftContent && !hasRightActions) {
      return const SizedBox.shrink();
    }

    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      color: backgroundColor,
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null)
            Expanded(child: leading!)
          else if (hasTitle || hasSubtitle)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasTitle) Text(title!, style: textTheme.displaySmall),
                  if (hasTitle && hasSubtitle) const SizedBox(height: 10),
                  if (hasSubtitle) Text(subtitle!, style: textTheme.titleSmall),
                ],
              ),
            )
          else
            const Spacer(),
          if (hasRightActions) ...[
            if (hasLeftContent) const SizedBox(width: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ?trailing,
                if (trailing != null &&
                    (showNotificationButton || showProfilePicture))
                  const SizedBox(width: 6),
                if (showNotificationButton) _buildNotificationButton(),
                if (showNotificationButton && showProfilePicture)
                  const SizedBox(width: 6),
                if (showProfilePicture) _buildProfileAvatar(context),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfileAvatar(BuildContext context) {
    final resolvedBorder = avatarBorderColor ?? AppColors.forestGreen;
    final hasAvatar = avatarAsset != null && avatarAsset!.trim().isNotEmpty;

    if (isAvatarLoading && !hasAvatar) {
      return Container(
        width: avatarSize,
        height: avatarSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.pureWhite.withValues(alpha: 0.14),
          border: Border.all(
            color: resolvedBorder.withValues(alpha: 0.45),
            width: 1.5,
          ),
        ),
        child: Center(
          child: SizedBox(
            width: avatarSize * 0.36,
            height: avatarSize * 0.36,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: resolvedBorder.withValues(alpha: 0.9),
            ),
          ),
        ),
      );
    }

    return ProfileAvatar(
      avatarAsset: avatarAsset,
      size: avatarSize,
      borderColor: resolvedBorder,
      onTap: onProfileTap ?? () => AppNavigator.toProfile(context),
    );
  }

  Widget _buildNotificationButton() {
    final hasUnread = unreadNotificationCount > 0;

    return Material(
      color: iconColor.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onNotificationTap,
        splashColor: AppColors.sageGreen.withValues(alpha: 0.25),
        highlightColor: AppColors.sageGreen.withValues(alpha: 0.12),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                hasUnread
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_rounded,
                color: iconColor,
                size: 24,
              ),
              if (hasUnread)
                Positioned(
                  top: 9,
                  right: 10,
                  child: Container(
                    width: 9.5,
                    height: 9.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.errorRed,
                      border: Border.all(
                        color: AppColors.forestGreen,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
