import 'package:flutter/material.dart';

import '../../core/l10n/locale_controller.dart';
import '../../core/theme/app_colors.dart';

/// Tombol pemilih bahasa ringkas (`ID | EN`) untuk halaman autentikasi.
class LanguageSwitcherChip extends StatelessWidget {
  const LanguageSwitcherChip({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguageMode>(
      valueListenable: LocaleController.instance,
      builder: (context, _, _) {
        final isEn = LocaleController.instance.isEnglish;

        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.pureWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.forestGreen.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _OptionPill(
                label: 'ID',
                selected: !isEn,
                onTap: () =>
                    LocaleController.instance.setLanguage(AppLanguageMode.id),
              ),
              _OptionPill(
                label: 'EN',
                selected: isEn,
                onTap: () =>
                    LocaleController.instance.setLanguage(AppLanguageMode.en),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OptionPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.forestGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.pureWhite : AppColors.forestGreen,
          ),
        ),
      ),
    );
  }
}
