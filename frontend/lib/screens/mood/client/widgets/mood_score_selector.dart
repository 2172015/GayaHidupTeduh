/// Pemilih skor skala Likert (1..N) bergaya segmented bar dengan kondisi awal null.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/display/pill.dart';

class MoodScoreSelector extends StatelessWidget {
  final int? value;
  final int maxScore;
  final String? scaleLabel;
  final String emptyPrompt;
  final String minLabel;
  final String maxLabel;
  final ValueChanged<int> onChanged;
  final bool enabled;

  const MoodScoreSelector({
    super.key,
    required this.value,
    this.maxScore = 5,
    this.scaleLabel,
    required this.emptyPrompt,
    required this.minLabel,
    required this.maxLabel,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasSelection = value != null;
    final itemCount = maxScore < 2 ? 5 : maxScore;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Baris status label dengan tinggi tetap agar layout tidak bergeser saat memilih
        SizedBox(
          height: 30,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: hasSelection && (scaleLabel ?? '').trim().isNotEmpty
                  ? Pill(
                      key: ValueKey('score_label_$value'),
                      label: '$value/$itemCount • ${scaleLabel!.trim()}',
                      backgroundColor: AppColors.softMint,
                      foregroundColor: AppColors.forestGreen,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                    )
                  : Text(
                      emptyPrompt,
                      key: const ValueKey('score_label_empty'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Segmented Bar 1..maxScore
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.pureWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.forestGreen.withValues(alpha: 0.16),
            ),
          ),
          child: Row(
            children: List.generate(itemCount, (index) {
              final score = index + 1;
              final isSelected = value == score;
              final isNextSelected = value == score + 1;
              final showDivider =
                  index < itemCount - 1 && !isSelected && !isNextSelected;

              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: enabled
                              ? () {
                                  if (value != score) {
                                    HapticFeedback.selectionClick();
                                    onChanged(score);
                                  }
                                }
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.forestGreen
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$score',
                              style: textTheme.titleMedium?.copyWith(
                                fontSize: 15.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppColors.pureWhite
                                    : AppColors.forestGreen.withValues(
                                        alpha: enabled ? 0.85 : 0.4,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (showDivider)
                      Container(
                        width: 1,
                        height: 20,
                        color: AppColors.forestGreen.withValues(alpha: 0.12),
                      ),
                  ],
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),

        // Label batas bawah & batas atas skala
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  minLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  maxLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
