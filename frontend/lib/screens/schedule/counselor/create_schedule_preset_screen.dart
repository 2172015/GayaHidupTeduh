/// Halaman pembuatan / penyuntingan grup jadwal mingguan konselor.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_date_formatter.dart';
import '../../../core/l10n/app_i18n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_schedule.dart';
import '../../../models/counseling/counselor_detail.dart';
import '../../../models/counseling/counselor_schedule_template.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/counseling_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/inputs/teduh_text_field.dart';
import '../../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import 'widgets/saved_preset_picker_card.dart';
import 'widgets/schedule_overlap_dialog.dart';
import 'widgets/weekly_availability_card.dart';

class CreateSchedulePresetScreen extends StatefulWidget {
  final UserProfile counselor;
  final CounselingService counselingService;

  /// Jika diisi, layar berjalan dalam mode Ubah Grup Jadwal.
  final CounselorScheduleTemplate? editingTemplate;

  const CreateSchedulePresetScreen({
    super.key,
    required this.counselor,
    required this.counselingService,
    this.editingTemplate,
  });

  @override
  State<CreateSchedulePresetScreen> createState() =>
      _CreateSchedulePresetScreenState();
}

class _CreateSchedulePresetScreenState
    extends State<CreateSchedulePresetScreen> {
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
  List<CounselorScheduleTemplate> _savedPresets = [];
  String? _selectedPresetId;

  bool get _isEditMode => widget.editingTemplate != null;

  bool get _willOverwriteSavedPreset {
    if (!_isSaved) return false;
    final typed = _titleController.text.trim().toLowerCase();
    if (typed.isEmpty) return false;
    return _savedPresets.any(
      (p) =>
          p.id != widget.editingTemplate?.id &&
          p.title.trim().toLowerCase() == typed,
    );
  }

  @override
  void initState() {
    super.initState();
    final editing = widget.editingTemplate;
    final defaultFee = (editing != null && editing.defaultPrice > 0)
        ? editing.defaultPrice
        : (widget.counselor.counselorDetail?.feePerSession ?? 150000);

    _priceController = TextEditingController(text: defaultFee.toString());

    if (editing != null) {
      _titleController.text = editing.title;
      _durationMinutes =
          CounselorScheduleTemplate.durationStepOptions.contains(
            editing.durationMinutes,
          )
          ? editing.durationMinutes
          : 60;
      _repeatType = editing.repeatType;
      final today = DateTime.now();
      final minStart = DateTime(today.year, today.month, today.day);
      _startDate = editing.startDate.isBefore(minStart)
          ? minStart
          : editing.startDate;
      _endDate = editing.endDate ?? _startDate.add(const Duration(days: 30));
      _isSaved = editing.isSaved;
      _weeklyRules = _cloneRulesOrDefault(editing.weeklyRules);
    } else {
      _weeklyRules = _defaultWeekdayRules();
    }

    _loadSavedPresets();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Map<int, List<ScheduleTimeWindow>> _defaultWeekdayRules() => {
    for (final wd in WeeklyAvailabilityCard.orderedWeekdays)
      wd: (wd >= 1 && wd <= 5)
          ? [
              const ScheduleTimeWindow(
                startMinutes: 9 * 60,
                endMinutes: 12 * 60,
              ),
            ]
          : <ScheduleTimeWindow>[],
  };

  Map<int, List<ScheduleTimeWindow>> _cloneRulesOrDefault(
    Map<int, List<ScheduleTimeWindow>> source,
  ) {
    final hasAny = source.values.any((list) => list.isNotEmpty);
    if (!hasAny) return _defaultWeekdayRules();
    return {
      for (final wd in WeeklyAvailabilityCard.orderedWeekdays)
        wd: (source[wd] ?? const [])
            .map(
              (w) => ScheduleTimeWindow(
                startMinutes: w.startMinutes,
                endMinutes: w.endMinutes,
              ),
            )
            .toList(),
    };
  }

  Future<void> _loadSavedPresets() async {
    try {
      final presets = await widget.counselingService.getSavedScheduleTemplates(
        widget.counselor.id,
      );
      if (!mounted) return;
      setState(() => _savedPresets = presets);
    } catch (e) {
      debugPrint('CreateSchedulePresetScreen loadSavedPresets error: $e');
    }
  }

  void _applySavedPreset(CounselorScheduleTemplate preset) {
    setState(() {
      _selectedPresetId = preset.id;
      _titleController.text = preset.title;
      if (preset.defaultPrice > 0) {
        _priceController.text = preset.defaultPrice.toString();
      }
      if (CounselorScheduleTemplate.durationStepOptions.contains(
        preset.durationMinutes,
      )) {
        _durationMinutes = preset.durationMinutes;
      }
      _repeatType = preset.repeatType;
      _weeklyRules = _cloneRulesOrDefault(preset.weeklyRules);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            'jadwal_preset_diterapkan',
            params: {'title': preset.title},
          ),
        ),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  Future<void> _deleteSelectedPreset() async {
    final targetId = _selectedPresetId;
    if (targetId == null) return;
    final preset = _savedPresets.where((p) => p.id == targetId).firstOrNull;
    if (preset == null) return;

    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr(
        'jadwal_preset_hapus_judul',
        params: {'title': preset.title},
      ),
      message: context.tr('jadwal_preset_hapus_pesan'),
      confirmLabel: context.tr('jadwal_preset_hapus_tombol'),
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      await widget.counselingService.removeSavedPreset(preset.id);
      if (!mounted) return;
      setState(() {
        _savedPresets.removeWhere((p) => p.id == preset.id);
        _selectedPresetId = null;
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'jadwal_preset_hapus_sukses',
              params: {'title': preset.title},
            ),
          ),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    } catch (e) {
      debugPrint('CreateSchedulePresetScreen removeSavedPreset error: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konselor_galat_aksi')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final hasAnyWindow = _weeklyRules.values.any((list) => list.isNotEmpty);
    if (!hasAnyWindow) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('jadwal_form_galat_hari')),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final parsedPrice = int.tryParse(_priceController.text.trim()) ?? 0;
    if (parsedPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('jadwal_form_galat_harga')),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final template = CounselorScheduleTemplate(
      id:
          widget.editingTemplate?.id ??
          'tpl-${DateTime.now().millisecondsSinceEpoch}',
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
      final created = _isEditMode
          ? await widget.counselingService.updateScheduleGroup(
              template: template,
              excludedDates: _excludedDates,
              overwriteConflicts: false,
            )
          : await widget.counselingService.createSchedulesFromTemplate(
              template: template,
              excludedDates: _excludedDates,
              overwriteConflicts: false,
            );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              _isEditMode
                  ? 'jadwal_form_sukses_ubah'
                  : 'jadwal_form_sukses_buat',
              params: {'count': created.length},
            ),
          ),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context, true);
    } on ScheduleOverlapException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      final savedNonConflicting = e.savedCount > 0;
      final shouldOverwrite = await showScheduleOverlapDialog(
        context,
        conflicts: e.conflicts,
        savedNonConflicting: savedNonConflicting,
      );
      if (!mounted) return;
      if (!shouldOverwrite) {
        if (savedNonConflicting || _isEditMode) {
          Navigator.pop(context, true);
        }
        return;
      }

      setState(() => _isSubmitting = true);
      try {
        final targetTemplate = e.templateId != null
            ? template.copyWith(id: e.templateId)
            : template;
        final overwritten = await widget.counselingService
            .createSchedulesFromTemplate(
              template: targetTemplate,
              excludedDates: _excludedDates,
              overwriteConflicts: true,
            );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'jadwal_form_sukses_ubah',
                params: {'count': overwritten.length + e.savedCount},
              ),
            ),
            backgroundColor: AppColors.forestGreen,
          ),
        );
        Navigator.pop(context, true);
      } catch (err) {
        debugPrint('CreateSchedulePresetScreen overwrite error: $err');
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('konselor_galat_aksi')),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.errorRed),
      );
    } catch (e) {
      debugPrint('CreateSchedulePresetScreen submit error: $e');
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('konselor_galat_aksi')),
          backgroundColor: AppColors.errorRed,
        ),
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
      message: context.tr('jadwal_form_loading'),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: context.tr(
            _isEditMode
                ? 'jadwal_form_tombol_perbarui'
                : 'jadwal_form_tombol_simpan',
          ),
          isDisabled: _isSubmitting,
          onPressed: _submit,
        ),
        body: Column(
          children: [
            TeduhScrollHeader(
              title: context.tr(
                _isEditMode ? 'jadwal_edit_judul' : 'jadwal_buat_judul',
              ),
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
                      if (_isEditMode) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.softMint.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.forestGreen.withValues(
                                alpha: 0.22,
                              ),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.forestGreen,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  context.tr('jadwal_edit_info_banner'),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.forestGreen,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ] else if (_savedPresets.isNotEmpty) ...[
                        SavedPresetPickerCard(
                          presets: _savedPresets,
                          selectedPresetId: _selectedPresetId,
                          isBusy: _isSubmitting,
                          onSelectPreset: _applySavedPreset,
                          onDeleteSelected: _deleteSelectedPreset,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Kartu Informasi Dasar: Nama Grup, Harga & Durasi
                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle(
                              textTheme,
                              context.tr('jadwal_form_nama'),
                            ),
                            TeduhTextField(
                              controller: _titleController,
                              hintText: context.tr('jadwal_form_nama_hint'),
                              maxLength: 50,
                              onChanged: (_) => setState(() {}),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? context.tr('val_wajib_diisi')
                                  : null,
                            ),
                            const SizedBox(height: 14),

                            _buildSectionTitle(
                              textTheme,
                              context.tr('jadwal_form_harga'),
                            ),
                            TeduhTextField(
                              controller: _priceController,
                              hintText: context.tr('profil_edit_hint_tarif'),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (v) {
                                final n = int.tryParse((v ?? '').trim());
                                if (n == null || n <= 0) {
                                  return context.tr('profil_edit_galat_tarif');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            _buildSectionTitle(
                              textTheme,
                              context.tr('jadwal_form_durasi'),
                            ),
                            DropdownButtonFormField<int>(
                              initialValue: _durationMinutes,
                              items: CounselorScheduleTemplate
                                  .durationStepOptions
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m,
                                      child: Text(
                                        context.tr(
                                          'jadwal_form_menit',
                                          params: {'min': m},
                                        ),
                                      ),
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

                      // Kartu Pengulangan & Rentang Tanggal
                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle(
                              textTheme,
                              context.tr('jadwal_form_ulang'),
                            ),
                            DropdownButtonFormField<ScheduleRepeatType>(
                              initialValue: _repeatType,
                              items: ScheduleRepeatType.values
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t.localizedLabel(context)),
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
                                context.tr('jadwal_form_ulang_forever_desc'),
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
                                        context.tr('jadwal_form_tgl_mulai'),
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
                                        label: Text(
                                          AppDateFormatter.formatShortDate(
                                            _startDate,
                                            context: context,
                                          ),
                                        ),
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
                                          context.tr('jadwal_form_tgl_sampai'),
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
                                          label: Text(
                                            AppDateFormatter.formatShortDate(
                                              _endDate,
                                              context: context,
                                            ),
                                          ),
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

                      // Kartu Ketersediaan Mingguan (terpisah)
                      WeeklyAvailabilityCard(
                        weeklyRules: _weeklyRules,
                        durationMinutes: _durationMinutes,
                        onRulesChanged: (updated) =>
                            setState(() => _weeklyRules = updated),
                      ),
                      const SizedBox(height: 16),

                      // Kartu Tanggal Libur
                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  context.tr('jadwal_form_libur_judul'),
                                  style: textTheme.titleSmall?.copyWith(
                                    color: AppColors.forestGreen,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _addExcludedDate,
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: Text(
                                    context.tr('jadwal_form_libur_tambah'),
                                  ),
                                ),
                              ],
                            ),
                            if (_excludedDates.isEmpty)
                              Text(
                                context.tr('jadwal_form_libur_kosong'),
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
                                    label: Text(
                                      AppDateFormatter.formatShortDate(
                                        d,
                                        context: context,
                                      ),
                                    ),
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

                      // Kartu Simpan sebagai Preset (+ deteksi overwrite)
                      DefaultCard(
                        backgroundColor: AppColors.pureWhite,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeTrackColor: AppColors.forestGreen,
                              title: Text(
                                context.tr('jadwal_form_simpan_preset'),
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                context.tr('jadwal_form_simpan_preset_sub'),
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.mutedText,
                                ),
                              ),
                              value: _isSaved,
                              onChanged: (val) =>
                                  setState(() => _isSaved = val),
                            ),
                            if (_willOverwriteSavedPreset) ...[
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.softMint.withValues(
                                    alpha: 0.55,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.sync_rounded,
                                      size: 16,
                                      color: AppColors.forestGreen,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        context.tr(
                                          'jadwal_preset_overwrite_hint',
                                        ),
                                        style: textTheme.labelSmall?.copyWith(
                                          color: AppColors.forestGreen,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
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
}
