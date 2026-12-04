/// Kartu pilihan metode pembayaran pada halaman Checkout.
library;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../models/common/payment_method_type.dart';
import '../../../../widgets/cards/default_card.dart';

/// Menampilkan judul dan daftar metode pembayaran yang tersedia dalam [DefaultCard].
class CheckoutPaymentMethodCard extends StatelessWidget {
  final PaymentMethodType selectedMethod;
  final ValueChanged<PaymentMethodType> onMethodSelected;

  const CheckoutPaymentMethodCard({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final methods = PaymentMethodType.values;

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment Methods', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          ...methods.asMap().entries.map((entry) {
            final isLast = entry.key == methods.length - 1;
            final method = entry.value;
            final isSelected = selectedMethod == method;

            return Column(
              children: [
                InkWell(
                  onTap: () => onMethodSelected(method),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 42,
                          height: 28,
                          child: Image.asset(
                            method.logoAsset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              method == PaymentMethodType.qris
                                  ? Icons.qr_code_rounded
                                  : Icons.account_balance_rounded,
                              color: AppColors.forestGreen,
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                method.title,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                method.subtitle,
                                style: textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: isSelected
                              ? AppColors.forestGreen
                              : const Color(0xFFBDBDBD),
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isLast)
                  Divider(
                    height: 16,
                    color: AppColors.forestGreen.withValues(alpha: 0.10),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
