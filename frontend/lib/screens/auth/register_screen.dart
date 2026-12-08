/// Halaman pendaftaran akun baru aplikasi Gaya Hidup Teduh.
library;

import 'package:flutter/material.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import '../../models/user/user_gender.dart';
import '../../models/user/user_model.dart';
import '../../models/user/user_profile.dart';
import '../../services/auth_service.dart';
import '../../widgets/inputs/gender_radio_group.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/display/teduh_logo.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/inputs/password_strength_checklist.dart';
import '../../widgets/inputs/teduh_phone_field.dart';
import '../../widgets/inputs/teduh_text_field.dart';

class RegisterScreen extends StatefulWidget {
  final AuthService? authService;

  /// Target aksi ketika teks "Syarat & Ketentuan" diketuk.
  /// Masih bernilai `null` sampai halaman Terms & Service tersedia.
  final VoidCallback? onTermsPressed;

  const RegisterScreen({super.key, this.authService, this.onTermsPressed});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const int _maxFullNameLength = FormValidator.maxNameLength;
  static const int _maxUsernameLength = FormValidator.maxUsernameLength;
  static const int _maxEmailLength = FormValidator.maxEmailLength;
  static const int _maxPhoneDigits = TeduhPhoneField.defaultMaxDigits;
  static const int _maxPasswordLength = FormValidator.maxPasswordLength;

  final _formKey = GlobalKey<FormState>();
  late final AuthService _authService;

  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _errorMessage;
  String _selectedCountryCode = '+62';
  UserGender _selectedGender = UserGender.preferNotToSay;

  bool _agreedToTerms = false;
  bool _agreedToCounselorAccess = false;
  bool _agreedToPromoEmails = false;
  bool _showConsentError = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? SupabaseAuthService();
    _fullNameController.addListener(_onFieldChanged);
    _usernameController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  String _clampTrimmed(String value, int maxLength) {
    final trimmed = value.trim();
    if (trimmed.length <= maxLength) return trimmed;
    return trimmed.substring(0, maxLength);
  }

  String _clampRaw(String value, int maxLength) {
    if (value.length <= maxLength) return value;
    return value.substring(0, maxLength);
  }

