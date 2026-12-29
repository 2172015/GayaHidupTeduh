/// Halaman form POV Admin untuk membuat akun baru (RPC admin_create_user)
/// atau memperbarui data pengguna yang sudah ada.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../models/counseling/verification_doc.dart';
import '../../models/user/role_model.dart';
import '../../models/user/user_gender.dart';
import '../../models/user/user_profile.dart';
import '../../services/admin_service.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/inputs/gender_radio_group.dart';
import '../../widgets/inputs/teduh_phone_field.dart';
import '../../widgets/inputs/teduh_text_field.dart';
import '../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import '../../widgets/sections/default_section.dart';

class AdminUserFormScreen extends StatefulWidget {
  final AdminService? adminService;
  final UserProfile? existingUser;
  final String initialRoleId;

  const AdminUserFormScreen({
    super.key,
    this.adminService,
    this.existingUser,
    this.initialRoleId = 'ROL002',
  });

  @override
  State<AdminUserFormScreen> createState() => _AdminUserFormScreenState();
}

class _AdminUserFormScreenState extends State<AdminUserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AdminService _adminService;

  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _usernameController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;
  late final TextEditingController _professionController;
  late final TextEditingController _specialtyController;
  late final TextEditingController _feeController;

  late String _selectedRoleId;
  late String _selectedCountryCode;
  late UserGender _selectedGender;
  CounselorVerificationStatus _initialVerifStatus =
      CounselorVerificationStatus.verified;
  bool _obscurePassword = true;
  bool _isSaving = false;

  bool get _isEditMode => widget.existingUser != null;
  bool get _isCounselor => _selectedRoleId == 'ROL002';

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? SupabaseAdminService();
    final user = widget.existingUser;
    final detail = user?.counselorDetail;
    final parsedPhone = TeduhPhoneField.splitPhoneNumber(
      user?.phoneNumber ?? '',
    );

    _selectedRoleId = user?.role.id ?? widget.initialRoleId;
    _selectedCountryCode = parsedPhone.dialCode;
    _selectedGender = user?.gender ?? UserGender.preferNotToSay;

    _emailController = TextEditingController(text: user?.email ?? '');
    _passwordController = TextEditingController();
    _usernameController = TextEditingController(text: user?.username ?? '');
    _fullNameController = TextEditingController(text: user?.fullName ?? '');
    _phoneController = TextEditingController(text: parsedPhone.localNumber);
    _bioController = TextEditingController(text: user?.bio ?? '');
    _professionController = TextEditingController(
      text: detail?.professionTitle ?? '',
    );
    _specialtyController = TextEditingController(text: detail?.specialty ?? '');
    _feeController = TextEditingController(
      text: (detail?.feePerSession ?? 150000).toString(),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _professionController.dispose();
    _specialtyController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final rawLocalPhone = _phoneController.text.trim();
      final formattedPhone = rawLocalPhone.isEmpty
          ? ''
          : TeduhPhoneField.formatPhoneNumber(
              _selectedCountryCode,
              rawLocalPhone,
            );
      final parsedFee = int.tryParse(_feeController.text.trim()) ?? 150000;

      if (_isEditMode) {
        await _adminService.updateUser(
          userId: widget.existingUser!.id,
          fullName: _fullNameController.text.trim(),
          username: _usernameController.text.trim(),
          phone: formattedPhone,
          gender: _selectedGender,
          bio: _bioController.text.trim(),
          isCounselor: _isCounselor,
          professionTitle: _isCounselor
              ? _professionController.text.trim()
              : null,
          specialty: _isCounselor ? _specialtyController.text.trim() : null,
          defaultFee: _isCounselor ? parsedFee : null,
        );
      } else {
        await _adminService.createUser(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          username: _usernameController.text.trim(),
          fullName: _fullNameController.text.trim(),
          roleId: _selectedRoleId,
          gender: _selectedGender,
          phone: formattedPhone,
          bio: _bioController.text.trim(),
          professionTitle: _isCounselor
              ? _professionController.text.trim()
              : null,
          specialty: _isCounselor ? _specialtyController.text.trim() : null,
          defaultFee: _isCounselor ? parsedFee : null,
          verificationStatus: _initialVerifStatus,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              _isEditMode
                  ? 'admin_user_update_sukses'
                  : 'admin_user_buat_sukses',
            ),
          ),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TeduhLoadingOverlay(
      isLoading: _isSaving,
      message: context.tr('admin_memproses'),
      child: Scaffold(
        backgroundColor: AppColors.warmIvory,
        bottomNavigationBar: TeduhBottomActionBar.primary(
          label: context.tr(
            _isEditMode ? 'admin_simpan_perubahan' : 'admin_simpan',
          ),
          isDisabled: _isSaving,
          onPressed: _submit,
        ),
        body: Column(
          children: [
            TeduhScrollHeader(
              title: context.tr(
                _isEditMode
                    ? 'admin_user_edit_judul'
                    : 'admin_user_tambah_judul',
              ),
              scrollProgress: 1.0,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      DefaultSection(
                        title: context.tr('profil_edit_info_pribadi'),
                        titleStyle: textTheme.titleLarge,
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                        headerSpacing: 14,
                        showBottomDivider: _isCounselor,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!_isEditMode) ...[
                              _buildLabel(
                                textTheme,
                                context.tr('admin_label_peran'),
                              ),
                              Wrap(
                                spacing: 8,
                                children: [
                                  _buildRoleChoice(
                                    RoleModel.counselor.id,
                                    context.tr('admin_user_tab_counselor'),
                                  ),
                                  _buildRoleChoice(
                                    RoleModel.client.id,
                                    context.tr('admin_user_tab_client'),
                                  ),
                                  _buildRoleChoice(
                                    RoleModel.admin.id,
                                    context.tr('admin_user_tab_admin'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              _buildLabel(
                                textTheme,
                                context.tr('admin_label_email'),
                              ),
                              TeduhTextField(
                                controller: _emailController,
                                hintText: context.tr('admin_hint_email'),
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  final val = (v ?? '').trim();
                                  if (val.isEmpty || !val.contains('@')) {
                                    return context.tr('admin_galat_email');
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),

                              _buildLabel(
                                textTheme,
                                context.tr('admin_label_sandi'),
                              ),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                validator: (v) => (v == null || v.length < 6)
                                    ? context.tr('admin_galat_sandi')
                                    : null,
                                decoration: InputDecoration(
                                  hintText: context.tr('admin_hint_sandi'),
                                  filled: true,
                                  fillColor: AppColors.pureWhite,
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: AppColors.forestGreen.withValues(
                                        alpha: 0.2,
                                      ),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: AppColors.forestGreen.withValues(
                                        alpha: 0.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],

                            _buildLabel(
                              textTheme,
                              context.tr('admin_label_username'),
                            ),
                            TeduhTextField(
                              controller: _usernameController,
                              hintText: context.tr('admin_hint_username'),
                              maxLength: 30,
                              validator: (v) {
                                final val = (v ?? '').trim();
                                if (val.length < 3 || val.contains(' ')) {
                                  return context.tr('admin_galat_username');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            _buildLabel(
                              textTheme,
                              _isCounselor
                                  ? context.tr('profil_edit_nama_gelar')
                                  : context.tr('auth_label_nama_lengkap'),
                            ),
                            TeduhTextField(
                              controller: _fullNameController,
                              hintText: _isCounselor
                                  ? context.tr('profil_edit_hint_nama_gelar')
                                  : context.tr('auth_hint_nama_lengkap'),
                              maxLength: 100,
                              textCapitalization: TextCapitalization.words,
                              validator: (v) =>
                                  (v == null || v.trim().length < 2)
                                  ? context.tr('val_wajib_diisi')
                                  : null,
                            ),
                            const SizedBox(height: 14),

                            _buildLabel(
                              textTheme,
                              context.tr('auth_label_telepon'),
                            ),
                            TeduhPhoneField(
                              controller: _phoneController,
                              initialCountryCode: _selectedCountryCode,
                              onCountryCodeChanged: (code) =>
                                  _selectedCountryCode = code,
                            ),
                            const SizedBox(height: 14),

                            _buildLabel(
                              textTheme,
                              context.tr('auth_label_gender'),
                            ),
                            GenderRadioGroup(
                              value: _selectedGender,
                              enabled: !_isSaving,
                              onChanged: (g) =>
                                  setState(() => _selectedGender = g),
                            ),
                            const SizedBox(height: 14),

                            _buildLabel(
                              textTheme,
                              context.tr('profil_edit_bio'),
                            ),
                            TeduhTextField(
                              controller: _bioController,
                              hintText: context.tr('profil_edit_hint_bio'),
                              maxLength: 250,
                              maxLines: 3,
                              minLines: 2,
                              textCapitalization: TextCapitalization.sentences,
                            ),
                          ],
                        ),
                      ),

                      if (_isCounselor)
                        DefaultSection(
                          title: context.tr('profil_edit_info_praktik'),
                          titleStyle: textTheme.titleLarge,
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                          headerSpacing: 14,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(
                                textTheme,
                                context.tr('profil_edit_profesi'),
                              ),
                              TeduhTextField(
                                controller: _professionController,
                                hintText: context.tr(
                                  'profil_edit_hint_profesi',
                                ),
                                maxLength: 60,
                                textCapitalization: TextCapitalization.words,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? context.tr('val_wajib_diisi')
                                    : null,
                              ),
                              const SizedBox(height: 14),

                              _buildLabel(
                                textTheme,
                                context.tr('profil_edit_spesialisasi'),
                              ),
                              TeduhTextField(
                                controller: _specialtyController,
                                hintText: context.tr(
                                  'profil_edit_hint_spesialisasi',
                                ),
                                maxLength: 80,
                                textCapitalization: TextCapitalization.words,
                              ),
                              const SizedBox(height: 14),

                              _buildLabel(
                                textTheme,
                                context.tr('profil_edit_tarif'),
                              ),
                              TeduhTextField(
                                controller: _feeController,
                                hintText: context.tr('profil_edit_hint_tarif'),
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (v) {
                                  final n = int.tryParse((v ?? '').trim());
                                  if (n == null || n < 0) {
                                    return context.tr(
                                      'profil_edit_galat_tarif',
                                    );
                                  }
                                  return null;
                                },
                              ),
                              if (!_isEditMode) ...[
                                const SizedBox(height: 14),
                                _buildLabel(
                                  textTheme,
                                  context.tr('admin_label_status_verif_awal'),
                                ),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    ChoiceChip(
                                      label: Text(
                                        context.tr(
                                          'admin_verif_status_verified',
                                        ),
                                      ),
                                      selected:
                                          _initialVerifStatus ==
                                          CounselorVerificationStatus.verified,
                                      selectedColor: AppColors.forestGreen,
                                      labelStyle: TextStyle(
                                        color:
                                            _initialVerifStatus ==
                                                CounselorVerificationStatus
                                                    .verified
                                            ? AppColors.pureWhite
                                            : AppColors.forestGreen,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      onSelected: (_) => setState(
                                        () => _initialVerifStatus =
                                            CounselorVerificationStatus
                                                .verified,
                                      ),
                                    ),
                                    ChoiceChip(
                                      label: Text(
                                        context.tr(
                                          'admin_verif_status_pending',
                                        ),
                                      ),
                                      selected:
                                          _initialVerifStatus ==
                                          CounselorVerificationStatus.pending,
                                      selectedColor: AppColors.forestGreen,
                                      labelStyle: TextStyle(
                                        color:
                                            _initialVerifStatus ==
                                                CounselorVerificationStatus
                                                    .pending
                                            ? AppColors.pureWhite
                                            : AppColors.forestGreen,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      onSelected: (_) => setState(
                                        () => _initialVerifStatus =
                                            CounselorVerificationStatus.pending,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleChoice(String roleId, String label) {
    final isSelected = _selectedRoleId == roleId;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.forestGreen,
      backgroundColor: AppColors.pureWhite,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.pureWhite : AppColors.forestGreen,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => setState(() => _selectedRoleId = roleId),
    );
  }

  Widget _buildLabel(TextTheme textTheme, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.forestGreen,
        ),
      ),
    );
  }
}
