/// Komponen section kepala halaman (*hero header*) yang dapat digunakan langsung
/// maupun di-extend oleh halaman detail seperti Diary Detail dan Counselor Profile.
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

/// Bagian atas layar (*top section*) di bawah [TeduhScrollHeader] yang menyatukan:
/// - Slot [leading] opsional (misalnya avatar konselor pada halaman profil konselor).
/// - [title] dan [subtitle].
/// - Baris [metadataItems] (ikon + teks ringkas).
/// - Baris bawah berisi [statusPills] di kiri dan tombol aksi bulat [trailingAction]
///   di pojok kanan bawah.
/// - Slot [extraContent] opsional di bagian paling bawah (misalnya tombol aksi penuh).
class DefaultHeroSection extends StatelessWidget {
  /// Widget kustom opsional di bagian atas/samping judul (misalnya foto profil).
  final Widget? leading;

  /// Judul utama halaman (contoh: `'Day #30'` atau `'Me & My Everyday Story'`).
  final String title;

  /// Gaya tipografi kustom untuk [title] (default `textTheme.headlineMedium`).
  final TextStyle? titleStyle;

  /// Subjudul opsional di bawah [title] (contoh: judul diary atau deskripsi singkat).
  final String? subtitle;

  /// Daftar metadata ringkas (ikon + teks) di bawah subjudul.
  final List<TeduhMetaItem> metadataItems;

  /// Daftar *pill* status di bagian kiri bawah section.
  final List<Widget> statusPills;

  /// Tombol aksi bulat opsional di pojok kanan bawah section (misalnya tombol hapus).
  final Widget? trailingAction;

  /// Konten tambahan opsional di bagian paling bawah (untuk tombol atau subclass).
  final Widget? extraContent;

  /// Warna latar section (default [AppColors.forestGreen]).
  final Color backgroundColor;

  /// Override warna judul utama (default otomatis menyesuaikan kecerahan [backgroundColor]).
  final Color? titleColor;

  /// Override warna subjudul (default otomatis menyesuaikan kecerahan [backgroundColor]).
  final Color? subtitleColor;

  /// Padding dalam section (default `EdgeInsets.fromLTRB(24, 4, 24, 22)`).
  final EdgeInsetsGeometry padding;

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
    this.backgroundColor = AppColors.forestGreen,
    this.titleColor,
    this.subtitleColor,
    this.padding = const EdgeInsets.fromLTRB(24, 4, 24, 22),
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

    final isDarkBg = backgroundColor.computeLuminance() < 0.35;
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

    return Container(
      width: double.infinity,
      color: backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (resolvedLeading != null) ...[
                  resolvedLeading,
                  const SizedBox(height: 14),
                ],
                Text(
                  title,
                  style: baseTitleStyle?.copyWith(color: resolvedTitleColor),
                ),
                if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 1.45,
                      color: resolvedSubtitleColor,
                    ),
                  ),
                ],
                if (metadataItems.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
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
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: statusPills,
                        ),
                      ),
                      if (trailingAction != null) ...[
                        const SizedBox(width: 12),
                        trailingAction!,
                      ],
                    ],
                  ),
                ],
                if (resolvedExtra != null) ...[
                  const SizedBox(height: 18),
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
  }
}

/// *Pill* status ringkas standar untuk digunakan di dalam [DefaultHeroSection.statusPills].
class TeduhStatusPill extends StatelessWidget {
  /// Teks label di dalam *pill*.
  final String label;

  /// Warna latar *pill* (default [AppColors.sand]).
  final Color backgroundColor;

  /// Warna teks dan ikon di dalam *pill* (default [AppColors.bodyText]).
  final Color foregroundColor;

  /// Ikon kecil opsional di depan [label].
  final IconData? icon;

  const TeduhStatusPill({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.sand,
    this.foregroundColor = AppColors.bodyText,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.5, color: foregroundColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
