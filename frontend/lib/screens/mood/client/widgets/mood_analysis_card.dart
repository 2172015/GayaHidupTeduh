/// Bagian analisis suasana hati keseluruhan (AI Summary / fallback rule-based).
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/mood/mood_level.dart';
import '../../../../models/mood/mood_record.dart';
import '../../../../services/ai_summary_service.dart';
import '../../../../services/mood_analysis_service.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/sections/default_section.dart';

class MoodAnalysisCard extends StatefulWidget {
  final MoodRecord record;
  final MoodAnalysisService analysisService;

  const MoodAnalysisCard({
    super.key,
    required this.record,
    this.analysisService = const RuleBasedMoodAnalysisService(),
  });

  @override
  State<MoodAnalysisCard> createState() => _MoodAnalysisCardState();
}

class _MoodAnalysisCardState extends State<MoodAnalysisCard> {
  String? _overrideSummary;
  bool _overrideCleared = false;
  StreamSubscription<AiSummaryUpdateEvent>? _aiSummarySub;

  @override
  void initState() {
    super.initState();
    _aiSummarySub = AiSummaryService.onSummaryUpdated.listen((event) {
      if (!mounted) return;
      if (event.target == AiSummaryTarget.mood &&
          event.recordId == widget.record.moodId) {
        setState(() {
          if (event.summary != null && event.summary!.trim().isNotEmpty) {
            _overrideSummary = event.summary!.trim();
            _overrideCleared = false;
          } else {
            _overrideSummary = null;
            _overrideCleared = true;
          }
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant MoodAnalysisCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.record.moodId != widget.record.moodId) {
      _overrideSummary = null;
      _overrideCleared = false;
    }
  }

  @override
  void dispose() {
    _aiSummarySub?.cancel();
    super.dispose();
  }

  MoodRecord get _effectiveRecord {
    if (_overrideSummary != null) {
      return widget.record.copyWith(aiSummary: _overrideSummary);
    }
    if (_overrideCleared) {
      return MoodRecord(
        moodId: widget.record.moodId,
        userId: widget.record.userId,
        date: widget.record.date,
        aiSummary: null,
        details: widget.record.details,
        createdAt: widget.record.createdAt,
        updatedAt: widget.record.updatedAt,
      );
    }
    return widget.record;
  }

  String _localizedMoodLevel(BuildContext context, MoodLevel level) {
    return switch (level) {
      MoodLevel.veryLow => context.tr('mood_level_sangat_rendah'),
      MoodLevel.low => context.tr('mood_level_rendah'),
      MoodLevel.balance => context.tr('mood_level_seimbang'),
      MoodLevel.high => context.tr('mood_level_baik'),
      MoodLevel.veryHigh => context.tr('mood_level_sangat_baik'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final record = _effectiveRecord;
    final analysis = widget.analysisService.analyzeRecord(record);
    final level = analysis.overallLevel;
    final levelTextColor = level.useLightForeground
        ? AppColors.pureWhite
        : AppColors.bodyText;

    return DefaultSection(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      showBottomDivider: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                label:
                    '${_localizedMoodLevel(context, level)} • ${analysis.averageScore.toStringAsFixed(1)}/${record.maxScore}',
                backgroundColor: level.activeColor,
                foregroundColor: levelTextColor,
                fontWeight: FontWeight.w700,
              ),
              if (analysis.isAiPending)
                Pill(
                  icon: Icons.hourglass_top_rounded,
                  label: context.tr('ai_summary_pending_badge'),
                  backgroundColor: AppColors.sand,
                  foregroundColor: AppColors.bodyText,
                  fontWeight: FontWeight.w700,
                )
              else if (analysis.isAiGenerated)
                Pill(
                  icon: Icons.auto_awesome_rounded,
                  label: context.tr('mood_ringkasan_ai_badge'),
                  backgroundColor: AppColors.sand,
                  foregroundColor: AppColors.bodyText,
                  fontWeight: FontWeight.w700,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(analysis.headline, style: textTheme.titleMedium),
          const SizedBox(height: 6),
          if (analysis.isAiPending)
            Row(
              children: [
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.forestGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('ai_summary_pending'),
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.mutedText,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            )
          else
            Text(analysis.summary, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
