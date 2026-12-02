/// Komponen wadah kartu dasar standar untuk seluruh antarmuka Gaya Hidup Teduh.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/teduh_theme_extension.dart';
import 'allow_image.dart';

/// Wadah kartu murni yang menerapkan dekorasi standar dari [TeduhThemeExtension]
/// serta dukungan gambar opsional melalui mixin [AllowImage].
class DefaultCard extends StatelessWidget with AllowImage {
  final bool isActive;
  final bool isEnabled;
  final Widget? child;

  @override
  final CardImage? cardImage;

  final Color? backgroundColor;
  final bool hasBorder;
  final BoxBorder? border;
  final bool hasShadow;
  final List<BoxShadow>? boxShadow;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  const DefaultCard({
    super.key,
    this.isActive = true,
    this.isEnabled = true,
    this.child,
    this.cardImage,
    this.backgroundColor,
    this.hasBorder = true,
    this.border,
    this.hasShadow = true,
    this.boxShadow,
    this.borderRadius,
    this.padding,
    this.margin,
    this.onTap,
  });

  /// Membangun susunan konten di dalam area *padding* kartu.
  @protected
  Widget buildCardBody(BuildContext context) {
    return composeInlineImage(content: child ?? const SizedBox.shrink());
  }

  @override
  Widget build(BuildContext context) {
    if (!isActive) return const SizedBox.shrink();

    final teduhTheme = TeduhThemeExtension.of(context);
    final resolvedRadius = borderRadius ?? teduhTheme.defaultCardRadius;
    final resolvedBackground = backgroundColor ?? teduhTheme.defaultCardColor;
    final resolvedPadding = padding ?? teduhTheme.defaultCardPadding;
    final resolvedBorder =
        border ?? (hasBorder ? teduhTheme.defaultCardBorder : null);
    final resolvedShadow =
        boxShadow ?? (hasShadow ? teduhTheme.defaultCardShadow : null);
    final effectiveOnTap = isEnabled ? onTap : null;

    Widget cardContent = Padding(
      padding: resolvedPadding,
      child: buildCardBody(context),
    );

    cardContent = wrapWithLayeredImage(content: cardContent);

    if (effectiveOnTap != null) {
      cardContent = Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(resolvedRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: effectiveOnTap,
          splashColor: AppColors.sageGreen.withValues(alpha: 0.2),
          highlightColor: AppColors.sageGreen.withValues(alpha: 0.1),
          child: cardContent,
        ),
      );
    }

    Widget cardContainer = Container(
      width: double.infinity,
      margin: margin,
      decoration: BoxDecoration(
        color: resolvedBackground,
        borderRadius: BorderRadius.circular(resolvedRadius),
        border: resolvedBorder,
        boxShadow: resolvedShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(resolvedRadius),
        child: cardContent,
      ),
    );

    if (!isEnabled) {
      cardContainer = Opacity(
        opacity: teduhTheme.defaultCardDisabledOpacity,
        child: cardContainer,
      );
    }

    return cardContainer;
  }
}
