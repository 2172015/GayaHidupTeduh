/// Halaman pengaturan notifikasi, privasi, dan bahasa aplikasi.
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/common/app_settings.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';

class SettingsScreen extends StatefulWidget {
  final String userId;
  final ProfileService profileService;

  const SettingsScreen({
    super.key,
    required this.userId,
    required this.profileService,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const double _collapseDistance = 120.0;

  final ScrollController _scrollController = ScrollController();
  AppSettings _settings = const AppSettings();
  double _scrollProgress = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadSettings();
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

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final loaded = await widget.profileService.getSettings(widget.userId);
      if (!mounted) return;
      setState(() {
        _settings = loaded;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('SettingsScreen load error: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings(AppSettings updated) async {
    final previous = _settings;
    setState(() => _settings = updated);
    try {
      await widget.profileService.updateSettings(
        userId: widget.userId,
        settings: updated,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _settings = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('pengaturan_galat_simpan')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return TeduhScaffold(
      backgroundColor: AppColors.forestGreen,
      useGradient: false,
      safeAreaTop: false,
      body: Column(
        children: [
          TeduhScrollHeader(
            title: context.tr('pengaturan_judul'),
            scrollProgress: _scrollProgress,
            showBackButton: true,
            initialBackgroundColor: AppColors.forestGreen,
            scrolledBackgroundColor: AppColors.forestGreen,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return CustomScrollView(
                  controller: _scrollController,
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: ColoredBox(
                        color: AppColors.forestGreen,
                        child: TeduhScrollFadeSection(
                          scrollProgress: _scrollProgress,
                          child: DefaultHeroSection(
                            backgroundColor: AppColors.forestGreen,
                            title: context.tr('pengaturan_judul'),
                            titleStyle: textTheme.displaySmall,
                            subtitle: context.tr('pengaturan_subjudul'),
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
                            top: 4,
                            bottom: 28 + bottomInset,
                          ),
                          child: _isLoading
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 64),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.forestGreen,
                                    ),
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Section 1: Notifikasi
                                    DefaultSection(
                                      title: context.tr(
                                        'pengaturan_bagian_notif',
                                      ),
                                      titleStyle: textTheme.titleLarge,
                                      padding: const EdgeInsets.fromLTRB(
                                        24,
                                        20,
                                        24,
                                        20,
                                      ),
                                      headerSpacing: 14,
                                      showBottomDivider: true,
                                      child: DefaultCard(
                                        backgroundColor: AppColors.pureWhite,
                                        padding: const EdgeInsets.all(18),
                                        child: Column(
                                          children: [
                                            _buildSwitchTile(
                                              textTheme: textTheme,
                                              title: context.tr(
                                                'pengaturan_notif_mail',
                                              ),
                                              subtitle: context.tr(
                                                'pengaturan_notif_mail_sub',
                                              ),
                                              value: _settings
                                                  .chatNotificationsEnabled,
                                              onChanged: (val) => _saveSettings(
                                                _settings.copyWith(
                                                  chatNotificationsEnabled: val,
                                                ),
                                              ),
                                            ),
                                            Divider(
                                              height: 18,
                                              color: AppColors.forestGreen
                                                  .withValues(alpha: 0.14),
                                            ),
                                            _buildSwitchTile(
                                              textTheme: textTheme,
                                              title: context.tr(
                                                'pengaturan_notif_pengingat',
                                              ),
                                              subtitle: context.tr(
                                                'pengaturan_notif_pengingat_sub',
                                              ),
                                              value: _settings
                                                  .reminderNotificationsEnabled,
                                              onChanged: (val) => _saveSettings(
                                                _settings.copyWith(
                                                  reminderNotificationsEnabled:
                                                      val,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    // Section 2: Email & Privasi
                                    DefaultSection(
                                      title: context.tr(
                                        'pengaturan_bagian_privasi',
                                      ),
                                      titleStyle: textTheme.titleLarge,
                                      padding: const EdgeInsets.fromLTRB(
                                        24,
                                        20,
                                        24,
                                        20,
                                      ),
                                      headerSpacing: 14,
                                      showBottomDivider: true,
                                      child: DefaultCard(
                                        backgroundColor: AppColors.pureWhite,
                                        padding: const EdgeInsets.all(18),
                                        child: Column(
                                          children: [
                                            _buildSwitchTile(
                                              textTheme: textTheme,
                                              title: context.tr(
                                                'pengaturan_email_promo',
                                              ),
                                              subtitle: context.tr(
                                                'pengaturan_email_promo_sub',
                                              ),
                                              value:
                                                  _settings.promoEmailsEnabled,
                                              onChanged: (val) => _saveSettings(
                                                _settings.copyWith(
                                                  promoEmailsEnabled: val,
                                                ),
                                              ),
                                            ),
                                            Divider(
                                              height: 18,
                                              color: AppColors.forestGreen
                                                  .withValues(alpha: 0.14),
                                            ),
                                            _buildSwitchTile(
                                              textTheme: textTheme,
                                              title: context.tr(
                                                'pengaturan_tampil_email',
                                              ),
                                              subtitle: context.tr(
                                                'pengaturan_tampil_email_sub',
                                              ),
                                              value: _settings
                                                  .showEmailToCounselor,
                                              onChanged: (val) => _saveSettings(
                                                _settings.copyWith(
                                                  showEmailToCounselor: val,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    // Section 3: Bahasa Aplikasi
                                    DefaultSection(
                                      title: context.tr(
                                        'pengaturan_bagian_bahasa',
                                      ),
                                      titleStyle: textTheme.titleLarge,
                                      padding: const EdgeInsets.fromLTRB(
                                        24,
                                        20,
                                        24,
                                        12,
                                      ),
                                      headerSpacing: 14,
                                      child: DefaultCard(
                                        backgroundColor: AppColors.pureWhite,
                                        padding: const EdgeInsets.all(18),
                                        child: Column(
                                          children: AppLanguage.values.asMap().entries.map((
                                            entry,
                                          ) {
                                            final isLast =
                                                entry.key ==
                                                AppLanguage.values.length - 1;
                                            final lang = entry.value;
                                            final isSelected =
                                                _settings.language == lang;

                                            return Column(
                                              children: [
                                                InkWell(
                                                  onTap: () => _saveSettings(
                                                    _settings.copyWith(
                                                      language: lang,
                                                    ),
                                                  ),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 6,
                                                        ),
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                lang.localizedLabel(
                                                                  context,
                                                                ),
                                                                style: textTheme
                                                                    .bodyMedium
                                                                    ?.copyWith(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                              ),
                                                              const SizedBox(
                                                                height: 2,
                                                              ),
                                                              Text(
                                                                lang.localizedSubtitle(
                                                                  context,
                                                                ),
                                                                style: textTheme
                                                                    .labelSmall,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        Icon(
                                                          isSelected
                                                              ? Icons
                                                                    .radio_button_checked_rounded
                                                              : Icons
                                                                    .radio_button_off_rounded,
                                                          color: isSelected
                                                              ? AppColors
                                                                    .forestGreen
                                                              : const Color(
                                                                  0xFFBDBDBD,
                                                                ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                if (!isLast)
                                                  Divider(
                                                    height: 16,
                                                    color: AppColors.forestGreen
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                  ),
                                              ],
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required TextTheme textTheme,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.labelSmall?.copyWith(height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Switch(
          value: value,
          activeTrackColor: AppColors.forestGreen,
          activeThumbColor: AppColors.pureWhite,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
