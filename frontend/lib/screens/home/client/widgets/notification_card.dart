/// Komponen pemicu bubble notifikasi di pojok kanan atas dan panel dropdown overlay.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/teduh_theme_extension.dart';
import '../../../../models/common/app_notification.dart';
import '../../../../widgets/cards/default_card.dart';

/// Tombol notifikasi di sebelah kiri foto profil yang tampil sebagai ikon lonceng bulat
/// saat kosong, dan beranimasi memanjang ke kiri menjadi *bubble pill* dengan indikator
/// angka (maksimal `99+`) di pojok kanan atas lonceng saat ada notifikasi.
class HomeNotificationTrigger extends StatelessWidget {
  /// Jumlah notifikasi belum dibaca.
  final int unreadCount;

  /// Status apakah panel dropdown notifikasi sedang terbuka.
  final bool isExpanded;

  /// Aksi saat tombol ikon (kosong) atau *bubble pill* diketuk.
  final VoidCallback onTap;

  const HomeNotificationTrigger({
    super.key,
    required this.unreadCount,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasUnread = unreadCount > 0;
    final badgeLabel = unreadCount > 99 ? '99+' : '$unreadCount';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          alignment: Alignment.centerRight,
          child: Material(
            color: hasUnread
                ? AppColors.sageGreen
                : AppColors.pureWhite.withValues(alpha: 0.14),
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            elevation: hasUnread ? 2 : 0,
            shadowColor: AppColors.black.withValues(alpha: 0.18),
            child: InkWell(
              onTap: onTap,
              customBorder: const StadiumBorder(),
              child: hasUnread
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedRotation(
                            turns: isExpanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 220),
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.forestGreen,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Notifikasi',
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.forestGreen,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.forestGreen.withValues(
                                alpha: 0.14,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_active_rounded,
                              color: AppColors.forestGreen,
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.pureWhite,
                        size: 23,
                      ),
                    ),
            ),
          ),
        ),

        // Indikator angka di pojok kanan atas lonceng (maks 99+)
        if (hasUnread)
          Positioned(
            top: -4,
            right: -4,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.errorRed,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.forestGreen, width: 1.8),
                ),
                alignment: Alignment.center,
                child: Text(
                  badgeLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.pureWhite,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Panel dropdown melayang (*overlay*) yang turun dari bubble notifikasi
/// untuk menampilkan maksimal [maxPreviewItems] notifikasi teratas tanpa header ganda.
class NotificationCard extends StatelessWidget {
  /// Menentukan apakah panel ditampilkan (`true`) atau disembunyikan (`false`).
  final bool isActive;

  /// Menentukan apakah item dapat diketuk (`true`) atau nonaktif (`false`).
  final bool isEnabled;

  /// Daftar notifikasi belum dibaca yang akan diringkas.
  final List<AppNotification> unreadNotifications;

  /// Batas maksimal item notifikasi yang ditampilkan (default: `3`).
  final int maxPreviewItems;

  /// Callback ketika salah satu item notifikasi diketuk.
  final ValueChanged<AppNotification> onNotificationTap;

  /// Callback ketika tombol **"Lihat Semua Notifikasi"** diketuk.
  final VoidCallback onSeeAllPressed;

  const NotificationCard({
    super.key,
    this.isActive = true,
    this.isEnabled = true,
    required this.unreadNotifications,
    this.maxPreviewItems = 3,
    required this.onNotificationTap,
    required this.onSeeAllPressed,
  });

  @override
  Widget build(BuildContext context) {
    final totalUnread = unreadNotifications.length;
    if (!isActive || totalUnread == 0) {
      return const SizedBox.shrink();
    }

    final textTheme = Theme.of(context).textTheme;
    final cardRadius = TeduhThemeExtension.of(context).defaultCardRadius;
    final previewItems = unreadNotifications.take(maxPreviewItems).toList();

    return DefaultCard(
      isActive: isActive,
      isEnabled: isEnabled,
      backgroundColor: AppColors.warmIvory,
      borderRadius: cardRadius,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.24),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...previewItems.asMap().entries.map((entry) {
            final isLast = entry.key == previewItems.length - 1;
            final item = entry.value;

            return Column(
              children: [
                InkWell(
                  onTap: isEnabled ? () => onNotificationTap(item) : null,
                  borderRadius: BorderRadius.circular(cardRadius * 0.6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: item.category.badgeBackground,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.category.icon,
                            size: 17,
                            color: item.category.accentColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.forestGreen,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    item.formattedTime,
                                    style: textTheme.labelSmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isLast)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.forestGreen.withValues(alpha: 0.12),
                  ),
              ],
            );
          }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton(
              onPressed: isEnabled ? onSeeAllPressed : null,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.softMint,
                side: BorderSide(
                  color: AppColors.forestGreen.withValues(alpha: 0.45),
                  width: 1.2,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Lihat Semua Notifikasi'),
            ),
          ),
        ],
      ),
    );
  }
}
