/// Komponen lencana kapsul (*pill*) standar untuk status, kategori, dan progres.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Lencana kapsul serbaguna yang dapat digunakan di dalam hero section,
/// daftar item, pemilih kategori, maupun indikator tingkat suasana hati.
class Pill extends StatelessWidget {
  /// Teks label di dalam *pill* (opsional jika menggunakan [leading] saja).
  final String? label;

  /// Widget kustom opsional di depan [label] (menggantikan [icon] jika diisi).
  final Widget? leading;

  /// Warna latar *pill* (default [AppColors.sand]).
  final Color backgroundColor;

  /// Warna teks dan ikon di dalam *pill* (default [AppColors.bodyText]).
  final Color foregroundColor;

  /// Warna garis tepi opsional.
  final Color? borderColor;

  /// Ikon kecil opsional di depan [label].
  final IconData? icon;

  /// Ukuran ikon (default `14`).
  final double iconSize;

  /// Radius sudut *pill* (default `14`).
  final double borderRadius;

  /// Tinggi tetap opsional untuk *pill*.
  final double? height;

  /// Jarak dalam (*padding*) *pill*.
  final EdgeInsetsGeometry padding;

  /// Ukuran font label (default `12.5`).
  final double fontSize;

  /// Ketebalan font label (default [FontWeight.w600]).
  final FontWeight fontWeight;

  /// Efek bayangan opsional pada *pill*.
  final List<BoxShadow>? boxShadow;

  /// Jika `true`, isi *pill* dipusatkan (cocok untuk baris *pill* yang di-`Expanded`).
  final bool centerContent;

  /// Jika `true`, menggunakan [AnimatedContainer] saat warna berubah.
  final bool animate;

  /// Callback opsional ketika *pill* diketuk.
  final VoidCallback? onTap;

  const Pill({
    super.key,
    this.label,
    this.leading,
    this.backgroundColor = AppColors.sand,
    this.foregroundColor = AppColors.bodyText,
    this.borderColor,
    this.icon,
    this.iconSize = 14,
    this.borderRadius = 14,
    this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 5.5),
    this.fontSize = 12.5,
    this.fontWeight = FontWeight.w600,
    this.boxShadow,
    this.centerContent = false,
    this.animate = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasLabel = label != null && label!.isNotEmpty;
    final hasLeading = leading != null || icon != null;

    final decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: borderColor != null ? Border.all(color: borderColor!) : null,
      boxShadow: boxShadow,
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[
          leading!,
          if (hasLabel) const SizedBox(width: 6),
        ] else if (icon != null) ...[
          Icon(icon, size: iconSize, color: foregroundColor),
          if (hasLabel) const SizedBox(width: 5),
        ],
        if (hasLabel)
          Flexible(
            child: Text(
              label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: fontWeight,
                color: foregroundColor,
              ),
            ),
          ),
        if (!hasLeading && !hasLabel) const SizedBox.shrink(),
      ],
    );

    Widget pillWidget = animate
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: height,
            alignment: centerContent ? Alignment.center : null,
            padding: padding,
            decoration: decoration,
            child: content,
          )
        : Container(
            height: height,
            alignment: centerContent ? Alignment.center : null,
            padding: padding,
            decoration: decoration,
            child: content,
          );

    if (onTap != null) {
      pillWidget = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: pillWidget,
      );
    }

    return pillWidget;
  }
}
