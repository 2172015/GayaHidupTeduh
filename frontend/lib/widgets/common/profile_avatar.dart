/// Komponen avatar foto profil melingkar standar untuk header aplikasi.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Menampilkan foto profil melingkar dengan bingkai dan bayangan lembut.
class ProfileAvatar extends StatelessWidget {
  /// Path aset foto profil pengguna.
  final String avatarAsset;

  /// Diameter lingkaran avatar (default `46`).
  final double size;

  /// Warna garis tepi lingkaran (default [AppColors.forestGreen] transparan).
  final Color? borderColor;

  /// Ketebalan garis tepi lingkaran (default `1.8`).
  final double borderWidth;

  /// Aksi ketika avatar diketuk.
  final VoidCallback? onTap;

  const ProfileAvatar({
    super.key,
    this.avatarAsset = 'assets/images/profilepicture/male_1.jpg',
    this.size = 46,
    this.borderColor,
    this.borderWidth = 1.8,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.sageGreen.withValues(alpha: 0.35),
        border: Border.all(
          color: borderColor ?? AppColors.forestGreen.withValues(alpha: 0.35),
          width: borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.16),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          avatarAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Icon(
            Icons.person_rounded,
            color: AppColors.forestGreen,
            size: size * 0.55,
          ),
        ),
      ),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}
