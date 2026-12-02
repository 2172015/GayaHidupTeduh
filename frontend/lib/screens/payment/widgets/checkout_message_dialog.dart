/// Dialog penulisan catatan atau keluhan singkat untuk konselor saat Checkout.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/counselor.dart';
import '../../../widgets/inputs/teduh_review_text_field.dart';

/// Menampilkan dialog input pesan singkat untuk [counselor] dan mengembalikan
/// teks yang sudah dirapikan (atau `null` jika dibatalkan).
Future<String?> showCheckoutMessageDialog(
  BuildContext context, {
  required Counselor counselor,
  String initialMessage = '',
  int maxLength = 100,
}) async {
  final textTheme = Theme.of(context).textTheme;
  final controller = TextEditingController(text: initialMessage);

  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.warmIvory,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pesan untuk ${counselor.name}', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Tuliskan topik atau keluhan singkat (maksimal $maxLength karakter).',
              style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
            ),
            const SizedBox(height: 12),
            TeduhReviewTextField(
              controller: controller,
              hintText: 'Contoh: Ingin membahas manajemen stres kerja...',
              maxLines: 3,
              maxLength: maxLength,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, controller.text),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  controller.dispose();
  if (result == null) return null;

  final trimmed = result.trim();
  return trimmed.length > maxLength ? trimmed.substring(0, maxLength) : trimmed;
}
