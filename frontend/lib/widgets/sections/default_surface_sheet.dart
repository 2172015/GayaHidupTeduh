/// Komponen lembar permukaan bawah menyatu (*surface sheet*) untuk memisahkan
/// zona header/aksi di atas dengan zona daftar/detail di bawah.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Permukaan penuh dengan sudut atas membulat yang dapat digunakan langsung
/// maupun di-extend oleh komponen spesifik modul.
///
/// Mendukung dua cara penggunaan:
/// 1. **Langsung di screen:** `DefaultSurfaceSheet(child: ...)`
/// 2. **Di-extend per modul:** `class DiaryListSheet extends DefaultSurfaceSheet`
///    dengan meng-override [buildSheetBody].
class DefaultSurfaceSheet extends StatelessWidget {
  /// Konten di dalam permukaan (opsional jika subclass meng-override [buildSheetBody]).
  final Widget? child;

  /// Warna latar permukaan (default [AppColors.pureWhite]).
  final Color backgroundColor;

  /// Radius sudut membulat di sisi kiri atas dan kanan atas (default `28`).
  final double topRadius;

  /// Padding dalam permukaan (default atas `24`, bawah `24`).
  final EdgeInsetsGeometry padding;

  /// Otomatis menambahkan jarak aman *gesture navigation bar* di sisi bawah.
  final bool includeBottomSafeArea;

  /// Menampilkan garis tepi halus di sisi atas permukaan.
  final bool showTopBorder;

  /// Menampilkan bayangan lembut ke arah atas.
  final bool showTopShadow;

  const DefaultSurfaceSheet({
    super.key,
    this.child,
    this.backgroundColor = AppColors.pureWhite,
    this.topRadius = 28,
    this.padding = const EdgeInsets.fromLTRB(0, 24, 0, 24),
    this.includeBottomSafeArea = true,
    this.showTopBorder = true,
    this.showTopShadow = true,
  });

  /// Metode yang dapat di-override oleh subclass untuk menyusun isi sheet.
  @protected
  Widget buildSheetBody(BuildContext context) {
    return child ?? const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = includeBottomSafeArea
        ? MediaQuery.paddingOf(context).bottom
        : 0.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(topRadius)),
        border: showTopBorder
            ? Border(
                top: BorderSide(
                  color: AppColors.forestGreen.withValues(alpha: 0.10),
                ),
              )
            : null,
        boxShadow: showTopShadow
            ? [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ]
            : null,
      ),
      padding: padding.add(EdgeInsets.only(bottom: bottomInset)),
      child: buildSheetBody(context),
    );
  }
}

/// Varian sliver dari [DefaultSurfaceSheet] untuk digunakan sebagai elemen terakhir
/// di dalam [CustomScrollView] agar lembar permukaan selalu menutup penuh hingga
/// dasar layar meskipun daftar item di dalamnya masih sedikit.
class DefaultSliverSurfaceSheet extends StatelessWidget {
  /// Sheet yang akan dirender mengisi sisa tinggi layar.
  final DefaultSurfaceSheet sheet;

  const DefaultSliverSurfaceSheet({super.key, required this.sheet});

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(hasScrollBody: false, child: sheet);
  }
}
