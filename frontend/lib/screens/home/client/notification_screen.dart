/// Halaman daftar notifikasi lengkap untuk aplikasi Gaya Hidup Teduh.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/common/app_notification.dart';
import '../../../services/counseling_service.dart';
import '../../../services/notification_service.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/cards/card_tile.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';
import '../../mailbox/mail_screen.dart';
import '../../profile/client/voucher_list_screen.dart';

class NotificationScreen extends StatefulWidget {
  final String userId;
  final NotificationService? notificationService;
  final CounselingService? counselingService;
  final ProfileService? profileService;

  const NotificationScreen({
    super.key,
    required this.userId,
    this.notificationService,
    this.counselingService,
    this.profileService,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const double _collapseDistance = 135.0;

  late final NotificationService _notificationService;
  late final CounselingService _counselingService;
  late final ProfileService _profileService;
  final ScrollController _scrollController = ScrollController();

  VoidCallback? _unsubscribeNotifications;
  Timer? _notifDebounce;

  List<AppNotification> _notifications = [];
  NotificationCategory? _selectedCategory;
  double _scrollProgress = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _notificationService =
        widget.notificationService ?? SupabaseNotificationService();
    _counselingService =
        widget.counselingService ?? SupabaseCounselingService();
    _profileService = widget.profileService ?? SupabaseProfileService();
    _scrollController.addListener(_onScroll);
    _loadNotifications();
    _unsubscribeNotifications = _notificationService.subscribeToNotifications(
      userId: widget.userId,
      onChanged: _scheduleRealtimeRefresh,
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nextProgress = (_scrollController.offset / _collapseDistance).clamp(
      0.0,
      1.0,
    );
    if ((nextProgress - _scrollProgress).abs() > 0.01) {
      setState(() => _scrollProgress = nextProgress);
    }
  }

  void _scheduleRealtimeRefresh() {
    _notifDebounce?.cancel();
    _notifDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _loadNotifications(showLoader: false);
    });
  }

