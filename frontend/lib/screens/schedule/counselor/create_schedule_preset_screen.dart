/// Halaman pembuatan jadwal/preset mingguan konselor bergaya Google Calendar
/// (mendukung copy-to-all, multi-sesi per hari, hari libur, dan simpan preset).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_schedule.dart';
import '../../../models/counseling/counselor_detail.dart';
import '../../../models/counseling/counselor_schedule_template.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/inputs/teduh_text_field.dart';

class CreateSchedulePresetScreen extends StatefulWidget {
  final UserProfile counselor;
  final CounselingService counselingService;

  const CreateSchedulePresetScreen({
    super.key,
    required this.counselor,
    required this.counselingService,
  });

  @override
  State<CreateSchedulePresetScreen> createState() =>
      _CreateSchedulePresetScreenState();
}

class _CreateSchedulePresetScreenState
    extends State<CreateSchedulePresetScreen> {
  static const List<int> _orderedWeekdays = [7, 1, 2, 3, 4, 5, 6]; // Min..Sab
  static const Map<int, String> _weekdayLabels = {
    7: 'Min',
    1: 'Sen',
    2: 'Sel',
    3: 'Rab',
    4: 'Kam',
    5: 'Jum',
    6: 'Sab',
  };
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  late final TextEditingController _priceController;

  int _durationMinutes = 60;
  ScheduleRepeatType _repeatType = ScheduleRepeatType.weeklyForever;
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  bool _isSaved = true;
  bool _isSubmitting = false;

  late Map<int, List<ScheduleTimeWindow>> _weeklyRules;
  final List<DateTime> _excludedDates = [];

  late final List<int> _timeStepOptions;

  @override
  void initState() {
    super.initState();
    final defaultFee =
        widget.counselor.counselorDetail?.feePerSession ?? 150000;
    _priceController = TextEditingController(text: defaultFee.toString());
    _timeStepOptions = List.generate(33, (i) => 6 * 60 + i * 30); // 06:00–22:00

    _weeklyRules = {
      for (final wd in _orderedWeekdays)
        wd: (wd >= 1 && wd <= 5)
            ? [
                const ScheduleTimeWindow(
                  startMinutes: 9 * 60,
                  endMinutes: 12 * 60,
                ),
              ]
            : <ScheduleTimeWindow>[],
    };
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: isStart ? now : _startDate,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 14));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _addExcludedDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate.isBefore(now) ? now : _startDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    final key = CounselorDetail.dateKey(picked);
    if (_excludedDates.any((d) => CounselorDetail.dateKey(d) == key)) return;
    setState(() {
      _excludedDates.add(picked);
      _excludedDates.sort((a, b) => a.compareTo(b));
    });
  }

  Future<int?> _pickTimeStep({
    required int currentMinutes,
    required int minMinutes,
  }) async {
    final options = _timeStepOptions.where((m) => m >= minMinutes).toList();
    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: SizedBox(
            height: 320,
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (_, idx) {
                final m = options[idx];
                final selected = m == currentMinutes;
                return ListTile(
                  title: Text(
                    ScheduleTimeWindow.formatMinutes(m),
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.forestGreen
                          : AppColors.bodyText,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.forestGreen,
                        )
                      : null,
                  onTap: () => Navigator.pop(ctx, m),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _copyDayToAll(int sourceWeekday) {
    final sourceWindows = _weeklyRules[sourceWeekday] ?? const [];
    setState(() {
      for (final wd in _orderedWeekdays) {
        _weeklyRules[wd] = sourceWindows
            .map(
              (w) => ScheduleTimeWindow(
                startMinutes: w.startMinutes,
                endMinutes: w.endMinutes,
              ),
            )
            .toList();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Jam hari ${_weekdayLabels[sourceWeekday]} disalin ke semua hari.',
        ),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  /// Mengembalikan `true` jika pengguna memilih menimpa jadwal lama (`overwrite`),
  /// atau `false` jika memilih mempertahankan jadwal lama.
  Future<bool> _showOverlapDialog(
    List<CounselingSchedule> conflicts, {
    required bool savedNonConflicting,
  }) async {
    final preview = conflicts.take(5).toList();
    final overwrite = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.warmIvory,
          title: const Text('Jadwal Bentrok Terdeteksi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                savedNonConflicting
                    ? 'Jadwal yang tidak bentrok sudah disimpan. Untuk slot yang beririsan berikut, pilih tindakanmu:'
                    : 'Ditemukan jadwal yang beririsan dengan jadwal lama. Pilih tindakanmu:',
              ),
              const SizedBox(height: 10),
              ...preview.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${_formatDate(c.startAt)} (${c.timeSlotLabel})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.errorRed,
                    ),
                  ),
                ),
              ),
              if (conflicts.length > preview.length)
                Text(
                  '...dan ${conflicts.length - preview.length} jadwal bentrok lainnya.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Pertahankan Lama',
                style: TextStyle(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Timpa Data Baru',
                style: TextStyle(
                  color: AppColors.errorRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
    return overwrite == true;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final hasAnyWindow = _weeklyRules.values.any((list) => list.isNotEmpty);
    if (!hasAnyWindow) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aktifkan minimal 1 hari dan rentang jam praktik.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final parsedPrice = int.tryParse(_priceController.text.trim()) ?? 0;
    if (parsedPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga default per sesi harus lebih dari 0.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final template = CounselorScheduleTemplate(
      id: 'tpl-${DateTime.now().millisecondsSinceEpoch}',
      counselorId: widget.counselor.id,
      title: _titleController.text.trim(),
      durationMinutes: _durationMinutes,
      defaultPrice: parsedPrice,
      repeatType: _repeatType,
      startDate: _startDate,
      endDate: _repeatType == ScheduleRepeatType.untilDate ? _endDate : null,
      weeklyRules: _weeklyRules,
      isSaved: _isSaved,
    );

    try {
      final created = await widget.counselingService
          .createSchedulesFromTemplate(
            template: template,
            excludedDates: _excludedDates,
            overwriteConflicts: false,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${created.length} slot sesi berhasil dibuat.'),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context, true);
    } on ScheduleOverlapException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      // Cek apakah ada slot non-bentrok yang sudah masuk ke kalender
      final currentSchedules = await widget.counselingService
          .getCounselorSchedules(widget.counselor.id);
      final savedNonConflicting = currentSchedules.any(
        (s) => s.templateId == template.id,
      );
      if (!mounted) return;

      final shouldOverwrite = await _showOverlapDialog(
        e.conflicts,
        savedNonConflicting: savedNonConflicting,
      );
      if (!mounted) return;
      if (!shouldOverwrite) {
        if (savedNonConflicting) {
          Navigator.pop(context, true);
        }
        return;
      }

      setState(() => _isSubmitting = true);
      final overwritten = await widget.counselingService
          .createSchedulesFromTemplate(
            template: template,
            excludedDates: _excludedDates,
            overwriteConflicts: true,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Jadwal diperbarui (${overwritten.length} slot tersimpan).',
          ),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context, true);
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.errorRed),
      );
    }
  }

  Widget _buildSectionTitle(TextTheme textTheme, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.forestGreen,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TeduhLoadingOverlay(
      isLoading: _isSubmitting,
      message: 'Membuat jadwal...',
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: 'Simpan Jadwal',
          isDisabled: _isSubmitting,
          onPressed: _submit,
        ),
        body: Column(
          children: [
            const TeduhScrollHeader(
              title: 'Buat Jadwal Konseling',
              scrollProgress: 1.0,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),
            Expanded(
              child: ColoredBox(
                color: AppColors.warmIvory,
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    children: [
                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle(
                              textTheme,
                              'Nama Jadwal / Preset',
                            ),
                            TeduhTextField(
                              controller: _titleController,
                              hintText: 'Mis. Jadwal Reguler Weekday',
                              maxLength: 50,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Wajib diisi.'
                                  : null,
                            ),
                            const SizedBox(height: 14),

                            _buildSectionTitle(
                              textTheme,
                              'Harga Default per Sesi (Rp)',
                            ),
                            TeduhTextField(
                              controller: _priceController,
                              hintText: 'Contoh: 250000',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (v) {
                                final n = int.tryParse((v ?? '').trim());
                                if (n == null || n <= 0) {
                                  return 'Masukkan nominal yang valid.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            _buildSectionTitle(
                              textTheme,
                              'Durasi per Sesi (Kelipatan 30 Menit)',
                            ),
                            DropdownButtonFormField<int>(
                              initialValue: _durationMinutes,
                              items: CounselorScheduleTemplate
                                  .durationStepOptions
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m,
                                      child: Text('$m menit'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _durationMinutes = val);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle(textTheme, 'Pengulangan Jadwal'),
                            DropdownButtonFormField<ScheduleRepeatType>(
                              initialValue: _repeatType,
                              items: ScheduleRepeatType.values
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _repeatType = val);
                                }
                              },
                            ),
                            if (_repeatType ==
                                ScheduleRepeatType.weeklyForever) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Slot dibuat otomatis untuk 12 minggu ke depan dan diperpanjang rutin tiap akhir bulan.',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),

                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildSectionTitle(
                                        textTheme,
                                        'Tanggal Mulai',
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () =>
                                            _pickDate(isStart: true),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(
                                            double.infinity,
                                            44,
                                          ),
                                          foregroundColor:
                                              AppColors.forestGreen,
                                        ),
                                        icon: const Icon(
                                          Icons.calendar_today_outlined,
                                          size: 16,
                                        ),
                                        label: Text(_formatDate(_startDate)),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_repeatType ==
                                    ScheduleRepeatType.untilDate) ...[
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildSectionTitle(
                                          textTheme,
                                          'Sampai Tanggal',
                                        ),
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              _pickDate(isStart: false),
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(
                                              double.infinity,
                                              44,
                                            ),
                                            foregroundColor:
                                                AppColors.forestGreen,
                                          ),
                                          icon: const Icon(
                                            Icons.event_outlined,
                                            size: 16,
                                          ),
                                          label: Text(_formatDate(_endDate)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ketersediaan Mingguan',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Atur jam praktik per hari. Gunakan ikon salin untuk menyamakan ke semua hari.',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.mutedText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ..._orderedWeekdays.map(
                              (wd) => _buildWeekdayRow(wd, textTheme),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Tanggal Libur (Opsional)',
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _addExcludedDate,
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text('Tambah'),
                                ),
                              ],
                            ),
                            if (_excludedDates.isEmpty)
                              Text(
                                'Belum ada tanggal libur yang dikecualikan.',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.mutedText,
                                ),
                              )
                            else
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: _excludedDates.map((d) {
                                  return InputChip(
                                    label: Text(_formatDate(d)),
                                    backgroundColor: AppColors.warmIvory,
                                    onDeleted: () => setState(
                                      () => _excludedDates.remove(d),
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeTrackColor: AppColors.forestGreen,
                          title: Text(
                            'Simpan sebagai Preset',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Tampilkan di daftar Preset Tersimpan agar mudah dikelola atau dihapus secara massal.',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.mutedText,
                            ),
                          ),
                          value: _isSaved,
                          onChanged: (val) => setState(() => _isSaved = val),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekdayRow(int weekday, TextTheme textTheme) {
    final windows = _weeklyRules[weekday] ?? [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 38,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                _weekdayLabels[weekday]!,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.forestGreen,
                ),
              ),
            ),
          ),
          Expanded(
            child: windows.isEmpty
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Tidak tersedia',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedText,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Aktifkan hari ini',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          setState(() {
                            _weeklyRules[weekday] = [
                              const ScheduleTimeWindow(
                                startMinutes: 9 * 60,
                                endMinutes: 12 * 60,
                              ),
                            ];
                          });
                        },
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 20,
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: List.generate(windows.length, (i) {
                      final w = windows[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i == windows.length - 1 ? 0 : 6,
                        ),
                        child: Row(
                          children: [
                            _buildTimeChip(
                              label: w.formattedStart,
                              onTap: () async {
                                final picked = await _pickTimeStep(
                                  currentMinutes: w.startMinutes,
                                  minMinutes: 6 * 60,
                                );
                                if (picked == null) return;
                                setState(() {
                                  final nextEnd = w.endMinutes <= picked
                                      ? (picked + _durationMinutes).clamp(
                                          6 * 60,
                                          22 * 60,
                                        )
                                      : w.endMinutes;
                                  windows[i] = w.copyWith(
                                    startMinutes: picked,
                                    endMinutes: nextEnd,
                                  );
                                });
                              },
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Text('–'),
                            ),
                            _buildTimeChip(
                              label: w.formattedEnd,
                              onTap: () async {
                                final picked = await _pickTimeStep(
                                  currentMinutes: w.endMinutes,
                                  minMinutes: w.startMinutes + 30,
                                );
                                if (picked == null) return;
                                setState(() {
                                  windows[i] = w.copyWith(endMinutes: picked);
                                });
                              },
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Hapus rentang jam',
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 30,
                                minHeight: 30,
                              ),
                              onPressed: () =>
                                  setState(() => windows.removeAt(i)),
                              icon: const Icon(
                                Icons.block_rounded,
                                size: 18,
                                color: AppColors.mutedText,
                              ),
                            ),
                            if (i == 0) ...[
                              IconButton(
                                tooltip: 'Tambah sesi di hari ini',
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 30,
                                  minHeight: 30,
                                ),
                                onPressed: () {
                                  setState(() {
                                    final lastEnd = windows.last.endMinutes;
                                    final nextStart = (lastEnd + 60).clamp(
                                      6 * 60,
                                      20 * 60,
                                    );
                                    final nextEnd = (nextStart + 120).clamp(
                                      nextStart + 30,
                                      22 * 60,
                                    );
                                    windows.add(
                                      ScheduleTimeWindow(
                                        startMinutes: nextStart,
                                        endMinutes: nextEnd,
                                      ),
                                    );
                                  });
                                },
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 18,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Salin ke semua hari',
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 30,
                                  minHeight: 30,
                                ),
                                onPressed: () => _copyDayToAll(weekday),
                                icon: const Icon(
                                  Icons.copy_all_rounded,
                                  size: 18,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeChip({required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.warmIvory,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.forestGreen.withValues(alpha: 0.25),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.forestGreen,
          ),
        ),
      ),
    );
  }
}
