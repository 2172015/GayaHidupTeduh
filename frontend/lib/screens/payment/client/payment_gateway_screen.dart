/// Halaman instruksi pembayaran Midtrans Core API (BCA VA / QRIS),
/// countdown aktual 15 menit dari `expires_at`, dan sinkronisasi status Realtime.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/common/payment_instruction.dart';
import '../../../models/common/payment_method_type.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/counseling/counselor_detail.dart';
import '../../../services/payment_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';

class PaymentGatewayScreen extends StatefulWidget {
  final CounselingBooking booking;
  final PaymentInstruction? initialInstruction;
  final PaymentService? paymentService;

  const PaymentGatewayScreen({
    super.key,
    required this.booking,
    this.initialInstruction,
    this.paymentService,
  });

  @override
  State<PaymentGatewayScreen> createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  static const double _collapseDistance = 135.0;

  late final PaymentService _paymentService;
  final ScrollController _scrollController = ScrollController();

  PaymentInstruction? _instruction;
  int _remainingSeconds = 0;
  Timer? _timer;
  VoidCallback? _unsubscribeRealtime;
  double _scrollProgress = 0.0;
  bool _isLoadingInstruction = true;
  bool _isVerifying = false;
  bool _hasCompletedFlow = false;
  String? _loadError;

  int get _effectiveTotal =>
      _instruction?.totalPayment ?? widget.booking.payableAmount;

  PaymentMethodType get _effectiveMethod =>
      _instruction?.paymentMethod ?? widget.booking.paymentMethod;

  String get _displayOrderId =>
      _instruction?.transactionId ??
      widget.booking.transactionId ??
      widget.booking.sessionId;

