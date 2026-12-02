/// Halaman pembaruan kata sandi akun pengguna.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import '../../services/profile_service.dart';
import '../../widgets/common/teduh_bottom_action_bar.dart';
import '../../widgets/common/teduh_loading_overlay.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../../widgets/inputs/password_strength_checklist.dart';
import '../../widgets/inputs/teduh_text_field.dart';
import '../../widgets/sections/default_hero_section.dart';
import '../../widgets/sections/default_section.dart';

class ChangePasswordScreen extends StatefulWidget {
  final String userId;
  final ProfileService profileService;

  const ChangePasswordScreen({
    super.key,
    required this.userId,
    required this.profileService,
  });

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitPasswordChange() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await widget.profileService.changePassword(
        userId: widget.userId,
        oldPassword: _oldPasswordController.text,
        newPassword: _newPasswordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kata sandi berhasil diperbarui.'),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context);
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
      message: 'Memperbarui kata sandi...',
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: 'Simpan Kata Sandi',
          isDisabled: _isSaving,
          onPressed: _submitPasswordChange,
        ),
        body: Column(
          children: [
            const TeduhScrollHeader(
              title: 'Ubah Kata Sandi',
              scrollProgress: 1.0,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),
            DefaultHeroSection(
              backgroundColor: AppColors.forestGreen,
              title: 'Ubah Kata Sandi',
              titleStyle: textTheme.displaySmall,
              subtitle: 'Masukkan kata sandi lama terlebih dahulu, lalu buat kata sandi baru minimal 8 karakter.',
            ),
            Expanded(
              child: ColoredBox(
                color: AppColors.warmIvory,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Form(
                    key: _formKey,
                    child: DefaultSection(
                      padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel(textTheme, 'Kata Sandi Lama'),
                          TeduhTextField(
                            controller: _oldPasswordController,
                            hintText: 'Masukkan kata sandi saat ini',
                            isPassword: true,
                            validator: (val) => (val == null || val.isEmpty)
                                ? 'Kata sandi lama wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 14),

                          _buildLabel(textTheme, 'Kata Sandi Baru'),
                          TeduhTextField(
                            controller: _newPasswordController,
                            hintText: 'Minimal 8 karakter',
                            isPassword: true,
                            validator: FormValidator.validatePassword,
                          ),
                          PasswordStrengthChecklist(
                            passwordController: _newPasswordController,
                          ),
                          const SizedBox(height: 14),

                          _buildLabel(textTheme, 'Konfirmasi Kata Sandi Baru'),
                          TeduhTextField(
                            controller: _confirmPasswordController,
                            hintText: 'Ulangi kata sandi baru',
                            isPassword: true,
                            onFieldSubmitted: (_) => _submitPasswordChange(),
                            validator: (val) =>
                                FormValidator.validateConfirmPassword(
                                  val,
                                  _newPasswordController.text,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              'Catatan uji coba mock: kata sandi default awal adalah "password123".',
                              style: textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(TextTheme textTheme, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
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
