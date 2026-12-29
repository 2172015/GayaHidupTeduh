/// Latar belakang hero dan judul header yang memudar saat halaman profil konselor di-scroll.
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';

class CounselorAccountHeroBackdrop extends StatelessWidget {
  final double topInset;
  final double lockProgress;
  final double headerTitleOpacity;

  const CounselorAccountHeroBackdrop({
    super.key,
    required this.topInset,
    required this.lockProgress,
    required this.headerTitleOpacity,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/background/tree_bg2.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (_, _, _) =>
              const ColoredBox(color: AppColors.forestGreen),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.55, 1.0],
              colors: [
                AppColors.forestGreen.withValues(alpha: 0.72),
                AppColors.forestGreen.withValues(alpha: 0.45),
                AppColors.forestGreen.withValues(
                  alpha: 0.35 + (0.45 * lockProgress),
                ),
              ],
            ),
          ),
        ),
        if (headerTitleOpacity > 0.02)
          Positioned(
            top: topInset + 10,
            left: 24,
            right: 24,
            height: 44,
            child: IgnorePointer(
              ignoring: headerTitleOpacity < 0.2,
              child: Opacity(
                opacity: headerTitleOpacity,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    context.tr('konselor_profil_judul'),
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.pureWhite,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
