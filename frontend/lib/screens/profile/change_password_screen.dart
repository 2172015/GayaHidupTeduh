/// Halaman pembaruan kata sandi akun pengguna.
library;

import 'package:flutter/material.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import '../../services/profile_service.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/inputs/password_strength_checklist.dart';
import '../../widgets/inputs/teduh_text_field.dart';
import '../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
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
        SnackBar(
          content: Text(context.tr('sandi_sukses')),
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
      message: context.tr('sandi_loading'),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: context.tr('sandi_tombol_simpan'),
          isDisabled: _isSaving,
          onPressed: _submitPasswordChange,
        ),
        body: Column(
          children: [
            const TeduhScrollHeader(
              title: null,
              scrollProgress: 1.0,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),
            DefaultHeroSection(
              backgroundColor: AppColors.forestGreen,
              title: context.tr('sandi_judul'),
              titleStyle: textTheme.displaySmall,
              subtitle: context.tr('sandi_subjudul'),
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
                          _buildLabel(
                            textTheme,
                            context.tr('sandi_lama_label'),
                          ),
                          TeduhTextField(
                            controller: _oldPasswordController,
                            hintText: context.tr('sandi_lama_hint'),
                            isPassword: true,
                            validator: (val) => (val == null || val.isEmpty)
                                ? context.tr('sandi_lama_wajib')
                                : null,
                          ),
                          const SizedBox(height: 14),

                          _buildLabel(
                            textTheme,
                            context.tr('sandi_baru_label'),
                          ),
                          TeduhTextField(
                            controller: _newPasswordController,
                            hintText: context.tr('sandi_baru_hint'),
                            isPassword: true,
                            validator: FormValidator.validatePassword,
                          ),
                          PasswordStrengthChecklist(
                            passwordController: _newPasswordController,
                          ),
                          const SizedBox(height: 14),

                          _buildLabel(
                            textTheme,
                            context.tr('sandi_konfirmasi_label'),
                          ),
                          TeduhTextField(
                            controller: _confirmPasswordController,
                            hintText: context.tr('sandi_konfirmasi_hint'),
                            isPassword: true,
                            onFieldSubmitted: (_) => _submitPasswordChange(),
                            validator: (val) =>
                                FormValidator.validateConfirmPassword(
                                  val,
                                  _newPasswordController.text,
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
