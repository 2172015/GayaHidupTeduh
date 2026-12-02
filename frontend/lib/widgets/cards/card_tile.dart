/// Komponen tata letak baris informasi (ikon + judul/subjudul + trailing) untuk ditempatkan di dalam kartu.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_theme.dart';

/// Menyusun [leading], teks ([title], [subtitle], [body]), dan [trailing]
/// dengan gaya tipografi standar aplikasi.
class CardTile extends StatelessWidget {
  final Widget? leading;
  final String? title;
  final String? subtitle;
  final String? body;
  final Widget? trailing;

  const CardTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.body,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasText = title != null || subtitle != null || body != null;

    final Widget? textColumn = hasText
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: textTheme.titleMedium ?? AppTextTheme.cardTitle(),
                ),
              if (subtitle != null) ...[
                if (title != null) const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: textTheme.bodySmall ?? AppTextTheme.cardSubtitle(),
                ),
              ],
              if (body != null) ...[
                if (title != null || subtitle != null)
                  const SizedBox(height: 6),
                Text(
                  body!,
                  style:
                      textTheme.bodyMedium ??
                      const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: AppColors.bodyText,
                      ),
                ),
              ],
            ],
          )
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 14)],
        if (textColumn != null) Expanded(child: textColumn),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}
