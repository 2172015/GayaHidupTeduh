/// Kartu dengan tombol aksi [ElevatedButton] di bagian bawah konten.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'default_card.dart';

/// Membungkus [child] di dalam [DefaultCard] dan menambahkan tombol aksi di bawahnya.
class ActionCard extends DefaultCard {
  final String buttonLabel;
  final VoidCallback? onButtonPressed;
  final bool isButtonExpanded;
  final IconData? buttonIcon;

  const ActionCard({
    super.key,
    required this.buttonLabel,
    this.onButtonPressed,
    this.isButtonExpanded = true,
    this.buttonIcon,
    required super.child,
    super.cardImage,
    super.backgroundColor,
    super.border,
    super.padding,
    super.margin,
    super.isActive,
    super.isEnabled,
    super.onTap,
  });

  @override
  Widget buildCardBody(BuildContext context) {
    final baseBody = super.buildCardBody(context);
    final effectiveButtonTap = isEnabled ? onButtonPressed : null;

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: AppColors.sageGreen,
      foregroundColor: AppColors.forestGreen,
      minimumSize: Size(isButtonExpanded ? double.infinity : 110, 44),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    );

    final Widget buttonWidget = buttonIcon != null
        ? ElevatedButton.icon(
            onPressed: effectiveButtonTap,
            style: buttonStyle,
            icon: Icon(buttonIcon, size: 18),
            label: Text(buttonLabel),
          )
        : ElevatedButton(
            onPressed: effectiveButtonTap,
            style: buttonStyle,
            child: Text(buttonLabel),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        baseBody,
        const SizedBox(height: 14),
        isButtonExpanded
            ? buttonWidget
            : Align(alignment: Alignment.centerRight, child: buttonWidget),
      ],
    );
  }
}
