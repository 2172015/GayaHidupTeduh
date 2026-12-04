/// Halaman masuk akun aplikasi Gaya Hidup Teduh.
library;

import 'package:flutter/material.dart';
import 'package:gaya_hidup_teduh/core/utils/form_validator.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/display/teduh_logo.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/inputs/teduh_text_field.dart';
import '../home/client/home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    if (username == 'User' && password == '123456') {
      AppNavigator.setActiveUser(fullname: username);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (context) => HomeScreen(fullname: username),
        ),
      );
    } else if (username.toLowerCase() == 'counselor' && password == '123456') {
      AppNavigator.setActiveCounselor(
        counselorId: 'c2',
        fullname: 'Clara Elson, Psikolog',
      );
      AppNavigator.toCounselorDashboard(context);
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Username/Email atau kata sandi salah. (Demo: User / counselor | 123456)';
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
      message: 'Masuk ke akunmu...',
      child: TeduhScaffold(
        backgroundColor: AppColors.warmIvory,
        useGradient: false,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 28.0,
                vertical: 24.0,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const TeduhLogo(width: 250),
                    const SizedBox(height: 24),

                    Text(
                      'Selamat Datang Kembali',
                      style: textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Lanjutkan perjalanan tenangmu bersama Teduh',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    _buildFieldLabel(textTheme, 'Username/Email'),
                    TeduhTextField(
                      controller: _usernameController,
                      hintText: 'Masukkan Username atau Email',
                      maxLength: FormValidator.maxEmailLength,
                      validator: FormValidator.validateLoginIdentifier,
                    ),
                    const SizedBox(height: 14),

                    _buildFieldLabel(textTheme, 'Kata Sandi'),
                    TeduhTextField(
                      controller: _passwordController,
                      hintText: 'Masukkan kata sandi',
                      maxLength: FormValidator.maxPasswordLength,
                      isPassword: true,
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
                      child: const Text('Masuk'),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Belum punya akun? ', style: textTheme.bodySmall),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (context) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Daftar di sini',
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
      ),
    );
  }
}
