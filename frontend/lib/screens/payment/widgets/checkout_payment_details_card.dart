/// Kartu rincian biaya sesi, potongan voucher, dan total pembayaran pada halaman Checkout.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/booking_slot_item.dart';
import '../../../models/counselor.dart';
import '../../../models/voucher.dart';
import '../../../widgets/cards/default_card.dart';

/// Menampilkan judul, rincian biaya per konselor, diskon voucher, dan total akhir dalam [DefaultCard].
class CheckoutPaymentDetailsCard extends StatelessWidget {
  final Map<String, List<BookingSlotItem>> groupedSlots;
  final Voucher? appliedVoucher;
  final int discount;
  final int totalAmount;
  final VoidCallback onRemoveVoucher;

  const CheckoutPaymentDetailsCard({
    super.key,
    required this.groupedSlots,
    required this.appliedVoucher,
    required this.discount,
    required this.totalAmount,
    required this.onRemoveVoucher,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment Details', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          ...groupedSlots.entries.map((entry) {
            final counselor = entry.value.first.counselor;
            final subTotal = entry.value.fold<int>(0, (sum, s) => sum + s.fee);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Session Fee (${counselor.name} × ${entry.value.length})',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Counselor.formatRupiah(subTotal),
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
          if (appliedVoucher != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Voucher (${appliedVoucher!.code})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: discount > 0
                                  ? AppColors.forestGreen
                                  : AppColors.mutedText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: onRemoveVoucher,
                          child: const Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: AppColors.errorRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    discount > 0
                        ? '- ${Counselor.formatRupiah(discount)}'
                        : 'Min. ${Counselor.formatRupiah(appliedVoucher!.minTransaction)}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: discount > 0
                          ? AppColors.forestGreen
                          : AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          Divider(
            height: 22,
            color: AppColors.forestGreen.withValues(alpha: 0.16),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Amount', style: textTheme.titleMedium),
              Text(
                Counselor.formatRupiah(totalAmount),
                style: textTheme.titleMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
