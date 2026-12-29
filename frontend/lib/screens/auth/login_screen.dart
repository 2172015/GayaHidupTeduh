/// Halaman masuk akun aplikasi Gaya Hidup Teduh.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import '../../services/auth_service.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/display/teduh_logo.dart';
import '../../widgets/inputs/language_switcher_chip.dart';
import '../../widgets/inputs/teduh_text_field.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final AuthService? authService;

  const LoginScreen({super.key, this.authService});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  late final AuthService _authService;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? SupabaseAuthService();
  }

  @override
  void dispose() {
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final identifier = _usernameController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await _authService.login(identifier, password);
      TextInput.finishAutofillContext(shouldSave: true);
      if (!mounted) return;
      AppNavigator.routeByRole(context, user);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Widget _buildFieldLabel(TextTheme textTheme, String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Text(
          text,
          style: textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.forestGreen,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TeduhLoadingOverlay(
      isLoading: _isLoading,
      message: context.tr('auth_masuk_loading'),
      child: TeduhScaffold(
        backgroundColor: AppColors.warmIvory,
        useGradient: false,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28.0, 56.0, 28.0, 24.0),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const TeduhLogo(width: 250),
                          const SizedBox(height: 24),

                          Text(
                            context.tr('auth_judul_masuk'),
                            style: textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('auth_subjudul_masuk'),
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),

                          _buildFieldLabel(
                            textTheme,
                            context.tr('auth_label_username_email'),
                          ),
                          TeduhTextField(
                            controller: _usernameController,
                            focusNode: _usernameFocusNode,
                            hintText: context.tr('auth_hint_username_email'),
                            maxLength: FormValidator.maxEmailLength,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                            ],
                            onFieldSubmitted: (_) =>
                                _passwordFocusNode.requestFocus(),
                            validator: FormValidator.validateLoginIdentifier,
                          ),
                          const SizedBox(height: 14),

                          _buildFieldLabel(
                            textTheme,
                            context.tr('auth_label_sandi'),
                          ),
                          TeduhTextField(
                            controller: _passwordController,
                            focusNode: _passwordFocusNode,
                            hintText: context.tr('auth_hint_sandi_masuk'),
                            maxLength: FormValidator.maxPasswordLength,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _login(),
                            validator: FormValidator.validateLoginPassword,
                          ),

                          if (_errorMessage != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              _errorMessage!,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],

                          const SizedBox(height: 24),

                          ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            child: Text(context.tr('auth_tombol_masuk')),
                          ),
                          const SizedBox(height: 16),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                context.tr('auth_belum_punya_akun'),
                                style: textTheme.bodySmall,
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (context) =>
                                          const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  context.tr('auth_daftar_disini'),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.forestGreen,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Positioned(
                top: 12,
                right: 20,
                child: LanguageSwitcherChip(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
