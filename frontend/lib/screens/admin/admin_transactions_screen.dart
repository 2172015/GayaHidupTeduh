/// Halaman pemantauan transaksi POV Admin (read-only: keseluruhan, per sesi,
/// per klien, atau per konselor via pencarian & filter status).
library;

import 'package:flutter/material.dart';

import '../../core/l10n/app_date_formatter.dart';
import '../../core/l10n/app_i18n.dart';
import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/admin/admin_models.dart';
import '../../models/counseling/counselor_detail.dart';
import '../../services/admin_service.dart';
import '../../widgets/navigation/admin_bottom_nav.dart';
import 'widgets/admin_shared_widgets.dart';

class AdminTransactionsScreen extends StatefulWidget {
  final AdminService? adminService;
  final String? initialStatus;

  const AdminTransactionsScreen({
    super.key,
    this.adminService,
    this.initialStatus,
  });

  @override
  State<AdminTransactionsScreen> createState() =>
      _AdminTransactionsScreenState();
}

class _AdminTransactionsScreenState extends State<AdminTransactionsScreen> {
  late final AdminService _adminService;
  final TextEditingController _searchController = TextEditingController();

  String?
  _selectedStatus; // null = semua, paid, pending, cancelled, failed, refunded
  List<AdminTransaction> _transactions = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? SupabaseAdminService();
    _selectedStatus = widget.initialStatus;
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _paidSum => _transactions
      .where((t) => t.paymentStatus.toLowerCase() == 'paid')
      .fold<int>(0, (sum, t) => sum + t.totalPayment);

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _adminService.getTransactions(
        paymentStatus: _selectedStatus,
        searchQuery: _searchController.text,
      );
      if (!mounted) return;
      setState(() {
        _transactions = list;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('AdminTransactionsScreen loadTransactions error: $e');
      if (!mounted) return;
      setState(() {
        _error = context.tr('admin_galat_muat');
        _isLoading = false;
      });
    }
  }

