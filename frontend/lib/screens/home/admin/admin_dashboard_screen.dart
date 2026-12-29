/// Beranda POV Admin: ringkasan metrik operasional & antrean verifikasi konselor.
library;

import 'package:flutter/material.dart';

import '../../../core/l10n/app_i18n.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/admin/admin_models.dart';
import '../../../models/counseling/counselor_detail.dart';
import '../../../models/counseling/verification_doc.dart';
import '../../../models/user/user_profile.dart';
import '../../../services/admin_service.dart';
import '../../../widgets/navigation/admin_bottom_nav.dart';
import '../../admin/admin_user_detail_screen.dart';
import '../../admin/admin_user_form_screen.dart';
import '../../admin/widgets/admin_shared_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  final AdminService? adminService;

  const AdminDashboardScreen({super.key, this.adminService});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final AdminService _adminService;
  AdminDashboardStats? _stats;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? SupabaseAdminService();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final stats = await _adminService.getDashboardStats();
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('AdminDashboardScreen loadData error: $e');
      if (!mounted) return;
      setState(() {
        _error = context.tr('admin_galat_muat');
        _isLoading = false;
      });
    }
  }

  Future<void> _openCreateCounselor() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AdminUserFormScreen(
          adminService: _adminService,
          initialRoleId: 'ROL002',
        ),
      ),
    );
    if (created == true && mounted) {
      _loadData();
    }
  }

  Future<void> _openCounselorDetail(UserProfile counselor) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AdminUserDetailScreen(
          userId: counselor.id,
          initialProfile: counselor,
          adminService: _adminService,
        ),
      ),
    );
    if (changed == true && mounted) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      bottomNavigationBar: AdminBottomNav(
        currentIndex: 0,
        onTap: (idx) => AppNavigator.onAdminBottomNavTapped(
          context,
          currentIndex: 0,
          targetIndex: idx,
        ),
      ),
      body: Column(
        children: [
          _buildHeader(context, textTheme),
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
                    onRetry: _loadData,
                  )
                : RefreshIndicator(
                    color: AppColors.forestGreen,
                    onRefresh: _loadData,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                      children: [
                        _buildKpiGrid(context, textTheme, _stats!),
                        const SizedBox(height: 18),
                        _buildQuickActionBanner(context, textTheme),
                        const SizedBox(height: 22),
                        _buildVerificationQueue(context, textTheme, _stats!),
                      ],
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(
                        'admin_dashboard_sapa',
                        params: {'name': AppNavigator.currentFullname},
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.pureWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('admin_dashboard_sub'),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.pureWhite.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: _loadData,
                tooltip: context.tr('admin_coba_lagi'),
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.pureWhite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiGrid(
    BuildContext context,
    TextTheme textTheme,
    AdminDashboardStats stats,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                icon: Icons.verified_user_outlined,
                accentColor: stats.pendingVerifications > 0
                    ? const Color(0xFFB45309)
                    : AppColors.forestGreen,
                title: context.tr('admin_kpi_menunggu_verif'),
                value: stats.pendingVerifications.toString(),
                subtitle: context.tr('admin_user_tab_counselor'),
                onTap: () => AppNavigator.toAdminUsers(
                  context,
                  initialRoleId: 'ROL002',
                  initialOnlyPendingVerification: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiCard(
                icon: Icons.people_outline_rounded,
                accentColor: AppColors.forestGreen,
                title: context.tr('admin_kpi_total_pengguna'),
                value: stats.totalUsers.toString(),
                subtitle: context.tr(
                  'admin_kpi_rincian_user',
                  params: {
                    'clients': stats.totalClients,
                    'counselors': stats.totalCounselors,
                    'admins': stats.totalAdmins,
                  },
                ),
                onTap: () => AppNavigator.toAdminUsers(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                icon: Icons.payments_outlined,
                accentColor: const Color(0xFF15803D),
                title: context.tr('admin_kpi_trx_bulan_ini'),
                value: stats.paidTransactionsThisMonth.toString(),
                subtitle: CounselorDetail.formatRupiah(stats.revenueThisMonth),
                onTap: () => AppNavigator.toAdminTransactions(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiCard(
                icon: Icons.event_available_outlined,
                accentColor: const Color(0xFF1E40AF),
                title: context.tr('admin_kpi_sesi_aktif'),
                value: stats.activeSessionsCount.toString(),
                subtitle: context.tr(
                  'admin_kpi_trx_pending',
                  params: {'count': stats.pendingTransactionsCount},
                ),
                onTap: () => AppNavigator.toAdminTransactions(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionBanner(BuildContext context, TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.forestGreen.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.softMint.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_add_alt_1_rounded,
              color: AppColors.forestGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('admin_buat_konselor'),
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.forestGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('admin_user_tambah_judul'),
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: _openCreateCounselor,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.forestGreen,
              foregroundColor: AppColors.pureWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            child: const Icon(Icons.add_rounded, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationQueue(
    BuildContext context,
    TextTheme textTheme,
    AdminDashboardStats stats,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                context.tr('admin_antrean_verif_judul'),
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => AppNavigator.toAdminUsers(
                context,
                initialRoleId: 'ROL002',
                initialOnlyPendingVerification: true,
              ),
              child: Text(
                context.tr('admin_lihat_semua'),
                style: const TextStyle(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (stats.pendingCounselors.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.12),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.forestGreen,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('admin_antrean_verif_kosong'),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...stats.pendingCounselors.take(5).map((counselor) {
            final detail = counselor.counselorDetail;
            final subtitleParts = [
              if ((detail?.professionTitle ?? '').isNotEmpty)
                detail!.professionTitle,
              if ((detail?.specialty ?? '').isNotEmpty) detail!.specialty,
            ];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.pureWhite,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openCounselorDetail(counselor),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.forestGreen.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        AdminUserAvatar(
                          avatarAsset: counselor.avatarAsset,
                          fullName: counselor.fullName,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                counselor.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.bodyText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitleParts.join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.mutedText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              AdminStatusChip.verification(
                                context,
                                CounselorVerificationStatus.pending,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.mutedText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  const _KpiCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.pureWhite,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.forestGreen.withValues(alpha: 0.14),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: accentColor),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: AppColors.mutedText.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: textTheme.headlineSmall?.copyWith(
                  color: AppColors.forestGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.bodyText,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.mutedText,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
