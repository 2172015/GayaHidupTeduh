/// Halaman kelola pengguna POV Admin (daftar, filter peran/verifikasi, pencarian, & buat akun).
library;

import 'package:flutter/material.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/user/user_profile.dart';
import '../../services/admin_service.dart';
import '../../widgets/navigation/admin_bottom_nav.dart';
import 'admin_user_detail_screen.dart';
import 'admin_user_form_screen.dart';
import 'widgets/admin_shared_widgets.dart';

class AdminUsersScreen extends StatefulWidget {
  final AdminService? adminService;
  final String? initialRoleId;
  final bool initialOnlyPendingVerification;

  const AdminUsersScreen({
    super.key,
    this.adminService,
    this.initialRoleId,
    this.initialOnlyPendingVerification = false,
  });

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late final AdminService _adminService;
  final TextEditingController _searchController = TextEditingController();

  String? _selectedRoleId; // null = semua, ROL001, ROL002, ROL003
  bool _onlyPendingVerification = false;
  List<UserProfile> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? SupabaseAdminService();
    _selectedRoleId = widget.initialRoleId;
    _onlyPendingVerification = widget.initialOnlyPendingVerification;
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _adminService.getUsers(
        roleId: _onlyPendingVerification ? 'ROL002' : _selectedRoleId,
        verificationStatus: _onlyPendingVerification ? 'pending' : null,
        searchQuery: _searchController.text,
      );
      if (!mounted) return;
      setState(() {
        _users = list;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('AdminUsersScreen loadUsers error: $e');
      if (!mounted) return;
      setState(() {
        _error = context.tr('admin_galat_muat');
        _isLoading = false;
      });
    }
  }

  Future<void> _openCreateUser() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AdminUserFormScreen(
          adminService: _adminService,
          initialRoleId: _selectedRoleId ?? 'ROL002',
        ),
      ),
    );
    if (created == true && mounted) {
      _loadUsers();
    }
  }

  Future<void> _openUserDetail(UserProfile user) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AdminUserDetailScreen(
          userId: user.id,
          initialProfile: user,
          adminService: _adminService,
        ),
      ),
    );
    if (changed == true && mounted) {
      _loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      bottomNavigationBar: AdminBottomNav(
        currentIndex: 1,
        onTap: (idx) => AppNavigator.onAdminBottomNavTapped(
          context,
          currentIndex: 1,
          targetIndex: idx,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateUser,
        backgroundColor: AppColors.forestGreen,
        foregroundColor: AppColors.pureWhite,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(context.tr('admin_user_tambah_judul')),
      ),
      body: Column(
        children: [
          _buildHeader(context, textTheme),
          _buildFilterStrip(context),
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
                    onRetry: _loadUsers,
                  )
                : _users.isEmpty
                ? AdminEmptyOrErrorBox(
                    icon: Icons.people_outline_rounded,
                    message: context.tr('admin_user_kosong'),
                  )
                : RefreshIndicator(
                    color: AppColors.forestGreen,
                    onRefresh: _loadUsers,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                      itemCount: _users.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) =>
                          _buildUserCard(context, textTheme, _users[index]),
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
                context.tr('admin_user_judul'),
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.pureWhite,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onSubmitted: (_) => _loadUsers(),
                onChanged: (_) => setState(() {}),
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.bodyText,
                ),
                decoration: InputDecoration(
                  hintText: context.tr('admin_user_cari_hint'),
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
                            _loadUsers();
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.mutedText,
                          ),
                        )
                      : IconButton(
                          onPressed: _loadUsers,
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

  Widget _buildFilterStrip(BuildContext context) {
    final roleChips = <(String?, String)>[
      (null, context.tr('admin_user_tab_semua')),
      ('ROL001', context.tr('admin_user_tab_client')),
      ('ROL002', context.tr('admin_user_tab_counselor')),
      ('ROL003', context.tr('admin_user_tab_admin')),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          ...roleChips.map((chip) {
            final isSelected =
                !_onlyPendingVerification && _selectedRoleId == chip.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(chip.$2),
                selected: isSelected,
                selectedColor: AppColors.forestGreen,
                backgroundColor: AppColors.pureWhite,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.pureWhite
                      : AppColors.forestGreen,
                ),
                side: BorderSide(
                  color: AppColors.forestGreen.withValues(alpha: 0.2),
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedRoleId = chip.$1;
                    _onlyPendingVerification = false;
                  });
                  _loadUsers();
                },
              ),
            );
          }),
          FilterChip(
            label: Text(context.tr('admin_user_filter_pending')),
            selected: _onlyPendingVerification,
            selectedColor: const Color(0xFFB45309),
            backgroundColor: AppColors.pureWhite,
            checkmarkColor: AppColors.pureWhite,
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _onlyPendingVerification
                  ? AppColors.pureWhite
                  : const Color(0xFFB45309),
            ),
            side: BorderSide(
              color: const Color(0xFFB45309).withValues(alpha: 0.35),
            ),
            onSelected: (val) {
              setState(() {
                _onlyPendingVerification = val;
                if (val) _selectedRoleId = 'ROL002';
              });
              _loadUsers();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(
    BuildContext context,
    TextTheme textTheme,
    UserProfile user,
  ) {
    final detail = user.counselorDetail;
    return Material(
      color: AppColors.pureWhite,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openUserDetail(user),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.forestGreen.withValues(alpha: 0.13),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminUserAvatar(
                avatarAsset: user.avatarAsset,
                fullName: user.fullName,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.bodyText,
                            ),
                          ),
                        ),
                        if (user.isVerifiedCounselor)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${user.username} • ${user.userCode}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    if (user.isCounselor && detail != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        [
                          detail.professionTitle,
                          if (detail.specialty.isNotEmpty) detail.specialty,
                        ].join(' • '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        AdminStatusChip.role(context, user.role),
                        if (user.isCounselor && detail != null)
                          AdminStatusChip.verification(
                            context,
                            detail.verificationStatus,
                          ),
                      ],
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
    );
  }
}
