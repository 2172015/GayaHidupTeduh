/// Widget umum (*common*) pemilihan jenis kelamin berbentuk choice chip 2 baris.
library;

import 'package:flutter/material.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../models/user/user_gender.dart';

/// Kelompok pilihan [UserGender] berbentuk choice chip 2 baris tanpa kotak pembungkus:
/// - Baris 1: [UserGender.male] dan [UserGender.female]
/// - Baris 2: [UserGender.preferNotToSay]
class GenderRadioGroup extends StatelessWidget {
  final UserGender value;
  final ValueChanged<UserGender> onChanged;
  final bool enabled;
  final double borderRadius;

  const GenderRadioGroup({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.borderRadius = 16.0,
  });

  Widget _buildChip({
    required BuildContext context,
    required UserGender gender,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final isSelected = gender == value;

    return Material(
      color: isSelected ? AppColors.forestGreen : AppColors.pureWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(
          color: isSelected
              ? AppColors.forestGreen
              : AppColors.forestGreen.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? () => onChanged(gender) : null,
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                context.tr(gender.labelKey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 13.5,
                  color: isSelected
                      ? AppColors.pureWhite
                      : AppColors.forestGreen,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildChip(context: context, gender: UserGender.male),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildChip(context: context, gender: UserGender.female),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildChip(context: context, gender: UserGender.preferNotToSay),
      ],
    );
  }
}
