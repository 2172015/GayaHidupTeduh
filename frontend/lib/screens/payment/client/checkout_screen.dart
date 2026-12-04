/// Halaman ringkasan pesanan, catatan konselor langsung di kartu, pemilihan voucher, dan metode pembayaran.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/counseling/booking_slot_item.dart';
import '../../../models/counseling/counseling_booking.dart';
import '../../../models/common/payment_method_type.dart';
import '../../../models/user/voucher.dart';
import '../../../services/counseling_service.dart';
import '../../../services/voucher_service.dart';
import '../../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../../widgets/layout/teduh_scaffold.dart';
import '../../../widgets/layout/teduh_scroll_header.dart';
import '../../../widgets/sections/default_hero_section.dart';
import '../../booking/counselor_list_screen.dart';
import 'payment_gateway_screen.dart';
import 'widgets/checkout_counselor_card.dart';
import 'widgets/checkout_empty_state.dart';
import 'widgets/checkout_payment_details_card.dart';
import 'widgets/checkout_payment_method_card.dart';
import 'widgets/checkout_voucher_section.dart';

/// Layar checkout pemesanan sesi konseling dengan kartu-kartu mandiri
/// tanpa pembatas section terpisah.
class CheckoutScreen extends StatefulWidget {
  final String userId;
  final CounselingService counselingService;
  final VoucherService? voucherService;
  final CounselingBooking? existingPendingBooking;

  const CheckoutScreen({
    super.key,
    required this.userId,
    required this.counselingService,
    this.voucherService,
    this.existingPendingBooking,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const double _collapseDistance = 135.0;
  static const int _maxMessageLength = 100;

  final ScrollController _scrollController = ScrollController();

  late final VoucherService _voucherService;
  late PaymentMethodType _selectedPaymentMethod;
  late Map<String, String> _messages;
  double _scrollProgress = 0.0;
  bool _isProcessing = false;

  List<Voucher> _availableVouchers = [];
  Voucher? _appliedVoucher;

  @override
  void initState() {
    super.initState();
    _voucherService = widget.voucherService ?? MockVoucherService();
    _selectedPaymentMethod =
        widget.existingPendingBooking?.paymentMethod ??
        PaymentMethodType.bcaVirtualAccount;
    _messages = Map<String, String>.from(
      widget.existingPendingBooking?.counselorMessages ?? {},
    );
    _appliedVoucher = _voucherService.getSelectedVoucher();
    _scrollController.addListener(_onScroll);
    _loadAvailableVouchers();
  }

  Future<void> _loadAvailableVouchers() async {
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
          counselingService: widget.counselingService,
        ),
      ),
    );
    setState(() {});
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

  Future<void> _cancelPendingOrder() async {
    final existing = widget.existingPendingBooking;
    if (existing == null) return;

    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: 'Batalkan Pesanan Konseling?',
      message:
          'Pesanan ${existing.sessionId} akan dibatalkan dan jadwal yang dipilih akan dilepaskan.',
      confirmLabel: 'Batalkan Pesanan',
      isDestructive: true,
    );
    if (!confirmed) return;

    setState(() => _isProcessing = true);
    await widget.counselingService.cancelBooking(existing.sessionId);
    widget.counselingService.clearCart();

    if (!mounted) return;
    setState(() => _isProcessing = false);
    Navigator.pop(context);
  }

  Future<void> _proceedToPayment() async {
    final items = widget.counselingService.getCartItems();
    if (items.isEmpty) return;

    setState(() => _isProcessing = true);

    final subtotal = items.fold<int>(0, (sum, i) => sum + i.fee);
    final discount = _appliedVoucher?.calculateDiscount(subtotal) ?? 0;
    final totalAmount = subtotal - discount;

    if (_appliedVoucher != null && discount > 0) {
      await _voucherService.markVoucherAsUsed(_appliedVoucher!.id);
    }

    final pendingBooking = await widget.counselingService.createPendingBooking(
      userId: widget.userId,
      items: items,
      messages: _messages,
      paymentMethod: _selectedPaymentMethod,
      existingPendingSessionId: widget.existingPendingBooking?.sessionId,
    );

    if (!mounted) return;
    setState(() {
      _appliedVoucher = null;
      _isProcessing = false;
    });

    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PaymentGatewayScreen(
          booking: pendingBooking,
          counselingService: widget.counselingService,
          payableAmount: totalAmount,
        ),
      ),
    );
    if (mounted) {
      await _loadAvailableVouchers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = widget.counselingService.getCartItems();
    final grouped = _groupByCounselor(items);
    final subtotal = items.fold<int>(0, (sum, i) => sum + i.fee);
    final discount = _appliedVoucher?.calculateDiscount(subtotal) ?? 0;
    final totalAmount = subtotal - discount;

    return TeduhLoadingOverlay(
      isLoading: _isProcessing,
      message: 'Menyiapkan pembayaran...',
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: items.isNotEmpty
            ? TeduhBottomActionBar.primary(
                label: 'Proceed to Payment',
                isDisabled: _isProcessing,
                onPressed: _proceedToPayment,
              )
            : null,
        body: Column(
          children: [
            TeduhScrollHeader(
              title: 'Checkout',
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
                              title: 'Checkout',
                              titleStyle: textTheme.displaySmall,
                              subtitle: 'Periksa kembali jadwal sesi dan pilih metode pembayaranmu',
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
                                      // Kartu Konselor & Jadwal (termasuk kolom pesan langsung)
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
                                              widget.counselingService
                                                  .removeCartSlot(slot.id);
                                            });
                                          },
                                          onMessageChanged: (val) =>
                                              _updateCounselorMessage(
                                                counselor.id,
                                                val,
                                              ),
                                        );
                                      }),

                                      // Kartu Voucher (tanpa judul section terpisah)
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

                                      // Kartu Metode Pembayaran (judul di dalam kartu)
                                      CheckoutPaymentMethodCard(
                                        selectedMethod: _selectedPaymentMethod,
                                        onMethodSelected: (method) => setState(
                                          () => _selectedPaymentMethod = method,
                                        ),
                                      ),
                                      const SizedBox(height: 14),

                                      // Kartu Rincian Biaya (judul di dalam kartu)
                                      CheckoutPaymentDetailsCard(
                                        groupedSlots: grouped,
                                        appliedVoucher: _appliedVoucher,
                                        discount: discount,
                                        totalAmount: totalAmount,
                                        onRemoveVoucher: _removeAppliedVoucher,
                                      ),

                                      if (widget.existingPendingBooking !=
                                          null) ...[
                                        const SizedBox(height: 16),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: OutlinedButton.icon(
                                            onPressed: _isProcessing
                                                ? null
                                                : _cancelPendingOrder,
                                            style: OutlinedButton.styleFrom(
                                              backgroundColor: AppColors
                                                  .errorRed
                                                  .withValues(alpha: 0.10),
                                              foregroundColor:
                                                  AppColors.errorRed,
                                              minimumSize: const Size(150, 42),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                  ),
                                              side: const BorderSide(
                                                color: AppColors.errorRed,
                                                width: 1.4,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.cancel_outlined,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'Batalkan Pesanan',
                                            ),
                                          ),
                                        ),
                                      ],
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
