/// Komponen blok sorotan dengan garis aksen vertikal di sisi kiri.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Membungkus konten teks atau ringkasan dengan garis aksen vertikal (`3.5px`)
/// di sisi kiri, dapat digunakan di dalam kartu maupun section datar.
class EditorialHighlight extends StatelessWidget {
  /// Konten utama di sebelah kanan garis aksen.
  final Widget child;

  /// Warna garis aksen vertikal (default [AppColors.lightForestGreen]).
  final Color accentColor;

  /// Ketebalan garis aksen vertikal (default `3.5`).
  final double barWidth;

  /// Jarak antara garis aksen dan [child] (default `12`).
  final double spacing;

  const EditorialHighlight({
    super.key,
    required this.child,
    this.accentColor = AppColors.lightForestGreen,
    this.barWidth = 3.5,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: barWidth,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(width: spacing),
          Expanded(child: child),
        ],
      ),
    );
  }
}
