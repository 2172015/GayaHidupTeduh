/// Komponen avatar profil melingkar standar lintas halaman.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Menampilkan foto profil atau ikon pengguna di dalam bingkai melingkar
/// dengan opsi [badge] penanda aksi di sudut kanan bawah.
class ProfileAvatar extends StatelessWidget {
  /// Prefix nilai aset untuk foto unggahan sementara berbasis ikon pengguna.
  static const String customIconPrefix = 'custom_user_icon';

  /// Path aset gambar avatar.
  final String? avatarAsset;

  /// Diameter lingkaran avatar.
  final double size;

  /// Warna garis tepi lingkaran.
  final Color borderColor;

  /// Ketebalan garis tepi lingkaran.
  final double borderWidth;

  /// Warna latar lingkaran saat ikon fallback ditampilkan.
  final Color backgroundColor;

  /// Widget lencana kecil opsional di sudut kanan bawah (misalnya ikon kamera).
  final Widget? badge;

  /// Callback opsional ketika avatar diketuk.
  final VoidCallback? onTap;

  const ProfileAvatar({
    super.key,
    required this.avatarAsset,
    this.size = 44,
    this.borderColor = AppColors.forestGreen,
    this.borderWidth = 1.5,
    this.backgroundColor = AppColors.softMint,
    this.badge,
    this.onTap,
  });

  bool get _useFallbackUserIcon {
    final value = avatarAsset?.trim() ?? '';
    return value.isEmpty || value.startsWith(customIconPrefix);
  }

  @override
  Widget build(BuildContext context) {
    final fallbackIcon = Icon(
      Icons.person_rounded,
      size: size * 0.54,
      color: AppColors.forestGreen,
    );

    Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: borderWidth > 0
            ? Border.all(color: borderColor, width: borderWidth)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: _useFallbackUserIcon
            ? Center(child: fallbackIcon)
            : Image.asset(
                avatarAsset!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(child: fallbackIcon),
              ),
      ),
    );

    if (badge != null) {
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(bottom: 0, right: 0, child: badge!),
        ],
      );
    }

    if (onTap != null) {
      avatar = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: avatar,
      );
    }

    return avatar;
  }
}
