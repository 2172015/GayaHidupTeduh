/// Halaman instruksi pembayaran (QRIS / BCA Virtual Account) dan verifikasi status.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/counseling/counselor_detail.dart';
import '../../../models/common/payment_method_type.dart';
import '../../../services/counseling_service.dart';
import '../../../widgets/cards/default_card.dart';
import '../../../widgets/display/pill.dart';
import '../../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../../widgets/sections/default_section.dart';

/// Layar gerbang pembayaran dengan batas waktu hitung mundur, informasi akun tujuan,
/// petunjuk pembayaran, serta tombol verifikasi transaksi.
class PaymentGatewayScreen extends StatefulWidget {
  /// Pemesanan yang sedang menunggu pembayaran.
  final CounselingBooking booking;

  /// Layanan data konseling.
  final CounselingService counselingService;

  /// Nominal akhir yang harus dibayar (setelah diskon voucher jika ada).
  final int? payableAmount;

  const PaymentGatewayScreen({
    super.key,
    required this.booking,
    required this.counselingService,
    this.payableAmount,
  });

  @override
  State<PaymentGatewayScreen> createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  static const double _collapseDistance = 135.0;
  static const String _vaNumber = '8077 0812 3456 7890';

  final ScrollController _scrollController = ScrollController();

  int _remainingSeconds = 899; // 14:59
  Timer? _timer;
  double _scrollProgress = 0.0;
  bool _isVerifying = false;

  int get _effectiveTotal => widget.payableAmount ?? widget.booking.totalAmount;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds -= 1);
      }
    });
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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _timer?.cancel();
    super.dispose();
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
        content: Text('$label berhasil disalin.'),
        backgroundColor: AppColors.forestGreen,
      ),
    );
  }

  Future<void> _verifyPaymentStatus() async {
    setState(() => _isVerifying = true);
    await widget.counselingService.confirmPayment(widget.booking.sessionId);
    if (!mounted) return;
    setState(() => _isVerifying = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pembayaran terverifikasi! Sesi konselingmu telah terjadwal.',
        ),
        backgroundColor: AppColors.forestGreen,
      ),
    );

    AppNavigator.toCounseling(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final formattedTotal = CounselorDetail.formatRupiah(_effectiveTotal);
    final isQris = widget.booking.paymentMethod == PaymentMethodType.qris;

    return TeduhLoadingOverlay(
      isLoading: _isVerifying,
      message: 'Memeriksa status pembayaran...',
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: 'Cek Status Pembayaran',
          isDisabled: _isVerifying,
          onPressed: _verifyPaymentStatus,
        ),
        body: Column(
          children: [
            // Header Forest Green Konsisten
            TeduhScrollHeader(
              title: 'Payment',
              scrollProgress: _scrollProgress,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),

            // Konten Utama
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return CustomScrollView(
                    controller: _scrollController,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      // Zona 1 (Forest Green): Hero Section Total Pembayaran & Countdown
                      SliverToBoxAdapter(
                        child: ColoredBox(
                          color: AppColors.forestGreen,
                          child: TeduhScrollFadeSection(
                            scrollProgress: _scrollProgress,
                            child: DefaultHeroSection(
                              backgroundColor: AppColors.forestGreen,
                              title: formattedTotal,
                              titleStyle: textTheme.displaySmall,
                              subtitle: 'Selesaikan pembayaran sesuai metode yang dipilih',
                              statusPills: [
                                Pill(
                                  icon: Icons.timer_outlined,
                                  label: 'Batas waktu $_formattedCountdown',
                                  backgroundColor: const Color(0xFFF5DFB5),
                                  foregroundColor: const Color(0xFF7D4B16),
                                  fontWeight: FontWeight.w700,
                                ),
                                Pill(
                                  label: widget.booking.sessionId,
                                  backgroundColor: AppColors.pureWhite
                                      .withValues(alpha: 0.16),
                                  foregroundColor: AppColors.pureWhite,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Zona 2 (Warm Ivory): Detail Pembayaran & Cara Pembayaran
                      SliverToBoxAdapter(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Container(
                            width: double.infinity,
                            color: AppColors.warmIvory,
                            padding: const EdgeInsets.only(top: 4, bottom: 28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                  title: 'Cara Pembayaran',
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
            'Nomor Virtual Account',
            style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  _vaNumber,
                  style: textTheme.headlineMedium?.copyWith(
                    fontSize: 21,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    _copyToClipboard(_vaNumber.replaceAll(' ', ''), 'Nomor VA'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Salin'),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Payment',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text('Total Pembayaran', style: textTheme.labelSmall),
                ],
              ),
              Row(
                children: [
                  Text(formattedTotal, style: textTheme.titleLarge),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Salin nominal',
                    onPressed: () => _copyToClipboard(
                      _effectiveTotal.toString(),
                      'Nominal pembayaran',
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
          SizedBox(
            width: 195,
            height: 195,
            child: Image.asset(
              'assets/images/payment/QR Example.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Container(
                decoration: BoxDecoration(
                  color: AppColors.warmIvory,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.forestGreen.withValues(alpha: 0.25),
                  ),
                ),
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  size: 145,
                  color: AppColors.forestGreen,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('GAYA HIDUP TEDUH', style: textTheme.titleMedium),
          const SizedBox(height: 2),
          Text('NMID: ID102030405060', style: textTheme.labelSmall),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kode QRIS berhasil disimpan ke galeri.'),
                    backgroundColor: AppColors.forestGreen,
                  ),
                );
              },
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Unduh QRIS'),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildInstructions(TextTheme textTheme, bool isQris) {
    final steps = isQris
        ? [
            '1. Buka aplikasi e-wallet atau mobile banking Anda (GoPay, OVO, DANA, BCA, dll).',
            '2. Pindai kode QRIS di atas atau unggah gambar QR dari galeri.',
            '3. Pastikan nominal dan nama penerima GAYA HIDUP TEDUH sudah sesuai.',
            '4. Masukkan PIN dan selesaikan transaksi.',
            '5. Tekan tombol "Cek Status Pembayaran" untuk memperbarui status sesi Anda.',
          ]
        : [
            '1. Buka aplikasi mobile banking BCA Anda.',
            '2. Pilih menu "Transfer > BCA Virtual Account".',
            '3. Masukkan nomor Virtual Account: 8077 0812 3456 7890.',
            '4. Periksa ulang nominal pembayaran.',
            '5. Masukkan PIN dan selesaikan transaksi.',
            '6. Tekan tombol "Cek Status Pembayaran" untuk memperbarui status sesi Anda.',
          ];

    return steps
        .map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(s, style: textTheme.bodyMedium),
          ),
        )
        .toList();
  }
}
