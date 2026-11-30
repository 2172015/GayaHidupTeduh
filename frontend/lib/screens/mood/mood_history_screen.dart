/// Halaman riwayat suasana hati harian dan progres streak Pohon Kehidupan.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/mood_record.dart';
import '../../services/mood_service.dart';
import '../../widgets/common/teduh_scaffold.dart';
import 'widgets/mood_analysis_card.dart';
import 'widgets/mood_emotion_breakdown_card.dart';
import 'widgets/mood_streak_card.dart';
import 'widgets/mood_week_calendar.dart';

/// Layar riwayat check-in mood harian yang dapat ditelusuri per tanggal
/// (hari ini dan hari-hari sebelumnya) beserta analisis tiap dimensinya.
class MoodHistoryScreen extends StatefulWidget {
  /// ID pengguna aktif.
  final String userId;

  /// Layanan data mood.
  final MoodService? moodService;

  const MoodHistoryScreen({
    super.key,
    this.userId = '278392',
    this.moodService,
  });

  @override
  State<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends State<MoodHistoryScreen> {
  late final MoodService _moodService;

  DateTime _selectedDate = DateTime.now();
  MoodRecord? _currentRecord;
  int _streakDays = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _moodService = widget.moodService ?? MockMoodService();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final record = await _moodService.getRecordByDate(
      widget.userId,
      _selectedDate,
    );
    final streak = await _moodService.getCurrentStreak(widget.userId);
    if (!mounted) return;
    setState(() {
      _currentRecord = record;
      _streakDays = streak;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return TeduhScaffold(
      title: 'Riwayat Mood',
      useGradient: false,
      body: Column(
        children: [
          // Strip Kalender Harian (Hari Ini & Lampau)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: MoodWeekCalendar(
              selectedDate: _selectedDate,
              onDateSelected: (newDate) {
                setState(() => _selectedDate = newDate);
                _loadData();
              },
            ),
          ),
          const SizedBox(height: 12),

          // Konten 2 Zona Permukaan:
          // Zona 1 (Off-White): Analisis Keseluruhan & per Dimensi
          // Zona 2 (Pure White Sheet): Detail Emosi & Streak Pohon Kehidupan
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.forestGreen,
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 22),
                          child: _currentRecord != null
                              ? MoodAnalysisCard(record: _currentRecord!)
                              : _buildEmptyDaySection(),
                        ),
                      ),
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.pureWhite,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                            border: Border(
                              top: BorderSide(
                                color: AppColors.forestGreen.withValues(
                                  alpha: 0.10,
                                ),
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withValues(alpha: 0.04),
                                blurRadius: 12,
                                offset: const Offset(0, -3),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.fromLTRB(
                            0,
                            24,
                            0,
                            24 + bottomInset,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_currentRecord != null) ...[
                                MoodEmotionBreakdownCard(
                                  record: _currentRecord!,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 20,
                                  ),
                                  child: Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: AppColors.forestGreen.withValues(
                                      alpha: 0.12,
                                    ),
                                  ),
                                ),
                              ],
                              MoodStreakCard(streakDays: _streakDays),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyDaySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Image.asset(
            'assets/images/homepage/Streak1-png.png',
            width: 78,
            height: 88,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MoodRecord.formatIndoDate(_selectedDate),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Belum ada Check-In',
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forestGreen,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tidak ada catatan suasana hati yang tersimpan pada tanggal ini.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.bodyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
