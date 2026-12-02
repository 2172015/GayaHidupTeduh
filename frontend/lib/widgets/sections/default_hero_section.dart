/// Komponen section kepala halaman (*hero header*) yang dapat digunakan langsung
/// maupun di-extend oleh halaman detail seperti Beranda, Diary Detail, dan Counselor Profile.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Item metadata ringkas berupa pasangan ikon dan teks (contoh: tanggal, durasi, lokasi).
class TeduhMetaItem {
  /// Ikon kecil di sebelah kiri teks.
  final IconData icon;

  /// Teks keterangan metadata.
  final String label;

  const TeduhMetaItem({required this.icon, required this.label});
}

/// Bagian atas layar (*top section*) yang menyatukan [leading], [title], [subtitle],
/// [metadataItems], [statusPills], [trailingAction], dan [extraContent] dengan
/// perataan yang dapat diatur melalui [crossAxisAlignment].
class DefaultHeroSection extends StatelessWidget {
  /// Widget kustom opsional di bagian atas/samping judul (misalnya foto profil).
  final Widget? leading;

  /// Judul utama halaman (contoh: `'Pohon Kehidupan'` atau `'Me & My Everyday Story'`).
  final String title;

  /// Gaya tipografi kustom untuk [title] (default `textTheme.headlineMedium`).
  final TextStyle? titleStyle;

  /// Subjudul opsional di bawah [title].
  final String? subtitle;

  /// Daftar metadata ringkas (ikon + teks) di bawah subjudul.
  final List<TeduhMetaItem> metadataItems;

  /// Daftar [Pill] status di bagian bawah section.
  final List<Widget> statusPills;

  /// Tombol aksi bulat opsional di pojok kanan bawah section.
  final Widget? trailingAction;

  /// Konten tambahan opsional di bagian paling bawah.
  final Widget? extraContent;

  /// Callback opsional ketika seluruh area hero section diketuk.
  final VoidCallback? onTap;

  /// Perataan horizontal seluruh elemen di dalam hero section (default rata kiri).
  final CrossAxisAlignment crossAxisAlignment;

  /// Warna latar section (default [AppColors.forestGreen]).
  final Color backgroundColor;

  /// Override warna judul utama.
  final Color? titleColor;

  /// Override warna subjudul.
  final Color? subtitleColor;

  /// Padding dalam section (default `EdgeInsets.fromLTRB(24, 4, 24, 22)`).
  final EdgeInsetsGeometry padding;

  /// Jarak vertikal sebelum [extraContent] (default `20`).
  final double extraContentSpacing;

  /// Menampilkan garis pemisah tipis di sisi bawah section.
  final bool showBottomDivider;

  const DefaultHeroSection({
    super.key,
    this.leading,
    required this.title,
    this.titleStyle,
    this.subtitle,
    this.metadataItems = const [],
    this.statusPills = const [],
    this.trailingAction,
    this.extraContent,
    this.onTap,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.backgroundColor = AppColors.forestGreen,
    this.titleColor,
    this.subtitleColor,
    this.padding = const EdgeInsets.fromLTRB(24, 4, 24, 22),
    this.extraContentSpacing = 20,
    this.showBottomDivider = false,
  });

  /// Metode yang dapat di-override subclass untuk merender area [leading].
  @protected
  Widget? buildLeading(BuildContext context) => leading;

  /// Metode yang dapat di-override subclass untuk merender konten tambahan.
  @protected
  Widget? buildExtraContent(BuildContext context) => extraContent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final resolvedLeading = buildLeading(context);
    final resolvedExtra = buildExtraContent(context);
    final hasBottomRow = statusPills.isNotEmpty || trailingAction != null;

    final isCentered = crossAxisAlignment == CrossAxisAlignment.center;
    final resolvedTextAlign = isCentered ? TextAlign.center : TextAlign.start;
    final resolvedWrapAlignment = isCentered
        ? WrapAlignment.center
        : WrapAlignment.start;

    final isDarkBg =
        backgroundColor == Colors.transparent ||
        backgroundColor.computeLuminance() < 0.35;
    final resolvedTitleColor =
        titleColor ?? (isDarkBg ? AppColors.pureWhite : AppColors.forestGreen);
    final resolvedSubtitleColor =
        subtitleColor ??
        (isDarkBg
            ? AppColors.offWhite.withValues(alpha: 0.88)
            : AppColors.mutedText);
    final resolvedMetaIconColor = isDarkBg
        ? AppColors.sageGreen
        : AppColors.forestGreen.withValues(alpha: 0.72);
    final resolvedMetaTextColor = isDarkBg
        ? AppColors.pureWhite.withValues(alpha: 0.90)
        : AppColors.forestGreen.withValues(alpha: 0.82);

    final baseTitleStyle = titleStyle ?? textTheme.headlineMedium;

    Widget content = Container(
      width: double.infinity,
      color: backgroundColor,
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: crossAxisAlignment,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (resolvedLeading != null) ...[
                  resolvedLeading,
                  const SizedBox(height: 14),
                ],
                Text(
                  title,
                  textAlign: resolvedTextAlign,
                  style: baseTitleStyle?.copyWith(color: resolvedTitleColor),
                ),
                if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    textAlign: resolvedTextAlign,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 1.45,
                      color: resolvedSubtitleColor,
                    ),
                  ),
                ],
                if (metadataItems.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: resolvedWrapAlignment,
                    spacing: 14,
                    runSpacing: 6,
                    children: metadataItems.map((item) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 15,
                            color: resolvedMetaIconColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.label,
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: resolvedMetaTextColor,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
                if (hasBottomRow) ...[
                  SizedBox(height: metadataItems.isNotEmpty ? 12 : 16),
                  if (trailingAction != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Wrap(
                            alignment: resolvedWrapAlignment,
                            spacing: 8,
                            runSpacing: 6,
                            children: statusPills,
                          ),
                        ),
                        const SizedBox(width: 12),
                        trailingAction!,
                      ],
                    )
                  else
                    Wrap(
                      alignment: resolvedWrapAlignment,
                      spacing: 8,
                      runSpacing: 6,
                      children: statusPills,
                    ),
                ],
                if (resolvedExtra != null) ...[
                  SizedBox(height: extraContentSpacing),
                  resolvedExtra,
                ],
              ],
            ),
          ),
          if (showBottomDivider)
            Divider(
              height: 1,
              thickness: 1,
              color: isDarkBg
                  ? AppColors.pureWhite.withValues(alpha: 0.14)
                  : AppColors.forestGreen.withValues(alpha: 0.12),
            ),
        ],
      ),
    );

    if (onTap != null) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}
