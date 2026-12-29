/// Halaman informasi tentang aplikasi Gaya Hidup Teduh.
library;

import 'package:flutter/material.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/cards/default_card.dart';
import '../../widgets/display/pill.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import '../../widgets/sections/default_hero_section.dart';
import '../../widgets/sections/default_section.dart';

class AboutTeduhScreen extends StatefulWidget {
  const AboutTeduhScreen({super.key});

  @override
  State<AboutTeduhScreen> createState() => _AboutTeduhScreenState();
}

class _AboutTeduhScreenState extends State<AboutTeduhScreen> {
  static const double _collapseDistance = 135.0;

  final ScrollController _scrollController = ScrollController();
  double _scrollProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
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
            title: context.tr('tentang_header'),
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
                            crossAxisAlignment: CrossAxisAlignment.center,
                            leading: Container(
                              width: 80,
                              height: 80,
                              padding: const EdgeInsets.all(14),
                              decoration: const BoxDecoration(
                                color: AppColors.warmIvory,
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                'assets/images/homepage/Streak4-png.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.spa_rounded,
                                  size: 40,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                            ),
                            title: 'Gaya Hidup Teduh',
                            titleStyle: textTheme.displaySmall,
                            subtitle: context.tr('tentang_subjudul'),
                            statusPills: [
                              Pill(
                                label: context.tr(
                                  'tentang_versi',
                                  params: {'version': '1.0.0'},
                                ),
                                backgroundColor: AppColors.sageGreen,
                                foregroundColor: AppColors.forestGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DefaultSection(
                                title: context.tr('tentang_visi_judul'),
                                titleStyle: textTheme.titleLarge,
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  20,
                                  24,
                                  20,
                                ),
                                headerSpacing: 10,
                                showBottomDivider: true,
                                child: Text(
                                  context.tr('tentang_visi_isi'),
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                              DefaultSection(
                                title: context.tr('tentang_pilar_judul'),
                                titleStyle: textTheme.titleLarge,
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  20,
                                  24,
                                  12,
                                ),
                                headerSpacing: 14,
                                child: Column(
                                  children: [
                                    _buildPillarCard(
                                      textTheme: textTheme,
                                      icon: Icons.park_outlined,
                                      title: context.tr(
                                        'tentang_pilar_1_judul',
                                      ),
                                      description: context.tr(
                                        'tentang_pilar_1_desc',
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    _buildPillarCard(
                                      textTheme: textTheme,
                                      icon: Icons.auto_stories_outlined,
                                      title: context.tr(
                                        'tentang_pilar_2_judul',
                                      ),
                                      description: context.tr(
                                        'tentang_pilar_2_desc',
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    _buildPillarCard(
                                      textTheme: textTheme,
                                      icon: Icons.support_agent_rounded,
                                      title: context.tr(
                                        'tentang_pilar_3_judul',
                                      ),
                                      description: context.tr(
                                        'tentang_pilar_3_desc',
                                      ),
                                    ),
                                  ],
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

  Widget _buildPillarCard({
    required TextTheme textTheme,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.softMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.forestGreen, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(fontSize: 15.5),
                ),
                const SizedBox(height: 4),
                Text(description, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
