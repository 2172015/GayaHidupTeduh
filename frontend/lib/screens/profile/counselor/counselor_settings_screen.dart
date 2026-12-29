/// Halaman pengaturan khusus akun konselor (notifikasi sesi/mail, email, & bahasa).
library;

import 'package:flutter/material.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/common/app_settings.dart';
import '../../../services/profile_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';

class CounselorSettingsScreen extends StatefulWidget {
  final String counselorId;
  final ProfileService? profileService;

  const CounselorSettingsScreen({
    super.key,
    this.counselorId = '',
    this.profileService,
  });

  @override
  State<CounselorSettingsScreen> createState() =>
      _CounselorSettingsScreenState();
}

class _CounselorSettingsScreenState extends State<CounselorSettingsScreen> {
  static const double _collapseDistance = 120.0;

  late final ProfileService _profileService;
  final ScrollController _scrollController = ScrollController();

  AppSettings _settings = const AppSettings();
  double _scrollProgress = 0.0;
  bool _isLoading = true;
  bool _hasError = false;

  String get _effectiveCounselorId {
    final authId = SupabaseConfig.client.auth.currentUser?.id;
    if (authId != null && authId.isNotEmpty) return authId;
    return widget.counselorId.trim();
  }

  @override
  void initState() {
    super.initState();
    _profileService = widget.profileService ?? SupabaseProfileService();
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
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final loaded = await _profileService.getSettings(_effectiveCounselorId);
      if (!mounted) return;
      setState(() {
        _settings = loaded;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      debugPrint('CounselorSettingsScreen load error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _saveSettings(AppSettings updated) async {
    final previous = _settings;
    setState(() => _settings = updated);
    try {
      await _profileService.updateSettings(
        userId: _effectiveCounselorId,
        settings: updated,
      );
    } catch (e) {
      debugPrint('CounselorSettingsScreen save error: $e');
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
                            title: context.tr('konselor_pengaturan_judul'),
                            titleStyle: textTheme.displaySmall,
                            subtitle: context.tr(
                              'konselor_pengaturan_subjudul',
                            ),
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
                              : _hasError
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 48,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.cloud_off_rounded,
                                        size: 38,
                                        color: AppColors.forestGreen,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        context.tr(
                                          'konselor_pengaturan_galat_muat',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 12),
                                      OutlinedButton.icon(
                                        onPressed: _loadSettings,
                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                          size: 18,
                                        ),
                                        label: Text(
                                          context.tr('umum_muat_ulang'),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    DefaultSection(
                                      title: context.tr(
                                        'konselor_pengaturan_notif_bagian',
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
                                                'konselor_pengaturan_notif_mail',
                                              ),
                                              subtitle: context.tr(
                                                'konselor_pengaturan_notif_mail_sub',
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
                                                'konselor_pengaturan_notif_sesi',
                                              ),
                                              subtitle: context.tr(
                                                'konselor_pengaturan_notif_sesi_sub',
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

                                    DefaultSection(
                                      title: context.tr(
                                        'konselor_pengaturan_email_bagian',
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
                                        child: _buildSwitchTile(
                                          textTheme: textTheme,
                                          title: context.tr(
                                            'konselor_pengaturan_email_info',
                                          ),
                                          subtitle: context.tr(
                                            'konselor_pengaturan_email_info_sub',
                                          ),
                                          value: _settings.promoEmailsEnabled,
                                          onChanged: (val) => _saveSettings(
                                            _settings.copyWith(
                                              promoEmailsEnabled: val,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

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
                                        child: Material(
                                          color: Colors.transparent,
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
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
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
                                                                  lang.label,
                                                                  style: textTheme
                                                                      .bodyMedium
                                                                      ?.copyWith(
                                                                        fontWeight:
                                                                            FontWeight.w600,
                                                                      ),
                                                                ),
                                                                const SizedBox(
                                                                  height: 2,
                                                                ),
                                                                Text(
                                                                  lang.subtitle,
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
                                                      color: AppColors
                                                          .forestGreen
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
