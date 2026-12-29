/// Tab Kelola POV Admin: hub Master Data + pengaturan Akun Admin.
library;

import 'package:flutter/material.dart';

import '../../core/config/supabase_config.dart';
import '../../core/l10n/app_i18n.dart';
import '../../core/l10n/locale_controller.dart';
import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../models/user/user_profile.dart';
import '../../services/admin_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/navigation/admin_bottom_nav.dart';
import '../profile/edit_profile_screen.dart';
import 'admin_master_data_screen.dart';
import 'widgets/admin_shared_widgets.dart';

class AdminMasterAccountScreen extends StatefulWidget {
  final AdminService? adminService;
  final ProfileService? profileService;

  const AdminMasterAccountScreen({
    super.key,
    this.adminService,
    this.profileService,
  });

  @override
  State<AdminMasterAccountScreen> createState() =>
      _AdminMasterAccountScreenState();
}

class _AdminMasterAccountScreenState extends State<AdminMasterAccountScreen> {
  late final AdminService _adminService;
  late final ProfileService _profileService;

  UserProfile? _adminProfile;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? SupabaseAdminService();
    _profileService = widget.profileService ?? SupabaseProfileService();
    _loadAdminProfile();
  }

  Future<void> _loadAdminProfile() async {
    try {
      final profile = await _profileService.getProfile(
        AppNavigator.currentUserId,
      );
      if (!mounted) return;
      AppNavigator.setActiveUser(
        fullname: profile.fullName,
        userId: profile.id,
        avatarAsset: profile.avatarAsset,
      );
      setState(() => _adminProfile = profile);
    } catch (e) {
      debugPrint('AdminMasterAccountScreen loadAdminProfile error: $e');
    }
  }

  void _openMaster(AdminMasterSection section) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AdminMasterDataScreen(
          section: section,
          adminService: _adminService,
        ),
      ),
    );
  }

  Future<void> _openEditProfile() async {
    final profile = _adminProfile;
    if (profile == null) return;
    final updated = await Navigator.push<UserProfile>(
      context,
      MaterialPageRoute<UserProfile>(
        builder: (_) => EditProfileScreen(
          profile: profile,
          profileService: _profileService,
        ),
      ),
    );
    if (updated != null && mounted) {
      AppNavigator.setActiveUser(
        fullname: updated.fullName,
        userId: updated.id,
        avatarAsset: updated.avatarAsset,
      );
      setState(() => _adminProfile = updated);
    }
  }

  Future<void> _openChangePasswordDialog() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _AdminChangePasswordDialog(
        profileService: _profileService,
        userId: AppNavigator.currentUserId,
      ),
    );
    if (changed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('admin_akun_sandi_sukses')),
          backgroundColor: AppColors.forestGreen,
        ),
      );
    }
  }

  Future<void> _changeLanguage(String code) async {
    setState(() => _isBusy = true);
    try {
      await LocaleController.instance.applyFromRemote(code);
      final uid = AppNavigator.currentUserId;
      if (uid.isNotEmpty) {
        final client = SupabaseConfig.client;
        final existingRow = await client
            .from('user_settings')
            .select('settings')
            .eq('user_data_id', uid)
            .maybeSingle();

        final merged = <String, dynamic>{
          if (existingRow?['settings'] is Map<String, dynamic>)
            ...(existingRow!['settings'] as Map<String, dynamic>),
          'language': code,
        };
        await client
            .from('user_settings')
            .update({'settings': merged})
            .eq('user_data_id', uid);
      }
    } catch (e) {
      debugPrint('AdminMasterAccountScreen changeLanguage error: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr('admin_keluar_judul'),
      message: context.tr('admin_keluar_pesan'),
      confirmLabel: context.tr('admin_akun_keluar'),
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await AppNavigator.logout(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentLangCode = LocaleController.instance.value.code;
    final profile = _adminProfile;

    return TeduhLoadingOverlay(
      isLoading: _isBusy,
      message: context.tr('admin_memproses'),
      child: Scaffold(
        backgroundColor: AppColors.warmIvory,
        bottomNavigationBar: AdminBottomNav(
          currentIndex: 3,
          onTap: (idx) => AppNavigator.onAdminBottomNavTapped(
            context,
            currentIndex: 3,
            targetIndex: idx,
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.forestGreen,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Row(
                    children: [
                      AdminUserAvatar(
                        avatarAsset:
                            profile?.avatarAsset ??
                            AppNavigator.currentAvatarAsset ??
                            '',
                        fullName:
                            profile?.fullName ?? AppNavigator.currentFullname,
                        size: 50,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile?.fullName ?? AppNavigator.currentFullname,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.pureWhite,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile != null
                                  ? '@${profile.username} • ${profile.userCode}'
                                  : context.tr('admin_kelola_judul'),
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.pureWhite.withValues(
                                  alpha: 0.82,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  Text(
                    context.tr('admin_master_bagian'),
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.forestGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _menuCard(
                    context,
                    textTheme: textTheme,
                    icon: Icons.menu_book_outlined,
                    title: context.tr('admin_master_aspek'),
                    subtitle: context.tr('admin_master_aspek_sub'),
                    onTap: () => _openMaster(AdminMasterSection.diaryAspects),
                  ),
                  _menuCard(
                    context,
                    textTheme: textTheme,
                    icon: Icons.mood_outlined,
                    title: context.tr('admin_master_dimensi'),
                    subtitle: context.tr('admin_master_dimensi_sub'),
                    onTap: () => _openMaster(AdminMasterSection.moodDimensions),
                  ),
                  _menuCard(
                    context,
                    textTheme: textTheme,
                    icon: Icons.confirmation_number_outlined,
                    title: context.tr('admin_master_voucher'),
                    subtitle: context.tr('admin_master_voucher_sub'),
                    onTap: () => _openMaster(AdminMasterSection.vouchers),
                  ),

                  const SizedBox(height: 20),
                  Text(
                    context.tr('admin_akun_bagian'),
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.forestGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (profile != null)
                    _menuCard(
                      context,
                      textTheme: textTheme,
                      icon: Icons.person_outline_rounded,
                      title: context.tr('admin_akun_edit_profil'),
                      onTap: _openEditProfile,
                    ),
                  _menuCard(
                    context,
                    textTheme: textTheme,
                    icon: Icons.lock_outline_rounded,
                    title: context.tr('admin_akun_ubah_sandi'),
                    onTap: _openChangePasswordDialog,
                  ),

                  // Pilihan Bahasa Aplikasi
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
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
                            const Icon(
                              Icons.language_rounded,
                              size: 20,
                              color: AppColors.forestGreen,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              context.tr('admin_akun_bahasa'),
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.bodyText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            _langChip(
                              'system',
                              context.tr('admin_akun_bahasa_sistem'),
                              currentLangCode == 'system',
                            ),
                            _langChip(
                              'id',
                              'Indonesia',
                              currentLangCode == 'id',
                            ),
                            _langChip('en', 'English', currentLangCode == 'en'),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _confirmLogout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.errorRed,
                        side: const BorderSide(color: AppColors.errorRed),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 19),
                      label: Text(context.tr('admin_akun_keluar')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _langChip(String code, String label, bool selected) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.forestGreen,
      backgroundColor: AppColors.warmIvory,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.pureWhite : AppColors.forestGreen,
      ),
      onSelected: (_) => _changeLanguage(code),
    );
  }

  Widget _menuCard(
    BuildContext context, {
    required TextTheme textTheme,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.forestGreen.withValues(alpha: 0.13),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.softMint.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.forestGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.bodyText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null && subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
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
  }
}

class _AdminChangePasswordDialog extends StatefulWidget {
  final ProfileService profileService;
  final String userId;

  const _AdminChangePasswordDialog({
    required this.profileService,
    required this.userId,
  });

  @override
  State<_AdminChangePasswordDialog> createState() =>
      _AdminChangePasswordDialogState();
}

class _AdminChangePasswordDialogState
    extends State<_AdminChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.profileService.changePassword(
        userId: widget.userId,
        oldPassword: _oldCtrl.text,
        newPassword: _newCtrl.text,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      backgroundColor: AppColors.warmIvory,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        context.tr('admin_akun_ubah_sandi'),
        style: textTheme.titleMedium?.copyWith(
          color: AppColors.forestGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _error!,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.errorRed,
                    ),
                  ),
                ),
              ],
              TextFormField(
                controller: _oldCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: context.tr('admin_akun_sandi_lama'),
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? context.tr('val_wajib_diisi')
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _newCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: context.tr('admin_akun_sandi_baru'),
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? context.tr('admin_galat_sandi')
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _confirmCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: context.tr('admin_akun_sandi_konfirmasi'),
                ),
                validator: (v) => v != _newCtrl.text
                    ? context.tr('admin_akun_sandi_tidak_cocok')
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(context.tr('batal')),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          style: FilledButton.styleFrom(backgroundColor: AppColors.forestGreen),
          child: Text(context.tr('admin_simpan')),
        ),
      ],
    );
  }
}
