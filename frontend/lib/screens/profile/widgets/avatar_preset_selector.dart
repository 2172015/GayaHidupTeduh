/// Pemilih foto profil (Kamera/Galeri) dan avatar preset menggunakan [ProfileAvatar].
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/user/user_gender.dart';
import '../../../widgets/display/profile_avatar.dart';

/// Data gambar hasil pilihan kamera/galeri yang siap diunggah ke Supabase Storage.
class PickedAvatarPhoto {
  final Uint8List bytes;
  final String fileExt;

  const PickedAvatarPhoto({required this.bytes, required this.fileExt});
}

class AvatarCameraBadge extends StatelessWidget {
  final double size;

  const AvatarCameraBadge({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.forestGreen,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.warmIvory, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        Icons.camera_alt_rounded,
        size: size * 0.50,
        color: AppColors.pureWhite,
      ),
    );
  }
}

String _extractExtension(String fileName) {
  final dotIndex = fileName.lastIndexOf('.');
  if (dotIndex == -1 || dotIndex == fileName.length - 1) return 'jpg';
  final ext = fileName.substring(dotIndex + 1).toLowerCase();
  if (ext == 'png' || ext == 'webp') return ext;
  return 'jpg';
}

Future<void> _pickAndHandleImage({
  required BuildContext parentContext,
  required BuildContext sheetContext,
  required ImageSource source,
  ValueChanged<PickedAvatarPhoto>? onPhotoPicked,
  ValueChanged<String>? onPhotoSelected,
}) async {
  Navigator.pop(sheetContext);

  if (onPhotoPicked == null) {
    onPhotoSelected?.call(ProfileAvatar.customIconPrefix);
    return;
  }

  try {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 82,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (!parentContext.mounted) return;

    if (bytes.lengthInBytes > 2 * 1024 * 1024) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text(parentContext.tr('avatar_galat_ukuran')),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    onPhotoPicked(
      PickedAvatarPhoto(bytes: bytes, fileExt: _extractExtension(picked.name)),
    );
  } catch (e) {
    debugPrint('Avatar image pick error: $e');
    if (!parentContext.mounted) return;
    ScaffoldMessenger.of(parentContext).showSnackBar(
      SnackBar(
        content: Text(parentContext.tr('avatar_galat_ambil')),
        backgroundColor: AppColors.errorRed,
      ),
    );
  }
}

/// Menampilkan *bottom sheet* pilihan sumber foto profil (Kamera atau Galeri).
Future<void> showAvatarPhotoSourceSheet(
  BuildContext context, {
  ValueChanged<PickedAvatarPhoto>? onPhotoPicked,
  ValueChanged<String>? onPhotoSelected,
}) async {
  final textTheme = Theme.of(context).textTheme;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(0, 16, 0, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                sheetContext.tr('avatar_ubah_judul'),
                style: textTheme.titleMedium,
              ),
            ),
            Divider(
              height: 1,
              color: AppColors.forestGreen.withValues(alpha: 0.12),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 2,
              ),
              leading: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.softMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.forestGreen,
                  size: 20,
                ),
              ),
              title: Text(
                sheetContext.tr('avatar_kamera_judul'),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                sheetContext.tr('avatar_kamera_sub'),
                style: textTheme.labelSmall,
              ),
              onTap: () => _pickAndHandleImage(
                parentContext: context,
                sheetContext: sheetContext,
                source: ImageSource.camera,
                onPhotoPicked: onPhotoPicked,
                onPhotoSelected: onPhotoSelected,
              ),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 2,
              ),
              leading: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.softMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.forestGreen,
                  size: 20,
                ),
              ),
              title: Text(
                sheetContext.tr('avatar_galeri_judul'),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                sheetContext.tr('avatar_galeri_sub'),
                style: textTheme.labelSmall,
              ),
              onTap: () => _pickAndHandleImage(
                parentContext: context,
                sheetContext: sheetContext,
                source: ImageSource.gallery,
                onPhotoPicked: onPhotoPicked,
                onPhotoSelected: onPhotoSelected,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class AvatarPresetSelector extends StatelessWidget {
  final UserGender selectedGender;
  final String selectedAvatarAsset;
  final Uint8List? previewImageBytes;
  final ValueChanged<String> onAvatarSelected;
  final ValueChanged<PickedAvatarPhoto>? onPhotoPicked;

  const AvatarPresetSelector({
    super.key,
    required this.selectedGender,
    required this.selectedAvatarAsset,
    this.previewImageBytes,
    required this.onAvatarSelected,
    this.onPhotoPicked,
  });

  static const List<String> malePresets = [
    'assets/images/profilepicture/male_1.jpg',
    'assets/images/profilepicture/male_2.jpg',
  ];

  static const List<String> femalePresets = [
    'assets/images/profilepicture/female_1.jpg',
    'assets/images/profilepicture/female_2.jpg',
  ];

  List<String> get _availablePresets {
    switch (selectedGender) {
      case UserGender.male:
        return malePresets;
      case UserGender.female:
        return femalePresets;
      case UserGender.preferNotToSay:
        return [...malePresets, ...femalePresets];
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final presets = _availablePresets;

    return Column(
      children: [
        ProfileAvatar(
          avatarAsset: selectedAvatarAsset,
          memoryImageBytes: previewImageBytes,
          size: 110,
          borderColor: AppColors.warmIvory,
          borderWidth: 3.5,
          badge: const AvatarCameraBadge(size: 34),
          onTap: () => showAvatarPhotoSourceSheet(
            context,
            onPhotoPicked: onPhotoPicked,
            onPhotoSelected: onPhotoPicked == null ? onAvatarSelected : null,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.tr('avatar_petunjuk_preset'),
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: presets.map((assetPath) {
            final isSelected =
                previewImageBytes == null && selectedAvatarAsset == assetPath;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.forestGreen
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: ProfileAvatar(
                avatarAsset: assetPath,
                size: 52,
                borderWidth: 1,
                onTap: () => onAvatarSelected(assetPath),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
