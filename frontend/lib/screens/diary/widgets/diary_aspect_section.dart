/// Section aspek refleksi diary yang mewarisi [DefaultSection].
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/diary_aspect.dart';
import '../../../widgets/sections/default_section.dart';

/// Bagian pertanyaan satu [DiaryAspect] beserta area refleksinya pada
/// [DiaryFormScreen] (`isReadOnly: false`) maupun [DiaryDetailScreen] (`isReadOnly: true`).
class DiaryAspectSection extends DefaultSection {
  /// Nomor urut aspek yang ditampilkan di depan judul (contoh: `1`, `2`, `3`).
  final int aspectNumber;

  /// Metadata aspek ([DiaryAspect]) yang ditampilkan.
  final DiaryAspect aspect;

  /// Controller teks untuk mode penyuntingan (`isReadOnly: false`).
  final TextEditingController? controller;

  /// Teks refleksi tersimpan untuk mode baca (`isReadOnly: true`).
  final String? readOnlyText;

  /// Menentukan apakah section berada dalam mode baca saja (`true`) atau input (`false`).
  final bool isReadOnly;

  /// Penanda apakah aspek sudah memiliki isi teks (untuk sorotan lencana ikon di form).
  final bool isFilled;

  /// Override batas maksimal karakter (default mengikuti [DiaryAspect.maxChar]).
  final int? maxChar;

  const DiaryAspectSection({
    super.key,
    required this.aspectNumber,
    required this.aspect,
    this.controller,
    this.readOnlyText,
    this.isReadOnly = false,
    this.isFilled = false,
    this.maxChar,
    super.isEnabled,
    super.showTopDivider = false,
    super.showBottomDivider = true,
  }) : super(
         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
         dividerHorizontalPadding: 0,
       );

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasReadText = readOnlyText != null && readOnlyText!.trim().isNotEmpty;
    final effectiveMaxChar = maxChar ?? aspect.maxChar;

    // Mode Baca + Kosong: tampil ringkas tanpa pertanyaan pemandu
    if (isReadOnly && !hasReadText) {
      return Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.14),
              ),
            ),
            child: Icon(
              aspect.icon,
              size: 17,
              color: AppColors.mutedText.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$aspectNumber. ${aspect.title}',
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.forestGreen.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Belum ditulis',
                  style: textTheme.labelMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Mode Baca (Terisi): judul aspek tetap tegas, hanya teks pertanyaan yang dikecilkan & agak faded
    final questionStyle = isReadOnly
        ? textTheme.labelMedium?.copyWith(
            color: AppColors.bodyText.withValues(alpha: 0.56),
          )
        : textTheme.bodyMedium;

    final badgeBgColor = isReadOnly
        ? AppColors.softMint
        : (isFilled ? AppColors.sand : AppColors.softMint);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Baris Judul dengan Lencana Ikon Tematik (selalu tegas)
        Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: badgeBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(aspect.icon, size: 18, color: AppColors.forestGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$aspectNumber. ${aspect.title}',
                style: textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Pertanyaan Pemandu
        Text(aspect.question, style: questionStyle),
        SizedBox(height: isReadOnly ? 14 : 12),

        // Area Isi Refleksi
        if (isReadOnly)
          Text(readOnlyText!, style: textTheme.bodyLarge)
        else
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 145),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isFilled
                    ? AppColors.forestGreen.withValues(alpha: 0.35)
                    : AppColors.forestGreen.withValues(alpha: 0.16),
              ),
            ),
            child: TextField(
              controller: controller,
              enabled: isEnabled,
              maxLines: null,
              minLines: 5,
              maxLength: effectiveMaxChar,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: textTheme.bodyLarge?.copyWith(height: 1.55),
              buildCounter:
                  (
                    context, {
                    required currentLength,
                    required isFocused,
                    required maxLength,
                  }) {
                    final limit = maxLength ?? effectiveMaxChar;
                    final isNearLimit = currentLength >= (limit * 0.9);
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '$currentLength/$limit',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: isNearLimit
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isNearLimit
                                ? AppColors.errorRed
                                : AppColors.mutedText,
                          ),
                        ),
                      ),
                    );
                  },
              decoration: InputDecoration(
                hintText: aspect.description,
                hintMaxLines: 8,
                hintStyle: textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText.withValues(alpha: 0.85),
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
      ],
    );
  }
}
