/// Bottom sheet detail & penyuntingan 1 slot jadwal konseling yang masih terbuka.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/app_date_formatter.dart';
import '../../../../core/l10n/app_i18n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/counseling/counseling_schedule.dart';
import '../../../../models/counseling/counselor_schedule_template.dart';
import '../../../../services/counseling_service.dart';
import '../../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../../widgets/display/pill.dart';
import '../../../../widgets/inputs/teduh_text_field.dart';
import 'schedule_week_grid.dart';

Future<bool> showScheduleSlotDetailSheet(
  BuildContext context, {
  required CounselingSchedule schedule,
  required CounselingService counselingService,
  CounselorScheduleTemplate? template,
}) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.warmIvory,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ScheduleSlotDetailSheet(
      schedule: schedule,
      counselingService: counselingService,
      template: template,
    ),
  );
  return changed == true;
}

class _ScheduleSlotDetailSheet extends StatefulWidget {
  final CounselingSchedule schedule;
  final CounselingService counselingService;
  final CounselorScheduleTemplate? template;

  const _ScheduleSlotDetailSheet({
    required this.schedule,
    required this.counselingService,
    this.template,
  });

  @override
  State<_ScheduleSlotDetailSheet> createState() =>
      _ScheduleSlotDetailSheetState();
}

class _ScheduleSlotDetailSheetState extends State<_ScheduleSlotDetailSheet> {
  late final TextEditingController _priceController;
  late final List<int> _timeOptions;
  late int _startMinutes;
  late int _endMinutes;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: widget.schedule.price.toString(),
    );
    _startMinutes =
        widget.schedule.startAt.hour * 60 + widget.schedule.startAt.minute;
    _endMinutes =
        widget.schedule.endAt.hour * 60 + widget.schedule.endAt.minute;
    _timeOptions = List.generate(
      (ScheduleWeekGrid.endHour - ScheduleWeekGrid.startHour) * 2 + 1,
      (i) => ScheduleWeekGrid.startHour * 60 + i * 30,
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  String _dateLabel(BuildContext context) => AppDateFormatter.formatWeekdayDate(
    widget.schedule.startAt,
    context: context,
  );

  Future<void> _deleteSlot() async {
    final ok = await TeduhConfirmDialog.show(
      context,
      title: context.tr('jadwal_slot_hapus_judul'),
      message: context.tr(
        'jadwal_slot_hapus_pesan',
        params: {
          'date': _dateLabel(context),
          'time': widget.schedule.timeSlotLabel,
        },
      ),
      confirmLabel: context.tr('jadwal_slot_hapus_tombol'),
      isDestructive: true,
    );
    if (!ok || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await widget.counselingService.deleteIndividualSchedule(
        widget.schedule.id,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = context.tr('konselor_galat_aksi');
      });
    }
  }

  Future<void> _saveSlot() async {
    final parsedPrice = int.tryParse(_priceController.text.trim());
    if (parsedPrice == null || parsedPrice <= 0) {
      setState(() => _errorMessage = context.tr('jadwal_slot_galat_harga'));
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final base = widget.schedule.startAt;
      final newStart = DateTime(
        base.year,
        base.month,
        base.day,
        _startMinutes ~/ 60,
        _startMinutes % 60,
      );
      final newEnd = DateTime(
        base.year,
        base.month,
        base.day,
        _endMinutes ~/ 60,
        _endMinutes % 60,
      );

      await widget.counselingService.updateIndividualSchedule(
        scheduleId: widget.schedule.id,
        startAt: newStart,
        endAt: newEnd,
        price: parsedPrice,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ScheduleOverlapException {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = context.tr('jadwal_slot_galat_bentrok');
      });
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = context.tr('konselor_galat_aksi');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dateLabel = _dateLabel(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.forestGreen.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('jadwal_slot_judul'),
                  style: textTheme.titleLarge,
                ),
                Pill(
                  label: CounselingScheduleStatus.available.localizedLabel(
                    context,
                  ),
                  backgroundColor: AppColors.softMint,
                  foregroundColor: AppColors.forestGreen,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$dateLabel${widget.template != null ? ' • ${widget.template!.title}' : ''}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
            ),
            const SizedBox(height: 18),

            Text(
              context.tr('jadwal_slot_jam'),
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _timeOptions.contains(_startMinutes)
                        ? _startMinutes
                        : _timeOptions.first,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    items: _timeOptions
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(ScheduleTimeWindow.formatMinutes(m)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() {
                        _errorMessage = null;
                        _startMinutes = val;
                        if (_endMinutes <= _startMinutes) {
                          _endMinutes = (_startMinutes + 60).clamp(
                            ScheduleWeekGrid.startHour * 60,
                            ScheduleWeekGrid.endHour * 60,
                          );
                        }
                      });
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text('–'),
                ),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _timeOptions.contains(_endMinutes)
                        ? _endMinutes
                        : _timeOptions.last,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    items: _timeOptions
                        .where((m) => m > _startMinutes)
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(ScheduleTimeWindow.formatMinutes(m)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _errorMessage = null;
                          _endMinutes = val;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Text(
              context.tr('jadwal_slot_harga'),
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 6),
            TeduhTextField(
              controller: _priceController,
              hintText: context.tr('profil_edit_hint_tarif'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) {
                if (_errorMessage != null) {
                  setState(() => _errorMessage = null);
                }
              },
              helperText: context.tr('jadwal_slot_harga_helper'),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.errorRed.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.errorRed.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: AppColors.errorRed,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.errorRed,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _deleteSlot,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.errorRed,
                      side: const BorderSide(color: AppColors.errorRed),
                      minimumSize: const Size(0, 46),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(context.tr('jadwal_slot_hapus_tombol')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveSlot,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                    ),
                    child: Text(
                      context.tr(
                        _isSaving
                            ? 'jadwal_slot_menyimpan'
                            : 'jadwal_slot_simpan_tombol',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
