/// Section aspek refleksi diary yang mewarisi [DefaultSection].
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/diary/diary_aspect.dart';
import '../../../services/diary_service.dart';
import '../../../widgets/sections/default_section.dart';
import 'diary_aspect_info_sheet.dart';

/// Bagian pertanyaan satu [DiaryAspect] beserta area refleksinya pada
/// [DiaryScreen] (`isReadOnly: false`) maupun [DiaryDetailScreen] (`isReadOnly: true`).
class DiaryAspectSection extends DefaultSection {
  final DiaryAspect aspect;
  final TextEditingController? controller;
  final String? readOnlyText;
  final bool isReadOnly;
  final bool isFilled;
  final int? maxChar;

  const DiaryAspectSection({
    super.key,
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

  Widget _buildEditorField(
    BuildContext context,
    TextTheme textTheme,
    int effectiveMaxChar,
    String text,
  ) {
    final minChars = DiaryService.minCharsPerAspect;
    final trimmedLen = text.trim().length;
    final isTooShort = trimmedLen > 0 && trimmedLen < minChars;
    final remaining = (minChars - trimmedLen).clamp(0, minChars);
    final isNearLimit = text.length >= (effectiveMaxChar * 0.9);

    final borderColor = isTooShort
        ? AppColors.errorRed.withValues(alpha: 0.55)
        : (isFilled && !isTooShort)
        ? AppColors.forestGreen.withValues(alpha: 0.35)
        : AppColors.forestGreen.withValues(alpha: 0.16);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 145),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.offWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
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
            decoration: InputDecoration(
              hintText: context.tr('diary_hint_refleksi'),
              hintStyle: textTheme.bodyMedium?.copyWith(
                color: AppColors.mutedText.withValues(alpha: 0.8),
              ),
              counterText: '',
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: isTooShort
                  ? Text(
                      context.tr(
                        'diary_guard_min_karakter',
                        params: {'min': minChars, 'remaining': remaining},
                      ),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.errorRed,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Text(
              '${text.length}/$effectiveMaxChar',
              style: textTheme.labelSmall?.copyWith(
                fontWeight: isNearLimit ? FontWeight.w600 : FontWeight.w400,
                color: isNearLimit ? AppColors.errorRed : AppColors.mutedText,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget buildSectionBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasReadText = readOnlyText != null && readOnlyText!.trim().isNotEmpty;
    final effectiveMaxChar = maxChar ?? aspect.maxChar;
    final hasGuideDescription = DiaryAspectInfoSheet.resolveDescription(
      context,
      aspect,
    ).trim().isNotEmpty;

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
                  aspect.title,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.forestGreen.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('diary_belum_ditulis'),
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
        // Baris Judul dengan Lencana Ikon Tematik + Tombol Informasi Panduan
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
            Expanded(child: Text(aspect.title, style: textTheme.titleMedium)),
            if (!isReadOnly && hasGuideDescription)
              IconButton(
                tooltip: context.tr('diary_info_panduan_tooltip'),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                onPressed: () => DiaryAspectInfoSheet.show(context, aspect),
                icon: Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: AppColors.forestGreen.withValues(alpha: 0.68),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        // Pertanyaan Pemandu (terlokalisasi)
        Text(
          DiaryAspectInfoSheet.resolveQuestion(context, aspect),
          style: questionStyle,
        ),
        SizedBox(height: isReadOnly ? 14 : 12),

        // Area Isi Refleksi
        if (isReadOnly)
          Text(readOnlyText!, style: textTheme.bodyLarge)
        else if (controller != null)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller!,
            builder: (context, value, _) => _buildEditorField(
              context,
              textTheme,
              effectiveMaxChar,
              value.text,
            ),
          )
        else
          _buildEditorField(context, textTheme, effectiveMaxChar, ''),
      ],
    );
  }
}
