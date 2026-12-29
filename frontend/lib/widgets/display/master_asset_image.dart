/// Penampil gambar serbaguna untuk aset master (mendukung URL Supabase Storage & asset lokal).
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class MasterAssetImage extends StatelessWidget {
  final String? source;
  final double size;
  final double borderRadius;
  final BoxFit fit;
  final Alignment alignment;
  final IconData fallbackIcon;
  final Color? fallbackBackgroundColor;
  final Color? fallbackIconColor;

  const MasterAssetImage({
    super.key,
    required this.source,
    this.size = 44,
    this.borderRadius = 10,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fallbackIcon = Icons.image_outlined,
    this.fallbackBackgroundColor,
    this.fallbackIconColor,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = source?.trim() ?? '';
    final isNetwork =
        trimmed.startsWith('http://') || trimmed.startsWith('https://');

    Widget fallback() => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:
            fallbackBackgroundColor ??
            AppColors.softMint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        fallbackIcon,
        size: size * 0.5,
        color: fallbackIconColor ?? AppColors.forestGreen,
      ),
    );

    if (trimmed.isEmpty) return fallback();

    final imageWidget = isNetwork
        ? Image.network(
            trimmed,
            fit: fit,
            alignment: alignment,
            loadingBuilder: (_, child, progress) {
              if (progress == null) return child;
              return Center(
                child: SizedBox(
                  width: (size * 0.28).clamp(16.0, 28.0),
                  height: (size * 0.28).clamp(16.0, 28.0),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: fallbackIconColor ?? AppColors.forestGreen,
                  ),
                ),
              );
            },
            errorBuilder: (_, _, _) => fallback(),
          )
        : Image.asset(
            trimmed,
            fit: fit,
            alignment: alignment,
            errorBuilder: (_, _, _) => fallback(),
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: size, height: size, child: imageWidget),
    );
  }
}
