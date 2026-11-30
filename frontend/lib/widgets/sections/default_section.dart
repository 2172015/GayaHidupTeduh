/// Komponen section datar (*cardless*) yang dapat digunakan langsung
/// maupun di-extend untuk membungkus bagian konten berteks panjang.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Bagian tata letak standar selebar layar (*full-width*) untuk **Gaya Hidup Teduh**.
///
/// Menggunakan tipografi dari `Theme.of(context).textTheme.titleLarge` sebagai
/// gaya default judul section agar konsisten di seluruh aplikasi.
class DefaultSection extends StatelessWidget {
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

  /// Otomatis menambahkan padding bawah sebesar *gesture navigation bar* sistem
  /// (aktifkan jika ini adalah section terakhir pada layar tanpa bottom bar).
  final bool includeBottomSafeArea;

  const DefaultSection({
    super.key,
    this.title,
    this.titleStyle,
    this.titleMaxLines,
    this.trailing,
    this.child,
    this.onTap,
    this.isEnabled = true,
    this.backgroundColor,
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

    Widget sectionInner = Padding(
      padding: padding.add(EdgeInsets.only(bottom: bottomInset)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null || trailing != null) ...[
            Row(
              children: [
                if (title != null)
                  Expanded(
                    child: Text(
                      title!,
                      maxLines: titleMaxLines,
                      overflow: titleMaxLines != null
                          ? TextOverflow.ellipsis
                          : null,
                      style: titleStyle ?? textTheme.titleLarge,
                    ),
                  ),
                ?trailing,
              ],
            ),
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
  /// Section yang akan dirender mengisi sisa tinggi layar.
  final DefaultSection section;

  const TeduhSliverSection({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(hasScrollBody: false, child: section);
  }
}