  @override
  void dispose() {
    _notifDebounce?.cancel();
    _unsubscribeNotifications?.call();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifications({bool showLoader = true}) async {
    if (showLoader) {
      setState(() => _isLoading = true);
    }
    try {
      final items = await _notificationService.getNotifications(widget.userId);
      if (!mounted) return;
      setState(() {
        _notifications = items;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('NotificationScreen load error: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _showActionError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('notif_galat_aksi')),
        backgroundColor: AppColors.errorRed,
      ),
    );
  }

  Future<void> _markAllRead() async {
    try {
      await _notificationService.markAllAsRead(widget.userId);
      await _loadNotifications(showLoader: false);
    } catch (e) {
      debugPrint('NotificationScreen markAllRead error: $e');
      _showActionError();
    }
  }

  Future<void> _deleteSingleNotification(AppNotification item) async {
    try {
      await _notificationService.deleteNotification(item.id);
      await _loadNotifications(showLoader: false);
    } catch (e) {
      debugPrint('NotificationScreen deleteSingle error: $e');
      _showActionError();
    }
  }

  Future<void> _confirmDeleteAllRead() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr('notif_hapus_dibaca_judul'),
      message: context.tr('notif_hapus_dibaca_pesan'),
      confirmLabel: context.tr('notif_hapus_konfirmasi'),
      isDestructive: true,
    );
    if (!confirmed) return;

    try {
      await _notificationService.deleteAllRead(widget.userId);
      await _loadNotifications(showLoader: false);
    } catch (e) {
      debugPrint('NotificationScreen deleteAllRead error: $e');
      _showActionError();
    }
  }

  Future<void> _handleNotificationTap(AppNotification item) async {
    try {
      if (!item.isRead) {
        await _notificationService.markAsRead(item.id);
      }
    } catch (e) {
      debugPrint('NotificationScreen markAsRead error: $e');
    }
    if (!mounted) return;

    switch (item.category) {
      case NotificationCategory.mail:
        final bookings = await _counselingService.getUserBookings(
          widget.userId,
        );
        final profile = await _profileService.getProfile(widget.userId);
        if (!mounted) return;

        final matched =
            bookings
                .where(
                  (b) =>
                      b.sessionId == item.referenceId ||
                      b.primaryItem.counselor.id == item.referenceId,
                )
                .firstOrNull ??
            bookings.where((b) => b.status.isOngoing).firstOrNull ??
            bookings.firstOrNull;

        if (matched != null) {
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (_) => MailScreen(
                booking: matched,
                currentUserId: widget.userId,
                currentUserName: AppNavigator.currentFullname,
                currentUserAvatarAsset: profile.avatarAsset,
              ),
            ),
          );
        } else {
          AppNavigator.toCounseling(context);
          return;
        }
        break;
      case NotificationCategory.counseling:
        AppNavigator.toCounseling(context);
        return;
      case NotificationCategory.voucher:
        await Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (_) => VoucherListScreen(userId: widget.userId),
          ),
        );
        break;
      case NotificationCategory.streak:
        await AppNavigator.toMoodHistory(context);
        break;
    }

    await _loadNotifications(showLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final hasUnread = _notifications.any((n) => !n.isRead);
    final hasRead = _notifications.any((n) => n.isRead);
    final filtered = _selectedCategory == null
        ? _notifications
        : _notifications.where((n) => n.category == _selectedCategory).toList();

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          TeduhScrollHeader(
            title: context.tr('notif_tombol'),
            scrollProgress: _scrollProgress,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
            fadeActionsWithScroll: false,
            actions: [
              if (hasUnread)
                TeduhHeaderCircleButton(
                  icon: Icons.done_all_rounded,
                  iconColor: AppColors.forestGreen,
                  backgroundColor: AppColors.sageGreen,
                  tooltip: context.tr('notif_tandai_semua_dibaca'),
                  onPressed: _markAllRead,
                ),
              if (hasRead)
                TeduhHeaderCircleButton(
                  icon: Icons.delete_sweep_outlined,
                  iconColor: AppColors.pureWhite,
                  backgroundColor: AppColors.errorRed.withValues(alpha: 0.85),
                  tooltip: context.tr('notif_hapus_semua_dibaca'),
                  onPressed: _confirmDeleteAllRead,
                ),
            ],
          ),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return RefreshIndicator(
                  color: AppColors.forestGreen,
                  backgroundColor: AppColors.warmIvory,
                  displacement: 18,
                  onRefresh: () => _loadNotifications(showLoader: false),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
                    slivers: [
                      SliverToBoxAdapter(
                        child: ColoredBox(
                          color: AppColors.forestGreen,
                          child: TeduhScrollFadeSection(
                            scrollProgress: _scrollProgress,
                            child: DefaultHeroSection(
                              backgroundColor: AppColors.forestGreen,
                              title: context.tr('notif_tombol'),
                              titleStyle: textTheme.displaySmall,
                              subtitle: context.tr('notif_subjudul'),
                            ),
                          ),
                        ),
                      ),

                      SliverToBoxAdapter(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Container(
                            width: double.infinity,
                            color: AppColors.warmIvory,
                            padding: EdgeInsets.only(
                              top: 18,
                              bottom: 24 + bottomInset,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    0,
                                    24,
                                    18,
                                  ),
                                  child: Row(
                                    children: [
                                      _buildFilterPill(
                                        label: context.tr('notif_filter_semua'),
                                        category: null,
                                      ),
                                      const SizedBox(width: 8),
                                      ...NotificationCategory.values.map((cat) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            right: 8,
                                          ),
                                          child: _buildFilterPill(
                                            label: cat.localizedLabel(context),
                                            category: cat,
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ),

                                if (_isLoading)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 64),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.forestGreen,
                                      ),
                                    ),
                                  )
                                else if (filtered.isEmpty)
                                  DefaultSection(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 48,
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 60,
                                            height: 60,
                                            decoration: const BoxDecoration(
                                              color: AppColors.softMint,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.notifications_none_rounded,
                                              size: 32,
                                              color: AppColors.forestGreen,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          Text(
                                            context.tr('notif_kosong_judul'),
                                            textAlign: TextAlign.center,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            context.tr('notif_kosong_desc'),
                                            textAlign: TextAlign.center,
                                            style: textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    child: Column(
                                      children: filtered.asMap().entries.map((
                                        entry,
                                      ) {
                                        final isLast =
                                            entry.key == filtered.length - 1;
                                        final item = entry.value;

                                        return DefaultCard(
                                          backgroundColor: item.isRead
                                              ? AppColors.offWhite
                                              : AppColors.pureWhite,
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            14,
                                            14,
                                            14,
                                          ),
                                          margin: EdgeInsets.only(
                                            bottom: isLast ? 0 : 12,
                                          ),
                                          onTap: () =>
                                              _handleNotificationTap(item),
                                          child: CardTile(
                                            leading: Container(
                                              width: 44,
                                              height: 44,
                                              decoration: BoxDecoration(
                                                color: item
                                                    .category
                                                    .badgeBackground,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              child: Icon(
                                                item.category.icon,
                                                color:
                                                    item.category.accentColor,
                                                size: 22,
                                              ),
                                            ),
                                            title: item.title,
                                            subtitle: item.message,
                                            trailing: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                InkWell(
                                                  onTap: () =>
                                                      _deleteSingleNotification(
                                                        item,
                                                      ),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(2),
                                                    child: Icon(
                                                      Icons.close_rounded,
                                                      size: 18,
                                                      color:
                                                          AppColors.mutedText,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    if (!item.isRead) ...[
                                                      Container(
                                                        width: 8,
                                                        height: 8,
                                                        decoration:
                                                            const BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,
                                                              color: AppColors
                                                                  .sageGreen,
                                                            ),
                                                      ),
                                                      const SizedBox(width: 5),
                                                    ],
                                                    Text(
                                                      item.formattedTime,
                                                      style:
                                                          textTheme.labelSmall,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill({
    required String label,
    required NotificationCategory? category,
  }) {
    final isSelected = _selectedCategory == category;

    return Pill(
      label: label,
      backgroundColor: isSelected ? AppColors.forestGreen : AppColors.pureWhite,
      foregroundColor: isSelected ? AppColors.pureWhite : AppColors.forestGreen,
      borderColor: isSelected
          ? AppColors.forestGreen
          : AppColors.forestGreen.withValues(alpha: 0.25),
      borderRadius: 18,
      fontSize: 13,
      animate: true,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
      onTap: () => setState(() => _selectedCategory = category),
    );
  }
}
