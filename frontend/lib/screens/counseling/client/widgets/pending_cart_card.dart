/// Kartu paket multi-sesi yang menunggu pembayaran, mewarisi [DefaultCard].
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_booking.dart';
import '../../../../models/counseling/counselor_detail.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';

class PendingCartCard extends DefaultCard {
  final CounselingBooking booking;

  PendingCartCard({
    super.key,
    required this.booking,
    required VoidCallback super.onTap,
    super.margin,
  }) : super(
         backgroundColor: AppColors.pureWhite,
         borderRadius: 18,
         padding: const EdgeInsets.all(16),
         border: Border.all(
           color: const Color(0xFFB36B16).withValues(alpha: 0.4),
           width: 1.2,
         ),
       );

  @override
  Widget buildCardBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final counselorNames = booking.items
        .map((item) => item.counselor.fullName)
        .toSet()
        .join(', ');
    final status = booking.status;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF5DFB5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: Color(0xFFB36B16),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(
                      'konseling_paket_judul',
                      params: {'count': booking.items.length},
                    ),
                    style: textTheme.titleMedium?.copyWith(fontSize: 16.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    counselorNames,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Pill(
              label: status.localizedLabel(context),
              backgroundColor: status.backgroundColor,
              foregroundColor: status.textColor,
              borderRadius: 12,
              fontSize: 11.5,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(
          height: 1,
          color: AppColors.forestGreen.withValues(alpha: 0.12),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr(
                'konseling_paket_total',
                params: {
                  'amount': CounselorDetail.formatRupiah(booking.totalAmount),
                },
              ),
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.forestGreen,
              ),
            ),
            Row(
              children: [
                Text(
                  context.tr('konseling_paket_lanjut'),
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFB36B16),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: Color(0xFFB36B16),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
