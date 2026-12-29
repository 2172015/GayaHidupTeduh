/// Bottom sheet panduan refleksi untuk satu [DiaryAspect].
/// Digunakan bersama oleh [DiaryAspectSection] dan [HomeDiaryFormSection].
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/diary/diary_aspect.dart';

class DiaryAspectInfoSheet extends StatelessWidget {
  final DiaryAspect aspect;

  const DiaryAspectInfoSheet({super.key, required this.aspect});

  static String resolveQuestion(BuildContext context, DiaryAspect aspect) {
    final key = 'diary_q_${aspect.aspectId.toLowerCase()}';
    final translated = context.tr(key);
    return translated == key ? aspect.question : translated;
  }

  static String resolveDescription(BuildContext context, DiaryAspect aspect) {
    final key = 'diary_d_${aspect.aspectId.toLowerCase()}';
    final translated = context.tr(key);
    return translated == key ? aspect.description : translated;
  }

  static Future<void> show(BuildContext context, DiaryAspect aspect) {
    FocusScope.of(context).unfocus();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DiaryAspectInfoSheet(aspect: aspect),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;
    final question = resolveQuestion(context, aspect);
    final description = resolveDescription(context, aspect);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 14, 24, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.forestGreen.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header Ikon & Judul Aspek
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.softMint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    aspect.icon,
                    size: 20,
                    color: AppColors.forestGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        aspect.title,
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        context.tr('diary_info_panduan_judul'),
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Isi Pertanyaan & Panduan Lengkap (Scrollable bila panjang)
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (question.trim().isNotEmpty) ...[
                      Text(
                        question,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.forestGreen.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Text(
                        description,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.bodyText,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.tr('diary_info_mengerti')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
