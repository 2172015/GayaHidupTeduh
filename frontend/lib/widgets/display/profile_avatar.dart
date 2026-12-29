/// Komponen avatar profil melingkar standar lintas halaman.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Menampilkan foto profil (aset lokal, URL jaringan Supabase Storage, atau
/// pratinjau bytes memori) di dalam bingkai melingkar dengan opsi [badge].
class ProfileAvatar extends StatelessWidget {
  /// Prefix nilai aset untuk foto unggahan sementara berbasis ikon pengguna.
  static const String customIconPrefix = 'custom_user_icon';

  /// Path aset lokal atau URL publik foto profil.
  final String? avatarAsset;

  /// Bytes gambar sementara (digunakan saat pratinjau foto baru sebelum disimpan).
  final Uint8List? memoryImageBytes;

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
    this.memoryImageBytes,
    this.size = 44,
    this.borderColor = AppColors.forestGreen,
    this.borderWidth = 0.5,
    this.backgroundColor = AppColors.softMint,
    this.badge,
    this.onTap,
  });

  bool get _hasMemoryImage =>
      memoryImageBytes != null && memoryImageBytes!.isNotEmpty;

  bool get _isNetworkUrl {
    final value = avatarAsset?.trim().toLowerCase() ?? '';
    return value.startsWith('http://') || value.startsWith('https://');
  }

  bool get _useFallbackUserIcon {
    final value = avatarAsset?.trim() ?? '';
    return value.isEmpty || value.startsWith(customIconPrefix);
  }

  Widget _buildImageContent(Widget fallbackIcon) {
    if (_hasMemoryImage) {
      return Image.memory(
        memoryImageBytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Center(child: fallbackIcon),
      );
    }

    if (_useFallbackUserIcon) {
      return Center(child: fallbackIcon);
    }

    if (_isNetworkUrl) {
      return Image.network(
        avatarAsset!.trim(),
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: size * 0.34,
              height: size * 0.34,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.forestGreen,
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => Center(child: fallbackIcon),
      );
    }

    return Image.asset(
      avatarAsset!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Center(child: fallbackIcon),
    );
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
      child: ClipOval(child: _buildImageContent(fallbackIcon)),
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
