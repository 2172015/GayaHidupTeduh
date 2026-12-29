/// Halaman ringkasan pesanan, catatan konselor langsung di kartu, pemilihan voucher, dan metode pembayaran.
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/common/payment_method_type.dart';
import '../../../models/counseling/booking_slot_item.dart';
import '../../../models/user/voucher.dart';
import '../../../services/booking_service.dart';
import '../../../services/payment_service.dart';
import '../../../services/voucher_service.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../booking/counselor_list_screen.dart';
import '../../counseling/client/counseling_screen.dart';
import 'payment_gateway_screen.dart';
import 'widgets/checkout_counselor_card.dart';
import 'widgets/checkout_empty_state.dart';
import 'widgets/checkout_payment_details_card.dart';
import 'widgets/checkout_payment_method_card.dart';
import 'widgets/checkout_voucher_section.dart';

class CheckoutScreen extends StatefulWidget {
  final String userId;
  final BookingService? bookingService;
  final PaymentService? paymentService;
  final VoucherService? voucherService;

  const CheckoutScreen({
    super.key,
    required this.userId,
    this.bookingService,
    this.paymentService,
    this.voucherService,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const double _collapseDistance = 135.0;
  static const int _maxMessageLength = 100;

  final ScrollController _scrollController = ScrollController();

  late final BookingService _bookingService;
  late final PaymentService _paymentService;
  late final VoucherService _voucherService;
  PaymentMethodType _selectedPaymentMethod =
      PaymentMethodType.bcaVirtualAccount;
  final Map<String, String> _messages = {};
  double _scrollProgress = 0.0;
  bool _isProcessing = false;

  List<Voucher> _availableVouchers = [];
  Voucher? _appliedVoucher;

  @override
  void initState() {
    super.initState();
    _bookingService = widget.bookingService ?? SupabaseBookingService();
    _paymentService = widget.paymentService ?? SupabasePaymentService();
    _voucherService = widget.voucherService ?? SupabaseVoucherService();
    _appliedVoucher = _voucherService.getSelectedVoucher();
    _scrollController.addListener(_onScroll);
    _loadAvailableVouchers();
  }

  Future<void> _loadAvailableVouchers() async {
    try {
      final all = await _voucherService.getUserVouchers(widget.userId);
      if (!mounted) return;
      setState(() {
        _availableVouchers = all.where((v) => v.isAvailable).toList();
        if (_appliedVoucher != null &&
            !_availableVouchers.any((v) => v.id == _appliedVoucher!.id)) {
          _appliedVoucher = null;
          _voucherService.selectVoucherForBooking(null);
        }
      });
    } catch (e) {
      debugPrint('CheckoutScreen load vouchers error: $e');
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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Map<String, List<BookingSlotItem>> _groupByCounselor(
    List<BookingSlotItem> items,
  ) {
    final grouped = <String, List<BookingSlotItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.counselor.id, () => []).add(item);
    }
    return grouped;
  }

  Future<void> _editCounselorSlots(DateTime referenceDate) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CounselorListScreen(
          userId: widget.userId,
          initialDate: referenceDate,
          bookingService: _bookingService,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openVoucherPicker(int subtotal) async {
    final all = await _voucherService.getUserVouchers(widget.userId);
    final available = all.where((v) => v.isAvailable).toList();
    if (!mounted) return;

    setState(() => _availableVouchers = available);
    await showCheckoutVoucherSheet(
      context,
      availableVouchers: available,
      appliedVoucher: _appliedVoucher,
      subtotal: subtotal,
      onVoucherSelected: (voucher) {
        _voucherService.selectVoucherForBooking(voucher);
        setState(() => _appliedVoucher = voucher);
      },
      onVoucherRemoved: _removeAppliedVoucher,
    );
  }

  void _updateCounselorMessage(String counselorId, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _messages.remove(counselorId);
      return;
    }
    _messages[counselorId] = trimmed.length > _maxMessageLength
        ? trimmed.substring(0, _maxMessageLength)
        : trimmed;
  }

  void _removeAppliedVoucher() {
    _voucherService.selectVoucherForBooking(null);
    setState(() => _appliedVoucher = null);
  }

  Future<void> _proceedToPayment() async {
    final items = _bookingService.getCartItems();
    if (items.isEmpty) return;

    setState(() => _isProcessing = true);

    try {
      final subtotal = items.fold<int>(0, (sum, i) => sum + i.fee);
      final singleFee = items.first.fee;
      final discount =
          _appliedVoucher?.calculateDiscount(
            subtotal,
            singleSessionFee: singleFee,
          ) ??
          0;
      final totalAmount = (subtotal - discount).clamp(0, subtotal);

      final pendingBooking = await _bookingService.createPendingBooking(
        userId: widget.userId,
        items: items,
        messages: _messages,
        paymentMethod: _selectedPaymentMethod,
        discountAmount: discount,
        appliedUserVoucherId: discount > 0 ? _appliedVoucher?.id : null,
      );

      _voucherService.selectVoucherForBooking(null);
      final trxId = pendingBooking.transactionId ?? '';

      // Jika total Rp 0 (mis. voucher gratis 1 sesi), langsung konfirmasi sesi
      if (totalAmount == 0) {
        await _paymentService.confirmZeroAmountPayment(trxId);
        if (!mounted) return;
        setState(() {
          _appliedVoucher = null;
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('payment_sukses')),
            backgroundColor: AppColors.forestGreen,
          ),
        );
        AppNavigator.toCounseling(context);
        return;
      }

      // Buat tagihan BCA VA / QRIS resmi di Midtrans (batas 15 menit)
      final instruction = await _paymentService.chargeTransaction(trxId);
      final syncedBooking = pendingBooking.copyWith(
        paymentExpiresAt: instruction.expiresAt,
      );

      if (!mounted) return;
      setState(() {
        _appliedVoucher = null;
        _isProcessing = false;
      });

      // Susun stack [CounselingScreen, PaymentGatewayScreen] sehingga tombol Back
      // dari PaymentGatewayScreen langsung kembali ke daftar sesi konseling.
      final navigator = Navigator.of(context);
      navigator.pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => CounselingScreen(userId: widget.userId),
        ),
        (_) => false,
      );
      navigator.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PaymentGatewayScreen(
            booking: syncedBooking,
            initialInstruction: instruction,
            paymentService: _paymentService,
          ),
        ),
      );
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      final msg = e.message == 'SLOT_UNAVAILABLE'
          ? context.tr('checkout_galat_slot')
          : context.tr('checkout_galat_proses');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.errorRed),
      );
    } catch (e) {
      debugPrint('CheckoutScreen proceed error: $e');
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('checkout_galat_proses')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = _bookingService.getCartItems();
    final grouped = _groupByCounselor(items);
    final subtotal = items.fold<int>(0, (sum, i) => sum + i.fee);
    final singleFee = items.isNotEmpty ? items.first.fee : null;
    final discount =
        _appliedVoucher?.calculateDiscount(
          subtotal,
          singleSessionFee: singleFee,
        ) ??
        0;
    final totalAmount = (subtotal - discount).clamp(0, subtotal);

    return TeduhLoadingOverlay(
      isLoading: _isProcessing,
      message: context.tr('checkout_loading'),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: items.isNotEmpty
            ? TeduhBottomActionBar.primary(
                label: context.tr(
                  totalAmount == 0
                      ? 'checkout_tombol_konfirmasi_gratis'
                      : 'checkout_tombol_bayar',
                ),
                isDisabled: _isProcessing,
                onPressed: _proceedToPayment,
              )
            : null,
        body: Column(
          children: [
            TeduhScrollHeader(
              title: context.tr('checkout_judul'),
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
                              title: context.tr('checkout_judul'),
                              titleStyle: textTheme.displaySmall,
                              subtitle: context.tr('checkout_subjudul'),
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
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                            child: items.isEmpty
                                ? const CheckoutEmptyState()
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ...grouped.entries.map((entry) {
                                        final slots = entry.value;
                                        final counselor = slots.first.counselor;
                                        return CheckoutCounselorCard(
                                          counselor: counselor,
                                          slots: slots,
                                          initialMessage:
                                              _messages[counselor.id] ?? '',
                                          maxMessageLength: _maxMessageLength,
                                          margin: const EdgeInsets.only(
                                            bottom: 14,
                                          ),
                                          onEditTapped: () =>
                                              _editCounselorSlots(
                                                slots.first.date,
                                              ),
                                          onDeleteSlot: (slot) {
                                            setState(() {
                                              _bookingService.removeCartSlot(
                                                slot.id,
                                              );
                                            });
                                          },
                                          onMessageChanged: (val) =>
                                              _updateCounselorMessage(
                                                counselor.id,
                                                val,
                                              ),
                                        );
                                      }),
                                      CheckoutVoucherCard(
                                        appliedVoucher: _appliedVoucher,
                                        availableCount:
                                            _availableVouchers.length,
                                        discount: discount,
                                        onTap: () =>
                                            _openVoucherPicker(subtotal),
                                        onRemove: _removeAppliedVoucher,
                                      ),
                                      const SizedBox(height: 14),
                                      if (totalAmount > 0) ...[
                                        CheckoutPaymentMethodCard(
                                          selectedMethod:
                                              _selectedPaymentMethod,
                                          onMethodSelected: (method) =>
                                              setState(
                                                () => _selectedPaymentMethod =
                                                    method,
                                              ),
                                        ),
                                        const SizedBox(height: 14),
                                      ],
                                      CheckoutPaymentDetailsCard(
                                        groupedSlots: grouped,
                                        appliedVoucher: _appliedVoucher,
                                        discount: discount,
                                        totalAmount: totalAmount,
                                        onRemoveVoucher: _removeAppliedVoucher,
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
}
