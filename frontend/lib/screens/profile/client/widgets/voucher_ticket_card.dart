/// Kartu tiket voucher yang mewarisi [DefaultCard] dan menggunakan [Pill].
library;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/user/voucher.dart';
import '../../../../widgets/cards/default_card.dart';
import '../../../../widgets/display/pill.dart';

class VoucherTicketCard extends DefaultCard {
  final Voucher voucher;
  final VoidCallback? onUsePressed;

  VoucherTicketCard({
    super.key,
    required this.voucher,
    this.onUsePressed,
    super.margin,
  }) : super(
         backgroundColor: voucher.isAvailable
             ? AppColors.pureWhite
             : AppColors.offWhite,
         borderRadius: 18,
         padding: EdgeInsets.zero,
       );

  @override
  Widget buildCardBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isAvailable = voucher.isAvailable;
    final isPercentage = voucher.discountType == VoucherDiscountType.percentage;
    final isFreeSession =
        voucher.discountType == VoucherDiscountType.freeSession;

    final leftBandColor = !isAvailable
        ? const Color(0xFFE5E3DC)
        : isFreeSession
        ? AppColors.forestGreen
        : isPercentage
        ? const Color(0xFFE9D8A6)
        : const Color(0xFFDCEAD1);

    final iconColor = !isAvailable
        ? AppColors.mutedText
        : isFreeSession
        ? AppColors.sand
        : isPercentage
        ? const Color(0xFF9C7A3C)
        : AppColors.forestGreen;

    final statusLabel = voucher.isUsed
        ? context.tr('voucher_status_terpakai')
        : context.tr('voucher_status_kedaluwarsa');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bagian Kiri (Ikon Tiket & Label Potongan)
          Container(
            width: 88,
            color: leftBandColor,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isFreeSession
                      ? Icons.card_giftcard_rounded
                      : Icons.confirmation_number_rounded,
                  size: 30,
                  color: iconColor,
                ),
                const SizedBox(height: 6),
                Text(
                  voucher.formattedDiscountBadge,
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: iconColor,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),

          // Pemisah Vertikal Putus-Putus dengan Notch Atas & Bawah
          SizedBox(
            width: 16,
            child: CustomPaint(
              painter: _TicketDividerPainter(
                notchFillColor: AppColors.warmIvory,
                dashColor: AppColors.forestGreen.withValues(alpha: 0.32),
              ),
            ),
          ),

          // Bagian Kanan (Judul, Deskripsi, Masa Berlaku, Tombol Pakai)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    voucher.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 15.5,
                      color: isAvailable
                          ? AppColors.forestGreen
                          : AppColors.mutedText,
                    ),
                  ),
                  if (voucher.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      voucher.description,
                      style: textTheme.bodySmall?.copyWith(
                        color: isAvailable
                            ? AppColors.bodyText
                            : AppColors.mutedText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(voucher.formattedExpiry, style: textTheme.labelSmall),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Pill(
                          label: voucher.code,
                          backgroundColor: AppColors.warmIvory,
                          foregroundColor: AppColors.mutedText,
                          borderColor: AppColors.forestGreen.withValues(
                            alpha: 0.2,
                          ),
                          borderRadius: 10,
                          fontSize: 11,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isAvailable)
                        SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            onPressed: onUsePressed,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(74, 32),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                            ),
                            child: Text(
                              context.tr('voucher_tombol_pakai'),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        )
                      else
                        Pill(
                          label: statusLabel,
                          backgroundColor: voucher.isUsed
                              ? const Color(0xFFD8E8C8)
                              : const Color(0xFFF8C6C6),
                          foregroundColor: voucher.isUsed
                              ? const Color(0xFF4A7729)
                              : AppColors.errorRed,
                          borderRadius: 12,
                          fontSize: 11,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketDividerPainter extends CustomPainter {
  final Color notchFillColor;
  final Color dashColor;

  const _TicketDividerPainter({
    required this.notchFillColor,
    required this.dashColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    const notchRadius = 7.0;

    final dashPaint = Paint()
      ..color = dashColor
      ..strokeWidth = 1.4;

    double y = notchRadius + 4;
    while (y < size.height - notchRadius - 4) {
      canvas.drawLine(
        Offset(centerX, y),
        Offset(centerX, (y + 4).clamp(0, size.height - notchRadius)),
        dashPaint,
      );
      y += 8;
    }

    final notchPaint = Paint()..color = notchFillColor;
    canvas.drawCircle(Offset(centerX, 0), notchRadius, notchPaint);
    canvas.drawCircle(Offset(centerX, size.height), notchRadius, notchPaint);
  }

  @override
  bool shouldRepaint(covariant _TicketDividerPainter oldDelegate) => false;
}
