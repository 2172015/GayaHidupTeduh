/// Halaman detail pengguna POV Admin: profil, verifikasi konselor + dokumen,
/// riwayat transaksi user, dan activity logs user.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_date_formatter.dart';
import '../../core/l10n/app_i18n.dart';
import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/admin/admin_models.dart';
import '../../models/counseling/counselor_detail.dart';
import '../../models/counseling/verification_doc.dart';
import '../../models/user/user_profile.dart';
import '../../services/admin_service.dart';
import '../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import 'admin_user_form_screen.dart';
import 'widgets/admin_shared_widgets.dart';

class AdminUserDetailScreen extends StatefulWidget {
  final String userId;
  final UserProfile? initialProfile;
  final AdminService? adminService;

  const AdminUserDetailScreen({
    super.key,
    required this.userId,
    this.initialProfile,
    this.adminService,
  });

  @override
  State<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen>
    with SingleTickerProviderStateMixin {
  late final AdminService _adminService;
  late final TabController _tabController;
  final TextEditingController _verifNoteController = TextEditingController();

  UserProfile? _profile;
  List<VerificationDoc> _docs = [];
  List<AdminTransaction> _transactions = [];
  List<AdminActivityLog> _logs = [];

  bool _isLoading = true;
  bool _isBusy = false;
  bool _hasChanges = false;
  String? _error;

  bool get _isSelf => widget.userId == AppNavigator.currentUserId;

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? SupabaseAdminService();
    _profile = widget.initialProfile;
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _verifNoteController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final profile = await _adminService.getUserById(widget.userId);
      final (docs, trxs, logs) = await (
        profile.isCounselor
            ? _adminService.getCounselorVerificationDocs(profile.id)
            : Future.value(const <VerificationDoc>[]),
        profile.isClient
            ? _adminService.getTransactions(clientId: profile.id)
            : profile.isCounselor
            ? _adminService.getTransactions(counselorId: profile.id)
            : Future.value(const <AdminTransaction>[]),
        _adminService.getUserActivityLogs(profile.id),
      ).wait;

      if (!mounted) return;
      _verifNoteController.text =
          profile.counselorDetail?.verificationNote ?? '';
      setState(() {
        _profile = profile;
        _docs = docs;
        _transactions = trxs;
        _logs = logs;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('AdminUserDetailScreen loadAll error: $e');
      if (!mounted) return;
      setState(() {
        _error = context.tr('admin_galat_muat');
        _isLoading = false;
      });
    }
  }

  Future<void> _openEditUser() async {
    final profile = _profile;
    if (profile == null) return;
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AdminUserFormScreen(
          adminService: _adminService,
          existingUser: profile,
        ),
      ),
    );
    if (updated == true && mounted) {
      _hasChanges = true;
      await _loadAll();
    }
  }

  Future<void> _deleteUser() async {
    final profile = _profile;
    if (profile == null || _isSelf) return;

    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr('admin_user_hapus_judul'),
      message: context.tr(
        'admin_user_hapus_pesan',
        params: {'name': profile.fullName},
      ),
      confirmLabel: context.tr('admin_hapus_akun'),
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isBusy = true);
    try {
      await _adminService.deleteUser(profile.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('admin_user_hapus_sukses')),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _submitVerification({required bool approve}) async {
    final profile = _profile;
    if (profile == null) return;

    setState(() => _isBusy = true);
    try {
      final updated = await _adminService.reviewCounselorVerification(
        counselorId: profile.id,
        approve: approve,
        note: _verifNoteController.text,
      );
      if (!mounted) return;
      _hasChanges = true;
      setState(() {
        _profile = updated;
        _isBusy = false;
      });
      await _loadAll();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              approve
                  ? 'admin_verif_sukses_setuju'
                  : 'admin_verif_sukses_tolak',
            ),
          ),
          backgroundColor: approve ? AppColors.forestGreen : AppColors.errorRed,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _openVerificationDoc(VerificationDoc doc) async {
    setState(() => _isBusy = true);
    try {
      final signedUrl = await _adminService.getVerificationDocSignedUrl(
        doc.fileUrl,
      );
      if (!mounted) return;
      setState(() => _isBusy = false);

      await showDialog<void>(
        context: context,
        builder: (dialogCtx) {
          final textTheme = Theme.of(dialogCtx).textTheme;
          return Dialog(
            backgroundColor: AppColors.warmIvory,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          doc.fileName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.forestGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogCtx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (!doc.isPdf)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 360),
                        child: InteractiveViewer(
                          child: Image.network(
                            signedUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                dialogCtx.tr('admin_verif_galat_dok'),
                                style: textTheme.bodySmall,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 40,
                            color: AppColors.forestGreen,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dialogCtx.tr('admin_verif_pdf_info'),
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: signedUrl));
                        if (dialogCtx.mounted) {
                          Navigator.pop(dialogCtx);
                        }
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr('admin_verif_tautan_tersalin'),
                            ),
                            backgroundColor: AppColors.forestGreen,
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.forestGreen,
                        side: const BorderSide(color: AppColors.forestGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: Text(dialogCtx.tr('admin_verif_salin_tautan')),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      debugPrint('AdminUserDetailScreen openDoc error: $e');
      if (!mounted) return;
      setState(() => _isBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('admin_verif_galat_dok')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _hasChanges);
        }
      },
      child: TeduhLoadingOverlay(
        isLoading: _isBusy,
        message: context.tr('admin_memproses'),
        child: Scaffold(
          backgroundColor: AppColors.warmIvory,
          body: Column(
            children: [
              TeduhScrollHeader(
                title: context.tr('admin_user_detail_judul'),
                scrollProgress: 1.0,
                showBackButton: true,
                initialBackgroundColor: AppColors.forestGreen,
                scrolledBackgroundColor: AppColors.forestGreen,
              ),
              Container(
                color: AppColors.forestGreen,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.pureWhite,
                  indicatorWeight: 3,
                  labelColor: AppColors.pureWhite,
                  unselectedLabelColor: AppColors.pureWhite.withValues(
                    alpha: 0.7,
                  ),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  tabs: [
                    Tab(text: context.tr('admin_tab_ringkasan')),
                    Tab(text: context.tr('admin_tab_transaksi')),
                    Tab(text: context.tr('admin_tab_log')),
                  ],
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.forestGreen,
                        ),
                      )
                    : _error != null || _profile == null
                    ? AdminEmptyOrErrorBox(
                        icon: Icons.error_outline_rounded,
                        message: _error ?? context.tr('admin_galat_muat'),
                        onRetry: _loadAll,
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildOverviewTab(context, textTheme, _profile!),
                          _buildTransactionsTab(context, textTheme),
                          _buildLogsTab(context, textTheme),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(
    BuildContext context,
    TextTheme textTheme,
    UserProfile profile,
  ) {
    final detail = profile.counselorDetail;
    final graceUntil = detail?.verifiedGraceUntil;
    final hasActiveGrace =
        detail?.verificationStatus == CounselorVerificationStatus.pending &&
        graceUntil != null &&
        DateTime.now().isBefore(graceUntil);

    return RefreshIndicator(
      color: AppColors.forestGreen,
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          // Kartu Identitas Utama
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AdminUserAvatar(
                      avatarAsset: profile.avatarAsset,
                      fullName: profile.fullName,
                      size: 56,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  profile.fullName,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: AppColors.forestGreen,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (profile.isVerifiedCounselor)
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: Color(0xFF1D4ED8),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '@${profile.username} • ${profile.userCode}',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              AdminStatusChip.role(context, profile.role),
                              if (profile.isCounselor && detail != null)
                                AdminStatusChip.verification(
                                  context,
                                  detail.verificationStatus,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _buildInfoRow(
                  textTheme,
                  context.tr('auth_label_telepon'),
                  profile.phoneNumber.isEmpty ? '-' : profile.phoneNumber,
                ),
                if (profile.isCounselor && detail != null) ...[
                  _buildInfoRow(
                    textTheme,
                    context.tr('profil_edit_profesi'),
                    detail.professionTitle,
                  ),
                  _buildInfoRow(
                    textTheme,
                    context.tr('profil_edit_spesialisasi'),
                    detail.specialty.isEmpty ? '-' : detail.specialty,
                  ),
                  _buildInfoRow(
                    textTheme,
                    context.tr('profil_edit_tarif'),
                    CounselorDetail.formatRupiah(detail.feePerSession),
                  ),
                ],
                if ((profile.bio ?? '').trim().isNotEmpty)
                  _buildInfoRow(
                    textTheme,
                    context.tr('profil_edit_bio'),
                    profile.bio!.trim(),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _openEditUser,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.forestGreen,
                          side: const BorderSide(color: AppColors.forestGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(context.tr('admin_user_edit_judul')),
                      ),
                    ),
                    if (!_isSelf) ...[
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _deleteUser,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.errorRed,
                          side: const BorderSide(color: AppColors.errorRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                        label: Text(context.tr('admin_hapus_akun')),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Panel Verifikasi Konselor
          if (profile.isCounselor && detail != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.forestGreen.withValues(alpha: 0.14),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('admin_verif_bagian'),
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.forestGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (hasActiveGrace) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.softMint.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        context.tr(
                          'admin_verif_grace_info',
                          params: {
                            'date': AppDateFormatter.formatShortDate(
                              graceUntil,
                              context: context,
                            ),
                          },
                        ),
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  if ((detail.latestReviewedByAdminName ?? '')
                          .trim()
                          .isNotEmpty &&
                      detail.latestReviewedAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      context.tr(
                        'admin_verif_ditinjau_oleh',
                        params: {
                          'admin': detail.latestReviewedByAdminName!.trim(),
                          'date': formatAdminDateTime(
                            detail.latestReviewedAt!,
                            context,
                          ),
                        },
                      ),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if ((detail.verificationNote ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      context.tr(
                        'admin_verif_catatan_terakhir',
                        params: {'note': detail.verificationNote!.trim()},
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    context.tr('admin_verif_dokumen_judul'),
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.forestGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_docs.isEmpty)
                    Text(
                      context.tr('admin_verif_dokumen_kosong'),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    )
                  else
                    ..._docs.map(
                      (doc) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warmIvory,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              doc.isPdf
                                  ? Icons.picture_as_pdf_outlined
                                  : Icons.image_outlined,
                              size: 20,
                              color: AppColors.forestGreen,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc.fileName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    formatAdminDateTime(doc.createdAt, context),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.mutedText,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => _openVerificationDoc(doc),
                              child: Text(
                                context.tr('admin_verif_buka_dok'),
                                style: const TextStyle(
                                  color: AppColors.forestGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _verifNoteController,
                    maxLines: 2,
                    maxLength: 255,
                    decoration: InputDecoration(
                      hintText: context.tr('admin_verif_catatan_hint'),
                      hintStyle: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                      filled: true,
                      fillColor: AppColors.warmIvory,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _submitVerification(approve: false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.errorRed,
                            side: const BorderSide(color: AppColors.errorRed),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(context.tr('admin_verif_tolak')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _submitVerification(approve: true),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.forestGreen,
                            foregroundColor: AppColors.pureWhite,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(context.tr('admin_verif_setujui')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTransactionsTab(BuildContext context, TextTheme textTheme) {
    if (_transactions.isEmpty) {
      return AdminEmptyOrErrorBox(
        icon: Icons.receipt_long_outlined,
        message: context.tr('admin_trx_kosong'),
      );
    }

    return RefreshIndicator(
      color: AppColors.forestGreen,
      onRefresh: _loadAll,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        itemCount: _transactions.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final trx = _transactions[index];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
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
                const SizedBox(height: 8),
                ...trx.details.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${d.sessionId} — ${d.counselorName}'
                      '${d.timeSlot.isNotEmpty ? ' (${d.timeSlot})' : ''}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.bodyText,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      trx.rawPaymentMethod.toUpperCase(),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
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
          );
        },
      ),
    );
  }

  Widget _buildLogsTab(BuildContext context, TextTheme textTheme) {
    if (_logs.isEmpty) {
      return AdminEmptyOrErrorBox(
        icon: Icons.history_rounded,
        message: context.tr('admin_log_kosong'),
      );
    }

    return RefreshIndicator(
      color: AppColors.forestGreen,
      onRefresh: _loadAll,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        itemCount: _logs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, index) {
          final log = _logs[index];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AdminStatusChip(
                      label: log.action,
                      backgroundColor: AppColors.softMint.withValues(
                        alpha: 0.7,
                      ),
                      textColor: AppColors.forestGreen,
                    ),
                    const Spacer(),
                    Text(
                      formatAdminDateTime(log.createdAt, context),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.mutedText,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
                if (log.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    log.description,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.bodyText,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(TextTheme textTheme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
            ),
          ),
          Expanded(
            child: Text(
              value,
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
}
