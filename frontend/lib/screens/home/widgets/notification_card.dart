/// Banner notifikasi dapat-diperluas (*expandable*) untuk halaman beranda.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../models/app_notification.dart';
import '../../../widgets/cards/default_card.dart';

/// Kartu pemberitahuan terpadu pada [HomeScreen] yang mewarisi [DefaultCard].
///
/// Menampilkan maksimal [maxPreviewItems] notifikasi belum dibaca dalam bentuk
/// daftar baris datar bersekat tipis di atas permukaan putih ketika diperluas,
/// serta tautan **"Lihat Semua Notifikasi"** untuk membuka daftar lengkap.
class NotificationCard extends StatefulWidget {
  /// Menentukan apakah banner ditampilkan (`true`) atau disembunyikan (`false`).
  final bool isActive;

  /// Menentukan apakah banner dapat diinteraksikan (`true`) atau nonaktif (`false`).
  final bool isEnabled;

  /// Daftar notifikasi belum dibaca yang akan diringkas.
  final List<AppNotification> unreadNotifications;

  /// Batas maksimal item notifikasi yang ditampilkan di dalam banner (default: `3`).
  final int maxPreviewItems;

  /// Callback ketika salah satu item notifikasi di dalam banner diketuk.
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
  State<NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<NotificationCard> {
  bool _isExpanded = false;

  void _toggleExpand() {
    if (!widget.isEnabled) return;
    setState(() => _isExpanded = !_isExpanded);
  }

  @override
  Widget build(BuildContext context) {
    final totalUnread = widget.unreadNotifications.length;
    if (!widget.isActive || totalUnread == 0) {
      return const SizedBox.shrink();
    }

    final previewItems = widget.unreadNotifications
        .take(widget.maxPreviewItems)
        .toList();

    return DefaultCard(
      isActive: widget.isActive,
      isEnabled: widget.isEnabled,
      backgroundColor: AppColors.sageGreen,
      hasBorder: false,
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Banner (Sage Green)
          InkWell(
            onTap: widget.isEnabled ? _toggleExpand : null,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.forestGreen.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: AppColors.forestGreen,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifikasi',
                          style: AppTextTheme.cardTitle(fontSize: 14.5),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'Ada $totalUnread pemberitahuan baru.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.cardSubtitle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.forestGreen,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Daftar Ringkas Datar di Atas Permukaan Putih Kontras
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: Column(
                children: [
                  ...previewItems.asMap().entries.map((entry) {
                    final isLast = entry.key == previewItems.length - 1;
                    final item = entry.value;

                    return Column(
                      children: [
                        InkWell(
                          onTap: widget.isEnabled
                              ? () => widget.onNotificationTap(item)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: item.category.badgeBackground,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(
                                    item.category.icon,
                                    size: 16,
                                    color: item.category.accentColor,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextTheme.cardTitle(
                                                fontSize: 12.5,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            item.formattedTime,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: AppColors.mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.message,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextTheme.cardSubtitle(
                                          fontSize: 11.5,
                                        ),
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
                            color: AppColors.forestGreen.withValues(
                              alpha: 0.10,
                            ),
                          ),
                      ],
                    );
                  }),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: OutlinedButton(
                      onPressed: widget.isEnabled
                          ? widget.onSeeAllPressed
                          : null,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.softMint,
                        foregroundColor: AppColors.forestGreen,
                        side: BorderSide(
                          color: AppColors.forestGreen.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Lihat Semua Notifikasi',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 240),
          ),
        ],
      ),
    );
  }
}