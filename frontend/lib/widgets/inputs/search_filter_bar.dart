/// Komponen bilah pencarian dan tombol filter umum lintas layar.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Tombol filter standar berbentuk kapsul membulat yang dapat dipakai mandiri
/// maupun terintegrasi di dalam [SearchFilterBar].
class FilterButton extends StatelessWidget {
  /// Aksi saat tombol filter diketuk.
  final VoidCallback onPressed;

  /// Menandakan apakah filter sedang aktif dipilih.
  final bool isActive;

  /// Label teks opsional di sebelah ikon filter.
  final String? label;

  /// Ikon tombol filter (default [Icons.tune_rounded]).
  final IconData icon;

  /// Keterangan aksesibilitas tombol.
  final String tooltip;

  /// Sesuaikan kontras warna ketika diletakkan di atas latar gelap ([AppColors.forestGreen]).
  final bool darkSurface;

  const FilterButton({
    super.key,
    required this.onPressed,
    this.isActive = false,
    this.label,
    this.icon = Icons.tune_rounded,
    this.tooltip = 'Filter',
    this.darkSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasLabel = label != null && label!.trim().isNotEmpty;

    final Color bgColor;
    final Color fgColor;
    final Color borderColor;

    if (darkSurface) {
      bgColor = isActive
          ? AppColors.sageGreen
          : AppColors.pureWhite.withValues(alpha: 0.14);
      fgColor = isActive ? AppColors.forestGreen : AppColors.pureWhite;
      borderColor = isActive
          ? AppColors.sageGreen
          : AppColors.pureWhite.withValues(alpha: 0.24);
    } else {
      bgColor = isActive ? AppColors.forestGreen : AppColors.pureWhite;
      fgColor = isActive ? AppColors.pureWhite : AppColors.forestGreen;
      borderColor = isActive
          ? AppColors.forestGreen
          : AppColors.forestGreen.withValues(alpha: 0.25);
    }

    if (!hasLabel) {
      return Tooltip(
        message: tooltip,
        child: Material(
          color: bgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 46,
              height: 46,
              child: Icon(icon, size: 20, color: fgColor),
            ),
          ),
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: fgColor,
        backgroundColor: bgColor,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(
        label!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: fgColor,
        ),
      ),
    );
  }
}

/// Bilah pencarian teks dengan tombol hapus otomatis serta opsi [FilterButton]
/// atau widget pendamping di sisi kanan.
class SearchFilterBar extends StatelessWidget {
  /// Controller input teks pencarian.
  final TextEditingController? controller;

  /// Nilai teks pencarian aktif (digunakan untuk menampilkan tombol hapus).
  final String query;

  /// Teks petunjuk di dalam kolom pencarian.
  final String hintText;

  /// Callback saat teks pencarian berubah.
  final ValueChanged<String>? onChanged;

  /// Callback saat tombol hapus pencarian diketuk.
  final VoidCallback? onClear;

  /// Menampilkan [FilterButton] bawaan di sisi kanan kolom pencarian.
  final bool withFilterButton;

  /// Aksi saat [FilterButton] diketuk (wajib diisi jika [withFilterButton] bernilai `true`).
  final VoidCallback? onFilterPressed;

  /// Menandakan apakah status filter sedang aktif.
  final bool isFilterActive;

  /// Label teks opsional pada [FilterButton].
  final String? filterLabel;

  /// Ikon untuk [FilterButton].
  final IconData filterIcon;

  /// Widget pendamping kustom di sisi kanan (menggantikan [FilterButton] jika diisi).
  final Widget? trailing;

  /// Sesuaikan skema warna untuk permukaan gelap ([AppColors.forestGreen]).
  final bool darkSurface;

  /// Padding luar opsional di sekeliling bilah pencarian.
  final EdgeInsetsGeometry? padding;

  const SearchFilterBar({
    super.key,
    this.controller,
    this.query = '',
    this.hintText = 'Cari...',
    this.onChanged,
    this.onClear,
    this.withFilterButton = false,
    this.onFilterPressed,
    this.isFilterActive = false,
    this.filterLabel,
    this.filterIcon = Icons.tune_rounded,
    this.trailing,
    this.darkSurface = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fillColor = darkSurface ? AppColors.warmIvory : AppColors.pureWhite;

    Widget bar = Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: textTheme.bodyMedium?.copyWith(
                color: AppColors.mutedText,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.forestGreen,
                size: 20,
              ),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.mutedText,
                        size: 18,
                      ),
                      onPressed: () {
                        controller?.clear();
                        if (onClear != null) {
                          onClear!();
                        } else {
                          onChanged?.call('');
                        }
                      },
                    )
                  : null,
              filled: true,
              fillColor: fillColor,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: darkSurface
                    ? BorderSide.none
                    : BorderSide(
                        color: AppColors.forestGreen.withValues(alpha: 0.25),
                      ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: darkSurface
                    ? BorderSide.none
                    : BorderSide(
                        color: AppColors.forestGreen.withValues(alpha: 0.25),
                      ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(
                  color: darkSurface
                      ? AppColors.sageGreen
                      : AppColors.forestGreen,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 10),
          trailing!,
        ] else if (withFilterButton && onFilterPressed != null) ...[
          const SizedBox(width: 10),
          FilterButton(
            onPressed: onFilterPressed!,
            isActive: isFilterActive,
            label: filterLabel,
            icon: filterIcon,
            darkSurface: darkSurface,
          ),
        ],
      ],
    );

    if (padding != null) {
      bar = Padding(padding: padding!, child: bar);
    }

    return bar;
  }
}
