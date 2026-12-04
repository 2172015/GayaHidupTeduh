/// Komponen kartu dan bottom sheet pemilihan voucher pada halaman Checkout.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counselor_detail.dart';
import '../../../../models/user/voucher.dart';
import '../../../../widgets/cards/card_tile.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';

/// Kartu ringkasan voucher terpilih atau tombol pemicu pemilihan voucher.
///
/// Otomatis berstatus nonaktif (*inactive*) apabila [availableCount] bernilai `0`
/// dan tidak ada [appliedVoucher] yang sedang digunakan.
class CheckoutVoucherCard extends StatelessWidget {
  final Voucher? appliedVoucher;
  final int availableCount;
  final int discount;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const CheckoutVoucherCard({
    super.key,
    required this.appliedVoucher,
    required this.availableCount,
    required this.discount,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final voucher = appliedVoucher;
    final isInteractive = availableCount > 0 || voucher != null;

    return DefaultCard(
      isEnabled: isInteractive,
      backgroundColor: AppColors.pureWhite,
      border: Border.all(
        color: voucher != null
            ? AppColors.forestGreen
            : AppColors.forestGreen.withValues(alpha: 0.22),
        width: voucher != null ? 1.4 : 1.0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: isInteractive ? onTap : null,
      child: CardTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isInteractive
                ? const Color(0xFFE9D8A6).withValues(alpha: 0.45)
                : AppColors.lightGray.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.confirmation_number_rounded,
            color: isInteractive
                ? const Color(0xFF9C7A3C)
                : AppColors.mutedText,
            size: 24,
          ),
        ),
        title: voucher != null ? voucher.title : 'Gunakan Voucher',
        subtitle: voucher == null
            ? (availableCount > 0
                  ? '$availableCount voucher tersedia untuk dipilih'
                  : 'Tidak ada voucher tersedia')
            : discount > 0
            ? '${voucher.code} • Hemat ${CounselorDetail.formatRupiah(discount)}'
            : '${voucher.code} • Min. transaksi ${CounselorDetail.formatRupiah(voucher.minTransaction)}',
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (voucher != null)
              IconButton(
                tooltip: 'Lepas Voucher',
                onPressed: onRemove,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.errorRed,
                ),
              ),
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: isInteractive
                  ? AppColors.forestGreen
                  : AppColors.mutedText,
            ),
          ],
        ),
      ),
    );
  }
}

/// Menampilkan *bottom sheet* daftar voucher yang dapat dipilih saat checkout.
Future<void> showCheckoutVoucherSheet(
  BuildContext context, {
  required List<Voucher> availableVouchers,
  required Voucher? appliedVoucher,
  required int subtotal,
  required ValueChanged<Voucher> onVoucherSelected,
  required VoidCallback onVoucherRemoved,
}) async {
  if (availableVouchers.isEmpty && appliedVoucher == null) return;

  final textTheme = Theme.of(context).textTheme;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;

      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.forestGreen.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pilih Voucher', style: textTheme.titleLarge),
                  if (appliedVoucher != null)
                    TextButton(
                      onPressed: () {
                        onVoucherRemoved();
                        Navigator.pop(sheetContext);
                      },
                      child: Text(
                        'Lepas Voucher',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.errorRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih satu voucher potongan yang berlaku untuk transaksimu.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.48,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: availableVouchers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    final voucher = availableVouchers[index];
                    final isSelected = appliedVoucher?.id == voucher.id;
                    final isEligible = subtotal >= voucher.minTransaction;
                    final potentialDiscount = voucher.calculateDiscount(
                      subtotal,
                    );

                    return Opacity(
                      opacity: isEligible ? 1.0 : 0.58,
                      child: DefaultCard(
                        backgroundColor: isSelected
                            ? AppColors.softMint.withValues(alpha: 0.45)
                            : AppColors.pureWhite,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.forestGreen
                              : AppColors.forestGreen.withValues(alpha: 0.22),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                        padding: const EdgeInsets.all(14),
                        onTap: isEligible
                            ? () {
                                onVoucherSelected(voucher);
                                Navigator.pop(sheetContext);
                              }
                            : null,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9D8A6)
                                    .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.confirmation_number_rounded,
                                color: Color(0xFF9C7A3C),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          voucher.title,
                                          style: textTheme.titleMedium
                                              ?.copyWith(fontSize: 14.5),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        isSelected
                                            ? Icons.check_circle_rounded
                                            : Icons.circle_outlined,
                                        size: 20,
                                        color: isSelected
                                            ? AppColors.forestGreen
                                            : const Color(0xFFBDBDBD),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    voucher.description,
                                    style: textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Pill(
                                        label: voucher.code,
                                        backgroundColor: AppColors.warmIvory,
                                        foregroundColor: AppColors.forestGreen,
                                        borderColor: AppColors.forestGreen
                                            .withValues(alpha: 0.25),
                                        borderRadius: 10,
                                        fontSize: 10.5,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                      ),
                                      Text(
                                        isEligible
                                            ? 'Hemat ${CounselorDetail.formatRupiah(potentialDiscount)}'
                                            : 'Min. transaksi ${CounselorDetail.formatRupiah(voucher.minTransaction)}',
                                        style: textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: isEligible
                                              ? AppColors.forestGreen
                                              : AppColors.errorRed,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
