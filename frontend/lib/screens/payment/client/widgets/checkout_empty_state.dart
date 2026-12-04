/// Tampilan kosong ketika belum ada sesi konseling yang dipilih di halaman Checkout.
library;

import 'package:flutter/material.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/sections/default_section.dart';

/// Menampilkan informasi keranjang sesi kosong beserta tombol navigasi ke Counseling.
class CheckoutEmptyState extends StatelessWidget {
  const CheckoutEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DefaultSection(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColors.softMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 32,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Tidak ada sesi dipilih',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Pilih jadwal konselor terlebih dahulu atau lihat status pesananmu di halaman Counseling.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => AppNavigator.toCounseling(context),
              child: const Text('Ke Halaman Counseling'),
            ),
          ],
        ),
      ),
    );
  }
}