  void _showTransactionDetail(AdminTransaction trx) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final textTheme = Theme.of(sheetCtx).textTheme;
        return SafeArea(
          top: false,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            minChildSize: 0.45,
            maxChildSize: 0.92,
            builder: (_, scrollController) {
              return ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sheetCtx.tr('admin_trx_detail_judul'),
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.mutedText,
                              ),
                            ),
                            Text(
                              trx.id,
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.forestGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AdminStatusChip.paymentStatus(
                        sheetCtx,
                        trx.paymentStatus,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.pureWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.forestGreen.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Column(
                      children: [
                        _detailRow(
                          textTheme,
                          sheetCtx.tr('admin_trx_klien'),
                          '${trx.clientName} (${trx.clientCode})',
                        ),
                        _detailRow(
                          textTheme,
                          sheetCtx.tr('admin_trx_metode'),
                          trx.rawPaymentMethod.toUpperCase(),
                        ),
                        _detailRow(
                          textTheme,
                          sheetCtx.tr('admin_trx_waktu_buat'),
                          formatAdminDateTime(trx.createdAt, sheetCtx),
                        ),
                        if (trx.paidAt != null)
                          _detailRow(
                            textTheme,
                            sheetCtx.tr('admin_trx_waktu_bayar'),
                            formatAdminDateTime(trx.paidAt!, sheetCtx),
                          ),
                        if (trx.usedVoucherCodes.isNotEmpty)
                          _detailRow(
                            textTheme,
                            sheetCtx.tr('admin_trx_voucher'),
                            trx.usedVoucherCodes.join(', '),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    sheetCtx.tr('admin_trx_rincian_sesi'),
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.forestGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...trx.details.map(
                    (d) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.forestGreen.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.counselorName,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.bodyText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${d.sessionId} • ${d.sessionStatus}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.mutedText,
                                  ),
                                ),
                                if (d.scheduleDate != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    '${AppDateFormatter.formatShortDate(d.scheduleDate!, context: sheetCtx)}'
                                    '${d.timeSlot.isNotEmpty ? ' • ${d.timeSlot}' : ''}',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.forestGreen,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            CounselorDetail.formatRupiah(d.subtotalPrice),
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.forestGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.softMint.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        _detailRow(
                          textTheme,
                          sheetCtx.tr('admin_trx_subtotal'),
                          CounselorDetail.formatRupiah(trx.subtotal),
                        ),
                        if (trx.discountAmount > 0)
                          _detailRow(
                            textTheme,
                            sheetCtx.tr('admin_trx_diskon'),
                            '- ${CounselorDetail.formatRupiah(trx.discountAmount)}',
                          ),
                        const Divider(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              sheetCtx.tr('admin_trx_total_bayar'),
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.forestGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              CounselorDetail.formatRupiah(trx.totalPayment),
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.forestGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _detailRow(TextTheme textTheme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.bodyText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      bottomNavigationBar: AdminBottomNav(
        currentIndex: 2,
        onTap: (idx) => AppNavigator.onAdminBottomNavTapped(
          context,
          currentIndex: 2,
          targetIndex: idx,
        ),
      ),
      body: Column(
        children: [
          _buildHeader(context, textTheme),
          _buildStatusFilters(context),
          if (!_isLoading && _error == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.forestGreen.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr(
                        'admin_trx_jumlah_tampil',
                        params: {'count': _transactions.length},
                      ),
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    Text(
                      '${context.tr('admin_trx_ringkasan_lunas')}: ${CounselorDetail.formatRupiah(_paidSum)}',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.forestGreen,
                    ),
                  )
                : _error != null
                ? AdminEmptyOrErrorBox(
                    icon: Icons.error_outline_rounded,
                    message: _error!,
                    onRetry: _loadTransactions,
                  )
                : _transactions.isEmpty
                ? AdminEmptyOrErrorBox(
                    icon: Icons.receipt_long_outlined,
                    message: context.tr('admin_trx_kosong'),
                  )
                : RefreshIndicator(
                    color: AppColors.forestGreen,
                    onRefresh: _loadTransactions,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                      itemCount: _transactions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) => _buildTrxCard(
                        context,
                        textTheme,
                        _transactions[index],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, TextTheme textTheme) {
    return Container(
      width: double.infinity,
      color: AppColors.forestGreen,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('admin_trx_judul'),
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.pureWhite,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onSubmitted: (_) => _loadTransactions(),
                onChanged: (_) => setState(() {}),
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.bodyText,
                ),
                decoration: InputDecoration(
                  hintText: context.tr('admin_trx_cari_hint'),
                  hintStyle: textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText,
                  ),
                  filled: true,
                  fillColor: AppColors.pureWhite,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.forestGreen,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _loadTransactions();
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.mutedText,
                          ),
                        )
                      : IconButton(
                          onPressed: _loadTransactions,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: AppColors.forestGreen,
                          ),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilters(BuildContext context) {
    final statuses = <(String?, String)>[
      (null, context.tr('admin_user_tab_semua')),
      ('paid', context.tr('admin_trx_status_paid')),
      ('pending', context.tr('admin_trx_status_pending')),
      ('cancelled', context.tr('admin_trx_status_cancelled')),
      ('failed', context.tr('admin_trx_status_failed')),
      ('refunded', context.tr('admin_trx_status_refunded')),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Row(
        children: statuses.map((item) {
          final selected = _selectedStatus == item.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(item.$2),
              selected: selected,
              selectedColor: AppColors.forestGreen,
              backgroundColor: AppColors.pureWhite,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.pureWhite : AppColors.forestGreen,
              ),
              side: BorderSide(
                color: AppColors.forestGreen.withValues(alpha: 0.2),
              ),
              onSelected: (_) {
                setState(() => _selectedStatus = item.$1);
                _loadTransactions();
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTrxCard(
    BuildContext context,
    TextTheme textTheme,
    AdminTransaction trx,
  ) {
    final counselorNames = trx.details
        .map((d) => d.counselorName)
        .toSet()
        .join(', ');

    return Material(
      color: AppColors.pureWhite,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showTransactionDetail(trx),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.forestGreen.withValues(alpha: 0.13),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      trx.id,
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  AdminStatusChip.paymentStatus(context, trx.paymentStatus),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${trx.clientName} • ${formatAdminDateTime(trx.createdAt, context)}',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText,
                ),
              ),
              if (counselorNames.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  counselorNames,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.bodyText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const Divider(height: 18),
              Row(
                children: [
                  Text(
                    '${context.tr('admin_trx_sesi_count', params: {'count': trx.details.length})} • ${trx.rawPaymentMethod.toUpperCase()}',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CounselorDetail.formatRupiah(trx.totalPayment),
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.forestGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
