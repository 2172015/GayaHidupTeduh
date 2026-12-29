/// Overlay tombol floating (pojok kanan bawah, draggable) & panel pengatur tanggal demo.
/// Otomatis tidak dirender saat [AppClock.isActive] = false.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_clock.dart';

class DemoClockOverlay extends StatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  const DemoClockOverlay({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  @override
  State<DemoClockOverlay> createState() => _DemoClockOverlayState();
}

class _DemoClockOverlayState extends State<DemoClockOverlay> {
  static const List<String> _shortMonths = [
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

  // Posisi default: pojok kanan bawah di atas bottom navigation bar
  double _right = 16;
  double _bottom = 94;
  bool _isSheetOpen = false;

  String _formatShortDate(DateTime date) =>
      '${date.day} ${_shortMonths[date.month - 1]}';

  String _formatFullDate(DateTime date) {
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${_shortMonths[date.month - 1]} ${date.year} • $hh:$mm';
  }

  Future<void> _openClockSheet() async {
    if (!AppClock.isActive || _isSheetOpen) return;
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null) return;

    _isSheetOpen = true;
    try {
      await showModalBottomSheet<void>(
        context: navContext,
        isScrollControlled: true,
        backgroundColor: AppColors.warmIvory,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetCtx) => _DemoClockSheet(formatFullDate: _formatFullDate),
      );
    } finally {
      _isSheetOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppClock.isActive) return widget.child;

    return LayoutBuilder(
      builder: (context, constraints) {
        final safePadding = MediaQuery.paddingOf(context);
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;

        return ListenableBuilder(
          listenable: AppClock.instance,
          builder: (context, _) {
            final isSimulated = AppClock.isSimulated;
            final simNow = AppClock.now();
            final estWidth = isSimulated ? 116.0 : 46.0;
            const estHeight = 46.0;

            final minBottom = safePadding.bottom + 12;
            final maxBottom = (maxHeight - safePadding.top - estHeight - 12)
                .clamp(minBottom, maxHeight);
            final maxRight = (maxWidth - estWidth - 10).clamp(10.0, maxWidth);

            final clampedRight = _right.clamp(10.0, maxRight);
            final clampedBottom = _bottom.clamp(minBottom, maxBottom);

            return Stack(
              children: [
                widget.child,
                Positioned(
                  right: clampedRight,
                  bottom: clampedBottom,
                  child: Semantics(
                    button: true,
                    label: 'Mode Demo Tanggal',
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        setState(() {
                          _right = (_right - details.delta.dx).clamp(
                            10.0,
                            maxRight,
                          );
                          _bottom = (_bottom - details.delta.dy).clamp(
                            minBottom,
                            maxBottom,
                          );
                        });
                      },
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _openClockSheet,
                          borderRadius: BorderRadius.circular(24),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: estHeight,
                            padding: EdgeInsets.symmetric(
                              horizontal: isSimulated ? 12 : 11,
                            ),
                            decoration: BoxDecoration(
                              color: isSimulated
                                  ? const Color(0xFFD97706)
                                  : AppColors.forestGreen.withValues(
                                      alpha: 0.88,
                                    ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.pureWhite.withValues(
                                  alpha: 0.85,
                                ),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.22),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isSimulated
                                      ? Icons.fast_forward_rounded
                                      : Icons.calendar_month_rounded,
                                  size: 20,
                                  color: AppColors.pureWhite,
                                ),
                                if (isSimulated) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    _formatShortDate(simNow),
                                    style: const TextStyle(
                                      color: AppColors.pureWhite,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _DemoClockSheet extends StatelessWidget {
  final String Function(DateTime) formatFullDate;

  const _DemoClockSheet({required this.formatFullDate});

  Future<void> _pickManualDate(BuildContext context) async {
    final current = AppClock.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2030, 12, 31),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.forestGreen,
              onPrimary: AppColors.pureWhite,
              surface: AppColors.warmIvory,
              onSurface: AppColors.bodyText,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      await AppClock.instance.setSimulatedDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: AppClock.instance,
      builder: (context, _) {
        final clock = AppClock.instance;
        final isSimulated = AppClock.isSimulated;
        final simNow = AppClock.now();
        final realNow = DateTime.now();
        final delta = clock.dayDelta;
        final deltaLabel = delta == 0
            ? 'Hari Ini (Waktu Nyata)'
            : (delta > 0
                  ? '+$delta hari dari hari ini'
                  : '$delta hari dari hari ini');

        return Padding(
          padding: EdgeInsets.fromLTRB(22, 14, 22, 20 + bottomInset),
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isSimulated
                          ? const Color(0xFFFEF3C7)
                          : AppColors.softMint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.schedule_rounded,
                      size: 20,
                      color: isSimulated
                          ? const Color(0xFFB45309)
                          : AppColors.forestGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Simulasi Tanggal (Demo)',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.forestGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          clock.isServerSynced
                              ? 'Sinkron dengan server (public.app_now)'
                              : 'Mode lokal (jalankan 07_demo_clock.sql untuk sync server)',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.mutedText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (clock.isSyncing)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.forestGreen,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Kartu Info Tanggal Aktif vs Nyata
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSimulated
                        ? const Color(0xFFD97706).withValues(alpha: 0.45)
                        : AppColors.forestGreen.withValues(alpha: 0.14),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tanggal Aktif App',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.mutedText,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isSimulated
                                ? const Color(0xFFFEF3C7)
                                : AppColors.softMint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            deltaLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isSimulated
                                  ? const Color(0xFFB45309)
                                  : AppColors.forestGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatFullDate(simNow),
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Waktu perangkat asli: ${formatFullDate(realNow)}',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.mutedText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Tombol Pintas Cepat (-1 Hari & +1 Hari / Next Day)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: clock.isSyncing
                          ? null
                          : () => clock.shiftDays(-1),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.forestGreen,
                        side: BorderSide(
                          color: AppColors.forestGreen.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.chevron_left_rounded, size: 19),
                      label: const Text('-1 Hari'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: clock.isSyncing
                          ? null
                          : () => clock.shiftDays(1),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.forestGreen,
                        foregroundColor: AppColors.pureWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.chevron_right_rounded, size: 19),
                      label: const Text('Next Day (+1)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Pintasan Loncatan Skenario Demo
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickChip(
                    label: '+3 Hari (Mail 48j)',
                    onTap: clock.isSyncing ? null : () => clock.shiftDays(3),
                  ),
                  _QuickChip(
                    label: '+7 Hari (Streak)',
                    onTap: clock.isSyncing ? null : () => clock.shiftDays(7),
                  ),
                  _QuickChip(
                    label: 'Tgl 1 Bulan Depan',
                    onTap: clock.isSyncing
                        ? null
                        : () => clock.jumpToNextMonthStart(),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Pilih Manual & Reset
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: clock.isSyncing
                          ? null
                          : () => _pickManualDate(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.forestGreen,
                        side: const BorderSide(color: AppColors.forestGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      icon: const Icon(Icons.date_range_rounded, size: 18),
                      label: const Text('Pilih Tanggal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: (clock.isSyncing || !isSimulated)
                          ? null
                          : () => clock.reset(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.errorRed,
                        side: BorderSide(
                          color: isSimulated
                              ? AppColors.errorRed
                              : AppColors.errorRed.withValues(alpha: 0.25),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Reset Hari Ini'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.forestGreen.withValues(alpha: 0.22),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.forestGreen,
          ),
        ),
      ),
    );
  }
}
