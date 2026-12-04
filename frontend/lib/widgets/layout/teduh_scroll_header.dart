/// Komponen header responsif terhadap scroll (*collapsing title & actions*)
/// yang menyesuaikan kontras ikon dan judul terhadap warna latar header.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

/// Tombol ikon melingkar standar untuk ditempatkan di dalam [TeduhScrollHeader].
class TeduhHeaderCircleButton extends StatelessWidget {
  /// Ikon yang ditampilkan di tengah lingkaran.
  final IconData icon;

  /// Warna ikon.
  final Color iconColor;

  /// Warna latar lingkaran.
  final Color backgroundColor;

  /// Teks tooltip aksesibilitas.
  final String? tooltip;

  /// Aksi saat tombol diketuk.
  final VoidCallback? onPressed;

  /// Ukuran diameter lingkaran (default `38`).
  final double size;

  /// Ukuran ikon (default `20`).
  final double iconSize;

  const TeduhHeaderCircleButton({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    this.tooltip,
    this.onPressed,
    this.size = 38,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: iconColor, size: iconSize),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Bar header bagian atas dengan tinggi konten `56px` (ditambah area *status bar*)
/// yang bertransisi dari [initialBackgroundColor] ke [scrolledBackgroundColor]
/// serta memunculkan [title] (atau [titleWidget]) dan [actions] secara *fade in* saat di-scroll.
class TeduhScrollHeader extends StatelessWidget {
  /// Judul opsional yang muncul di bar header saat halaman di-scroll ke bawah.
  /// Kosongkan atau isi `null` jika layar tidak memakai judul di bar atas.
  final String? title;

  /// Widget judul kustom opsional yang menggantikan teks [title] standar.
  final Widget? titleWidget;

  /// Nilai progres scroll antara `0.0` (paling atas) hingga `1.0` (header aktif penuh).
  final double scrollProgress;

  /// Menampilkan tombol kembali (`<`) melingkar di sisi kiri header.
  final bool showBackButton;

  /// Aksi kustom ketika tombol kembali ditekan.
  final VoidCallback? onBackPressed;

  /// Daftar tombol aksi melingkar di pojok kanan atas.
  final List<Widget>? actions;

  /// Jika `true` (default), [actions] ikut muncul secara *fade in* mengikuti [scrollProgress].
  /// Jika `false`, [actions] selalu terlihat sejak awal.
  final bool fadeActionsWithScroll;

  /// Warna latar header saat di posisi paling atas (default [AppColors.offWhite]).
  final Color initialBackgroundColor;

  /// Warna latar header saat halaman di-scroll ke bawah (default [AppColors.forestGreen]).
  final Color scrolledBackgroundColor;

  /// Otomatis menyertakan padding *status bar* atas (`MediaQuery.paddingOf(context).top`)
  /// agar warna [scrolledBackgroundColor] menutup penuh hingga tepi atas layar.
  final bool includeTopSafeArea;

  const TeduhScrollHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.scrollProgress = 1.0,
    this.showBackButton = false,
    this.onBackPressed,
    this.actions,
    this.fadeActionsWithScroll = true,
    this.initialBackgroundColor = AppColors.offWhite,
    this.scrolledBackgroundColor = AppColors.forestGreen,
    this.includeTopSafeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final t = scrollProgress.clamp(0.0, 1.0);
    // Transisi judul & aksi mulai aktif setelah scroll melewati 25% jarak
    final visualT = ((t - 0.25) / 0.75).clamp(0.0, 1.0);
    final actionOpacity = fadeActionsWithScroll ? visualT : 1.0;

    final resolvedBackground =
        Color.lerp(initialBackgroundColor, scrolledBackgroundColor, visualT) ??
        initialBackgroundColor;

    final initialIsDark = initialBackgroundColor.computeLuminance() < 0.35;
    final scrolledIsDark = scrolledBackgroundColor.computeLuminance() < 0.35;

    final initialFg = initialIsDark
        ? AppColors.pureWhite
        : AppColors.forestGreen;
    final scrolledFg = scrolledIsDark
        ? AppColors.pureWhite
        : AppColors.forestGreen;
    final resolvedForeground =
        Color.lerp(initialFg, scrolledFg, visualT) ?? initialFg;

    final initialCircleBg = initialIsDark
        ? AppColors.pureWhite.withValues(alpha: 0.14)
        : AppColors.forestGreen.withValues(alpha: 0.08);
    final scrolledCircleBg = scrolledIsDark
        ? AppColors.pureWhite.withValues(alpha: 0.14)
        : AppColors.forestGreen.withValues(alpha: 0.08);
    final resolvedBackCircleBg =
        Color.lerp(initialCircleBg, scrolledCircleBg, visualT) ??
        initialCircleBg;

    final isDarkSurface = resolvedBackground.computeLuminance() < 0.35;
    final topInset = includeTopSafeArea
        ? MediaQuery.paddingOf(context).top
        : 0.0;
    final hasTextTitle = title != null && title!.trim().isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkSurface
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: isDarkSurface ? Brightness.dark : Brightness.light,
      ),
      child: Container(
        height: 56 + topInset,
        width: double.infinity,
        decoration: BoxDecoration(
          color: resolvedBackground,
          boxShadow: visualT > 0.05
              ? [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.14 * visualT),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        padding: EdgeInsets.only(
          top: topInset,
          left: showBackButton ? 16 : 24,
          right: (actions != null && actions!.isNotEmpty) ? 16 : 24,
        ),
        child: Row(
          children: [
            if (showBackButton) ...[
              TeduhHeaderCircleButton(
                icon: Icons.arrow_back_ios_new_rounded,
                iconColor: resolvedForeground,
                backgroundColor: resolvedBackCircleBg,
                tooltip: 'Kembali',
                iconSize: 18,
                onPressed: onBackPressed ?? () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: titleWidget != null
                  ? IgnorePointer(
                      ignoring: visualT < 0.1,
                      child: Opacity(opacity: visualT, child: titleWidget!),
                    )
                  : hasTextTitle
                  ? IgnorePointer(
                      ignoring: visualT < 0.1,
                      child: Opacity(
                        opacity: visualT,
                        child: Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            color: scrolledFg,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            if (actions != null && actions!.isNotEmpty) ...[
              const SizedBox(width: 10),
              IgnorePointer(
                ignoring: actionOpacity < 0.1,
                child: Opacity(
                  opacity: actionOpacity,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: actions!,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Pembungkus area judul besar dan tombol aksi di bawah [TeduhScrollHeader]
/// yang secara bertahap menghilang (*fade out*) seiring halaman di-scroll.
class TeduhScrollFadeSection extends StatelessWidget {
  /// Nilai progres scroll antara `0.0` hingga `1.0`.
  final double scrollProgress;

  /// Konten hero (judul besar, subjudul, dan tombol aksi utama).
  final Widget child;

  const TeduhScrollFadeSection({
    super.key,
    required this.scrollProgress,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final t = scrollProgress.clamp(0.0, 1.0);
    final opacity = (1.0 - (t / 0.75)).clamp(0.0, 1.0);

    return IgnorePointer(
      ignoring: opacity < 0.1,
      child: Opacity(opacity: opacity, child: child),
    );
  }
}