  @override
  void initState() {
    super.initState();
    _paymentService = widget.paymentService ?? SupabasePaymentService();
    _scrollController.addListener(_onScroll);

    if (widget.initialInstruction != null) {
      _applyInstruction(widget.initialInstruction!);
    } else {
      _loadInstruction();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nextProgress = (_scrollController.offset / _collapseDistance).clamp(
      0.0,
      1.0,
    );
    if ((nextProgress - _scrollProgress).abs() > 0.01) {
      setState(() => _scrollProgress = nextProgress);
    }
  }

  @override
  void dispose() {
    _unsubscribeRealtime?.call();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadInstruction() async {
    setState(() {
      _isLoadingInstruction = true;
      _loadError = null;
    });
    try {
      final instruction = await _paymentService
          .getOrChargeInstructionForBooking(widget.booking);
      if (!mounted) return;
      _applyInstruction(instruction);
    } catch (e) {
      debugPrint('PaymentGatewayScreen load instruction error: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingInstruction = false;
        _loadError = context.tr('payment_galat_muat_instruksi');
      });
    }
  }

  void _applyInstruction(PaymentInstruction instruction) {
    if (instruction.isPaid) {
      _handlePaidAndRedirect();
      return;
    }
    if (instruction.isCancelledOrExpired) {
      _handleExpiredOrCancelled();
      return;
    }

    setState(() {
      _instruction = instruction;
      _remainingSeconds = instruction.remainingSeconds;
      _isLoadingInstruction = false;
      _loadError = null;
    });

    _startCountdown(instruction.expiresAt);
    _startRealtimeListener(instruction.transactionId);
  }

  void _startCountdown(DateTime expiresAt) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final remaining = expiresAt.difference(DateTime.now()).inSeconds;
      if (remaining > 0) {
        setState(() => _remainingSeconds = remaining);
      } else {
        _timer?.cancel();
        setState(() => _remainingSeconds = 0);
        _onTimerElapsed();
      }
    });
  }

  void _startRealtimeListener(String transactionId) {
    _unsubscribeRealtime?.call();
    _unsubscribeRealtime = _paymentService.subscribeToTransactionStatus(
      transactionId: transactionId,
      onStatusChanged: (status) {
        if (!mounted || _hasCompletedFlow) return;
        if (status == 'paid') {
          _handlePaidAndRedirect();
        } else if (status == 'cancelled' || status == 'failed') {
          _handleExpiredOrCancelled();
        }
      },
    );
  }

  Future<void> _onTimerElapsed() async {
    if (_hasCompletedFlow) return;
    final trxId = _instruction?.transactionId;
    if (trxId != null && trxId.isNotEmpty) {
      try {
        final status = await _paymentService.syncPaymentStatus(trxId);
        if (!mounted) return;
        if (status == 'paid') {
          _handlePaidAndRedirect();
          return;
        }
      } catch (_) {}
    }
    await _paymentService.expireOverduePendingTransactions();
    if (mounted) _handleExpiredOrCancelled();
  }

  void _handlePaidAndRedirect() {
    if (_hasCompletedFlow || !mounted) return;
    _hasCompletedFlow = true;
    _timer?.cancel();
    _unsubscribeRealtime?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('payment_sukses')),
        backgroundColor: AppColors.forestGreen,
      ),
    );
    AppNavigator.toCounseling(context);
  }

  void _handleExpiredOrCancelled() {
    if (_hasCompletedFlow || !mounted) return;
    _hasCompletedFlow = true;
    _timer?.cancel();
    _unsubscribeRealtime?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('payment_kedaluwarsa')),
        backgroundColor: AppColors.errorRed,
      ),
    );
    AppNavigator.toCounseling(context);
  }

  String get _formattedCountdown {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr('payment_salin_sukses', params: {'label': label}),
        ),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  Future<void> _verifyPaymentStatus() async {
    final trxId = _instruction?.transactionId ?? widget.booking.transactionId;
    if (trxId == null || trxId.isEmpty) return;

    setState(() => _isVerifying = true);
    try {
      final status = await _paymentService.syncPaymentStatus(trxId);
      if (!mounted) return;
      setState(() => _isVerifying = false);

      if (status == 'paid') {
        _handlePaidAndRedirect();
      } else if (status == 'cancelled' || status == 'failed') {
        _handleExpiredOrCancelled();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('payment_status_masih_pending')),
            backgroundColor: const Color(0xFF7D4B16),
          ),
        );
      }
    } catch (e) {
      debugPrint('PaymentGatewayScreen verify error: $e');
      if (!mounted) return;
      setState(() => _isVerifying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('payment_galat_verifikasi')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final formattedTotal = CounselorDetail.formatRupiah(_effectiveTotal);
    final isQris = _effectiveMethod == PaymentMethodType.qris;

    return TeduhLoadingOverlay(
      isLoading: _isVerifying,
      message: context.tr('payment_loading'),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: (_instruction != null && !_isLoadingInstruction)
            ? TeduhBottomActionBar.primary(
                label: context.tr('payment_tombol_cek'),
                isDisabled: _isVerifying,
                onPressed: _verifyPaymentStatus,
              )
            : null,
        body: Column(
          children: [
            TeduhScrollHeader(
              title: context.tr('payment_judul'),
              scrollProgress: _scrollProgress,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: ColoredBox(
                          color: AppColors.forestGreen,
                          child: TeduhScrollFadeSection(
                            scrollProgress: _scrollProgress,
                            child: DefaultHeroSection(
                              backgroundColor: AppColors.forestGreen,
                              title: formattedTotal,
                              titleStyle: textTheme.displaySmall,
                              subtitle: context.tr('payment_subjudul'),
                              statusPills: [
                                if (!_isLoadingInstruction &&
                                    _instruction != null)
                                  Pill(
                                    icon: Icons.timer_outlined,
                                    label: context.tr(
                                      'payment_batas_waktu',
                                      params: {'time': _formattedCountdown},
                                    ),
                                    backgroundColor: const Color(0xFFF5DFB5),
                                    foregroundColor: const Color(0xFF7D4B16),
                                    fontWeight: FontWeight.w700,
                                  ),
                                Pill(
                                  label: _displayOrderId,
                                  backgroundColor: AppColors.pureWhite
                                      .withValues(alpha: 0.16),
                                  foregroundColor: AppColors.pureWhite,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Container(
                            width: double.infinity,
                            color: AppColors.warmIvory,
                            padding: const EdgeInsets.only(top: 4, bottom: 28),
                            child: _isLoadingInstruction
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 72,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const CircularProgressIndicator(
                                          color: AppColors.forestGreen,
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          context.tr(
                                            'payment_memuat_instruksi',
                                          ),
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : _loadError != null
                                ? DefaultSection(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 48,
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.cloud_off_rounded,
                                            size: 38,
                                            color: AppColors.forestGreen,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            _loadError!,
                                            textAlign: TextAlign.center,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 12),
                                          OutlinedButton.icon(
                                            onPressed: _loadInstruction,
                                            icon: const Icon(
                                              Icons.refresh_rounded,
                                              size: 18,
                                            ),
                                            label: Text(
                                              context.tr('umum_muat_ulang'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      DefaultSection(
                                        padding: const EdgeInsets.fromLTRB(
                                          24,
                                          20,
                                          24,
                                          20,
                                        ),
                                        showBottomDivider: true,
                                        child: isQris
                                            ? _buildQrisCard(textTheme)
                                            : _buildBcaCard(
                                                textTheme,
                                                formattedTotal,
                                              ),
                                      ),
                                      DefaultSection(
                                        title: context.tr('payment_cara_bayar'),
                                        titleStyle: textTheme.titleLarge,
                                        padding: const EdgeInsets.fromLTRB(
                                          24,
                                          20,
                                          24,
                                          12,
                                        ),
                                        headerSpacing: 12,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: _buildInstructions(
                                            textTheme,
                                            isQris,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBcaCard(TextTheme textTheme, String formattedTotal) {
    final vaDisplay = _instruction?.formattedVaNumber ?? '-';
    final vaRaw = (_instruction?.vaNumber ?? '').replaceAll(RegExp(r'\s+'), '');

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                height: 24,
                child: Image.asset(
                  'assets/images/payment/Logo BCA.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Text(
                    'BCA',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF00529C),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'BCA Virtual Account',
                style: textTheme.titleMedium?.copyWith(fontSize: 16.5),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('payment_va_label'),
            style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  vaDisplay,
                  style: textTheme.headlineMedium?.copyWith(
                    fontSize: 21,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: vaRaw.isEmpty
                    ? null
                    : () => _copyToClipboard(
                        vaRaw,
                        context.tr('payment_va_salin_label'),
                      ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: Text(context.tr('payment_salin_tombol')),
              ),
            ],
          ),
          Divider(
            height: 26,
            color: AppColors.forestGreen.withValues(alpha: 0.14),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('payment_total_label'),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  Text(formattedTotal, style: textTheme.titleLarge),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: context.tr('payment_salin_tooltip'),
                    onPressed: () => _copyToClipboard(
                      _effectiveTotal.toString(),
                      context.tr('payment_nominal_salin_label'),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: AppColors.forestGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQrisCard(TextTheme textTheme) {
    final qrisUrl = _instruction?.qrisUrl?.trim() ?? '';
    final qrCopyPayload = qrisUrl.isNotEmpty
        ? qrisUrl
        : (_instruction?.qrString?.trim() ?? '');

    return DefaultCard(
      backgroundColor: AppColors.pureWhite,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(
            height: 28,
            child: Image.asset(
              'assets/images/payment/Logo QRIS.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Text(
                'QRIS',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: AppColors.forestGreen,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: 210,
            height: 210,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.16),
              ),
            ),
            child: qrisUrl.isNotEmpty
                ? Image.network(
                    qrisUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forestGreen,
                        ),
                      );
                    },
                    errorBuilder: (_, _, _) => const Center(
                      child: Icon(
                        Icons.qr_code_2_rounded,
                        size: 130,
                        color: AppColors.forestGreen,
                      ),
                    ),
                  )
                : const Center(
                    child: Icon(
                      Icons.qr_code_2_rounded,
                      size: 130,
                      color: AppColors.forestGreen,
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Text('GAYA HIDUP TEDUH', style: textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            'Order ID: $_displayOrderId',
            style: textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: qrCopyPayload.isEmpty
                  ? null
                  : () => _copyToClipboard(
                      qrCopyPayload,
                      context.tr('payment_salin_qris_label'),
                    ),
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(context.tr('payment_salin_qris_url')),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildInstructions(TextTheme textTheme, bool isQris) {
    final keys = isQris
        ? const [
            'payment_step_qris_1',
            'payment_step_qris_2',
            'payment_step_qris_3',
            'payment_step_qris_4',
            'payment_step_qris_5',
          ]
        : const [
            'payment_step_bca_1',
            'payment_step_bca_2',
            'payment_step_bca_3',
            'payment_step_bca_4',
            'payment_step_bca_5',
            'payment_step_bca_6',
          ];

    return keys
        .map(
          (key) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(context.tr(key), style: textTheme.bodyMedium),
          ),
        )
        .toList();
  }
}
