/// Komponen section datar (*cardless*) yang dapat digunakan langsung
/// maupun di-extend untuk membungkus bagian konten berteks panjang.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Bagian tata letak standar selebar layar (*full-width*) untuk **Gaya Hidup Teduh**.
class DefaultSection extends StatelessWidget {
  /// Widget pendamping opsional di sebelah kiri [title] (misalnya lencana ikon bulat).
  final Widget? leading;

  /// Judul opsional di bagian atas section.
  final String? title;

  /// Gaya teks kustom untuk [title] (default mengikuti `textTheme.titleLarge`).
  final TextStyle? titleStyle;

  /// Batas maksimal baris untuk [title] (jika diisi, otomatis memotong dengan `...`).
  final int? titleMaxLines;

  /// Widget aksi di sisi kanan sejajar dengan [title].
  final Widget? trailing;

  /// Konten utama section (opsional jika kelas turunan meng-override [buildSectionBody]).
  final Widget? child;

  /// Callback opsional ketika seluruh area section diketuk.
  final VoidCallback? onTap;

  /// Menentukan apakah section dapat diinteraksikan saat [onTap] diisi.
  final bool isEnabled;

  /// Warna latar section (default transparan mengikuti latar induk).
  final Color? backgroundColor;

  /// Padding khusus untuk baris judul ([leading], [title], [trailing]).
  /// Jika diisi, [padding] hanya diterapkan pada area konten ([child]) sehingga
  /// konten gulir horizontal dapat membentang penuh selebar layar.
  final EdgeInsetsGeometry? headerPadding;

  /// Padding dalam section (default horizontal `24`, vertikal `18`).
  final EdgeInsetsGeometry padding;

  /// Jika diisi, menampilkan garis aksen vertikal (`3.5px`) di sisi kiri konten.
  final Color? accentColor;

  /// Menampilkan garis pemisah tipis di sisi atas section.
  final bool showTopDivider;

  /// Menampilkan garis pemisah tipis di sisi bawah section.
  final bool showBottomDivider;

  /// Jarak horizontal kiri-kanan untuk garis pemisah (`0` untuk lebar penuh layar).
  final double dividerHorizontalPadding;

  /// Jarak vertikal antara baris judul section dengan kontennya.
  final double headerSpacing;

  /// Otomatis menambahkan padding bawah sebesar *gesture navigation bar* sistem.
  final bool includeBottomSafeArea;

  const DefaultSection({
    super.key,
    this.leading,
    this.title,
    this.titleStyle,
    this.titleMaxLines,
    this.trailing,
    this.child,
    this.onTap,
    this.isEnabled = true,
    this.backgroundColor,
    this.headerPadding,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
    this.accentColor,
    this.showTopDivider = false,
    this.showBottomDivider = false,
    this.dividerHorizontalPadding = 0,
    this.headerSpacing = 10,
    this.includeBottomSafeArea = false,
  });

  /// Metode yang dapat di-override oleh subclass untuk menyusun isi section.
  @protected
  Widget buildSectionBody(BuildContext context) {
    return child ?? const SizedBox.shrink();
  }

  Widget _buildHairlineDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: dividerHorizontalPadding),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.forestGreen.withValues(alpha: 0.12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = includeBottomSafeArea
        ? MediaQuery.paddingOf(context).bottom
        : 0.0;
    final bodyWidget = buildSectionBody(context);
    final hasHeader = leading != null || title != null || trailing != null;

    final content = accentColor == null
        ? bodyWidget
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3.5,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: bodyWidget),
              ],
            ),
          );

    Widget? headerRow;
    if (hasHeader) {
      headerRow = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[
            leading!,
            if (title != null || trailing != null) const SizedBox(width: 12),
          ],
          if (title != null)
            Expanded(
              child: Text(
                title!,
                maxLines: titleMaxLines,
                overflow: titleMaxLines != null ? TextOverflow.ellipsis : null,
                style: titleStyle ?? textTheme.titleLarge,
              ),
            )
          else if (leading != null && trailing != null)
            const Spacer(),
          ?trailing,
        ],
      );
    }

    Widget sectionInner = headerPadding != null
        ? Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (headerRow != null) ...[
                  Padding(padding: headerPadding!, child: headerRow),
                  SizedBox(height: headerSpacing),
                ],
                Padding(padding: padding, child: content),
              ],
            ),
          )
        : Padding(
            padding: padding.add(EdgeInsets.only(bottom: bottomInset)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (headerRow != null) ...[
                  headerRow,
                  SizedBox(height: headerSpacing),
                ],
                content,
              ],
            ),
          );

    if (onTap != null) {
      sectionInner = InkWell(
        onTap: isEnabled ? onTap : null,
        splashColor: AppColors.sageGreen.withValues(alpha: 0.18),
        highlightColor: AppColors.sageGreen.withValues(alpha: 0.08),
        child: sectionInner,
      );
    }

    return Material(
      color: backgroundColor ?? Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showTopDivider) _buildHairlineDivider(),
          sectionInner,
          if (showBottomDivider) _buildHairlineDivider(),
        ],
      ),
    );
  }
}

/// Pembungkus sliver untuk menjadikan sebuah [DefaultSection] (atau turunannya)
/// sebagai section terakhir di dalam [CustomScrollView] yang selalu memanjang
/// penuh hingga dasar layar meskipun kontennya pendek.
class TeduhSliverSection extends StatelessWidget {
  final DefaultSection section;

  const TeduhSliverSection({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(hasScrollBody: false, child: section);
  }
}
