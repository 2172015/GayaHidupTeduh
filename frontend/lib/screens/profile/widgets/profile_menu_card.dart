/// Kartu daftar menu pengaturan akun yang mewarisi [DefaultCard].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/cards/default_card.dart';

/// Item baris menu pada halaman profil.
class ProfileMenuItemData {
  final String title;
  final IconData? icon;
  final VoidCallback onTap;

  const ProfileMenuItemData({
    required this.title,
    this.icon,
    required this.onTap,
  });
}

/// Menampilkan kumpulan item menu profil di dalam wadah [DefaultCard].
class ProfileMenuCard extends DefaultCard {
  final List<ProfileMenuItemData> items;

  const ProfileMenuCard({super.key, required this.items, super.margin})
    : super(
        backgroundColor: AppColors.pureWhite,
        borderRadius: 20,
        padding: EdgeInsets.zero,
      );

  @override
  Widget buildCardBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(items.length, (index) {
        final item = items[index];
        final isLast = index == items.length - 1;

        return Column(
          children: [
            InkWell(
              onTap: item.onTap,
              splashColor: AppColors.sageGreen.withValues(alpha: 0.2),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    if (item.icon != null) ...[
                      Icon(item.icon, size: 20, color: AppColors.forestGreen),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        item.title,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.forestGreen,
                    ),
                  ],
                ),
              ),
            ),
            if (!isLast)
              Divider(
                height: 1,
                indent: 18,
                endIndent: 18,
                color: AppColors.forestGreen.withValues(alpha: 0.14),
              ),
          ],
        );
      }),
    );
  }
}