  @override
  void dispose() {
    _fullNameController.removeListener(_onFieldChanged);
    _usernameController.removeListener(_onFieldChanged);
    _emailController.removeListener(_onFieldChanged);
    _phoneController.removeListener(_onFieldChanged);
    _fullNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    final isFormValid = _formKey.currentState!.validate();
    final isConsentValid = _agreedToTerms && _agreedToCounselorAccess;

    if (!isConsentValid) {
      setState(() => _showConsentError = true);
    }
    if (!isFormValid || !isConsentValid) return;

    setState(() {
      _showConsentError = false;
      _errorMessage = null;
      _isLoading = true;
    });

    final draftUser = UserModel(
      username: _clampTrimmed(_usernameController.text, _maxUsernameLength),
      email: _clampTrimmed(_emailController.text, _maxEmailLength),
      fullName: _clampTrimmed(_fullNameController.text, _maxFullNameLength),
      phoneNumber: TeduhPhoneField.formatPhoneNumber(
        _selectedCountryCode,
        _clampTrimmed(_phoneController.text, _maxPhoneDigits),
      ),
      gender: _selectedGender,
      profilePicture: UserProfile.defaultAvatarForGender(_selectedGender),
      acceptsPromoEmails: _agreedToPromoEmails,
      password: _clampRaw(_passwordController.text, _maxPasswordLength),
      createdAt: DateTime.now(),
    );

    try {
      final registeredUser = await _authService.register(draftUser);
      if (!mounted) return;
      AppNavigator.routeByRole(context, registeredUser);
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

  Widget _buildLabelWithCounter({
    required TextTheme textTheme,
    required String label,
    required int currentLength,
    required int maxLength,
  }) {
    final isAtLimit = currentLength >= maxLength;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.forestGreen,
            ),
          ),
          Text(
            '$currentLength/$maxLength',
            style: textTheme.labelSmall?.copyWith(
              fontSize: 11,
              fontWeight: isAtLimit ? FontWeight.w700 : FontWeight.w400,
              color: isAtLimit ? AppColors.errorRed : AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentCheckbox({
    required bool value,
    required ValueChanged<bool> onChanged,
    required Widget label,
    bool hasError = false,
  }) {
    return InkWell(
      onTap: _isLoading ? null : () => onChanged(!value),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                onChanged: _isLoading
                    ? null
                    : (checked) => onChanged(checked ?? false),
                activeColor: AppColors.forestGreen,
                checkColor: AppColors.pureWhite,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                side: BorderSide(
                  color: hasError
                      ? AppColors.errorRed
                      : AppColors.forestGreen.withValues(alpha: 0.55),
                  width: 1.4,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: label,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final termsHasError = _showConsentError && !_agreedToTerms;
    final dataAccessHasError = _showConsentError && !_agreedToCounselorAccess;

    return TeduhLoadingOverlay(
      isLoading: _isLoading,
      message: 'Menyiapkan akunmu...',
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
                      'Buat Akun Baru',
                      style: textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Mulai perjalanan tenangmu bersama Teduh',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    _buildLabelWithCounter(
                      textTheme: textTheme,
                      label: 'Nama Lengkap',
                      currentLength: _fullNameController.text.length,
                      maxLength: _maxFullNameLength,
                    ),
                    TeduhTextField(
                      controller: _fullNameController,
                      hintText: 'Masukkan nama lengkap',
                      maxLength: _maxFullNameLength,
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => FormValidator.validateName(
                        v,
                        maxLength: _maxFullNameLength,
                      ),
                    ),
                    const SizedBox(height: 14),

                    _buildLabelWithCounter(
                      textTheme: textTheme,
                      label: 'Username',
                      currentLength: _usernameController.text.length,
                      maxLength: _maxUsernameLength,
                    ),
                    TeduhTextField(
                      controller: _usernameController,
                      hintText: 'Masukkan username',
                      maxLength: _maxUsernameLength,
                      validator: (v) => FormValidator.validateUsername(
                        v,
                        maxLength: _maxUsernameLength,
                      ),
                    ),
                    const SizedBox(height: 14),

                    _buildLabelWithCounter(
                      textTheme: textTheme,
                      label: 'Email',
                      currentLength: _emailController.text.length,
                      maxLength: _maxEmailLength,
                    ),
                    TeduhTextField(
                      controller: _emailController,
                      hintText: 'contoh@email.com',
                      maxLength: _maxEmailLength,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => FormValidator.validateEmail(
                        v,
                        maxLength: _maxEmailLength,
                      ),
                    ),
                    const SizedBox(height: 14),

                    _buildLabelWithCounter(
                      textTheme: textTheme,
                      label: 'Nomor Telepon',
                      currentLength: _phoneController.text.length,
                      maxLength: _maxPhoneDigits,
                    ),
                    TeduhPhoneField(
                      controller: _phoneController,
                      maxLength: _maxPhoneDigits,
                      onCountryCodeChanged: (code) =>
                          _selectedCountryCode = code,
                    ),
                    const SizedBox(height: 14),

                    _buildFieldLabel(textTheme, 'Jenis Kelamin'),
                    GenderRadioGroup(
                      value: _selectedGender,
                      enabled: !_isLoading,
                      onChanged: (gender) =>
                          setState(() => _selectedGender = gender),
                    ),
                    const SizedBox(height: 14),

                    _buildFieldLabel(textTheme, 'Kata Sandi'),
                    TeduhTextField(
                      controller: _passwordController,
                      hintText: 'Buat kata sandi',
                      maxLength: _maxPasswordLength,
                      isPassword: true,
                      validator: (v) => FormValidator.validatePassword(
                        v,
                        maxLength: _maxPasswordLength,
                      ),
                    ),
                    PasswordStrengthChecklist(
                      passwordController: _passwordController,
                    ),
                    const SizedBox(height: 14),

                    _buildFieldLabel(textTheme, 'Konfirmasi Kata Sandi'),
                    TeduhTextField(
                      controller: _confirmPasswordController,
                      hintText: 'Ulangi kata sandi',
                      maxLength: _maxPasswordLength,
                      isPassword: true,
                      onFieldSubmitted: (_) => _submitRegister(),
                      validator: (v) => FormValidator.validateConfirmPassword(
                        v,
                        _passwordController.text,
                        maxLength: _maxPasswordLength,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Persetujuan Pengguna
                    _buildConsentCheckbox(
                      value: _agreedToTerms,
                      hasError: termsHasError,
                      onChanged: (val) => setState(() {
                        _agreedToTerms = val;
                        if (_agreedToTerms && _agreedToCounselorAccess) {
                          _showConsentError = false;
                        }
                      }),
                      label: Text.rich(
                        TextSpan(
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.bodyText,
                            height: 1.4,
                          ),
                          children: [
                            const TextSpan(text: 'Saya menyetujui '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: GestureDetector(
                                onTap: widget.onTermsPressed,
                                child: Text(
                                  'Syarat & Ketentuan',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.forestGreen,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                            const TextSpan(text: ' layanan Gaya Hidup Teduh. '),
                            TextSpan(
                              text: '*',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    _buildConsentCheckbox(
                      value: _agreedToCounselorAccess,
                      hasError: dataAccessHasError,
                      onChanged: (val) => setState(() {
                        _agreedToCounselorAccess = val;
                        if (_agreedToTerms && _agreedToCounselorAccess) {
                          _showConsentError = false;
                        }
                      }),
                      label: Text.rich(
                        TextSpan(
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.bodyText,
                            height: 1.4,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Saya menyetujui bahwa riwayat mood dan riwayat diary saya dapat dilihat oleh konselor untuk keperluan pendampingan. ',
                            ),
                            TextSpan(
                              text: '*',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    _buildConsentCheckbox(
                      value: _agreedToPromoEmails,
                      onChanged: (val) =>
                          setState(() => _agreedToPromoEmails = val),
                      label: Text(
                        'Saya bersedia menerima email penawaran, promosi, dan informasi menarik lainnya dari Gaya Hidup Teduh. (Opsional)',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText,
                          height: 1.4,
                        ),
                      ),
                    ),

                    if (termsHasError || dataAccessHasError) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Text(
                            'Harap centang kedua persetujuan wajib (*) untuk melanjutkan pendaftaran.',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.errorRed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.errorRed,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    const SizedBox(height: 22),

                    ElevatedButton(
                      onPressed: _isLoading ? null : _submitRegister,
                      child: const Text('Daftar'),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Sudah punya akun? ', style: textTheme.bodySmall),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            'Masuk di sini',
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
