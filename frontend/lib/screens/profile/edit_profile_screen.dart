/// Halaman penyuntingan profil dan pemilihan avatar preset pengguna.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import '../../models/user_gender.dart';
import '../../models/user_profile.dart';
import '../../services/profile_service.dart';
import '../../widgets/common/gender_radio_group.dart';
import '../../widgets/common/teduh_bottom_action_bar.dart';
import '../../widgets/common/teduh_loading_overlay.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../../widgets/inputs/teduh_phone_field.dart';
import '../../widgets/inputs/teduh_text_field.dart';
import '../../widgets/sections/default_section.dart';
import 'widgets/avatar_preset_selector.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfile profile;
  final ProfileService profileService;

  const EditProfileScreen({
    super.key,
    required this.profile,
    required this.profileService,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const int _maxFullNameLength = FormValidator.maxNameLength;
  static const int _maxPhoneDigits = TeduhPhoneField.defaultMaxDigits;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;

  late String _selectedCountryCode;
  late UserGender _selectedGender;
  late String _selectedAvatar;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final parsedPhone = TeduhPhoneField.splitPhoneNumber(
      widget.profile.phoneNumber,
    );
    _selectedCountryCode = parsedPhone.dialCode;

    _fullNameController = TextEditingController(
      text: _clampInitial(widget.profile.fullName, _maxFullNameLength),
    );
    _phoneController = TextEditingController(
      text: _clampInitial(parsedPhone.localNumber, _maxPhoneDigits),
    );
    _selectedGender = widget.profile.gender;
    _selectedAvatar = widget.profile.avatarAsset;

    _fullNameController.addListener(_onFormFieldChanged);
    _phoneController.addListener(_onFormFieldChanged);
  }

  String _clampInitial(String value, int maxLength) {
    if (value.length <= maxLength) return value;
    return value.substring(0, maxLength);
  }

  String _clampTrimmed(String value, int maxLength) {
    final trimmed = value.trim();
    if (trimmed.length <= maxLength) return trimmed;
    return trimmed.substring(0, maxLength);
  }

  void _onFormFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _fullNameController.removeListener(_onFormFieldChanged);
    _phoneController.removeListener(_onFormFieldChanged);
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onGenderChanged(UserGender newGender) {
    setState(() {
      _selectedGender = newGender;
      if (newGender == UserGender.male &&
          !AvatarPresetSelector.malePresets.contains(_selectedAvatar)) {
        _selectedAvatar = AvatarPresetSelector.malePresets.first;
      } else if (newGender == UserGender.female &&
          !AvatarPresetSelector.femalePresets.contains(_selectedAvatar)) {
        _selectedAvatar = AvatarPresetSelector.femalePresets.first;
      }
    });
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final updated = await widget.profileService.updateProfile(
      widget.profile.copyWith(
        fullName: _clampTrimmed(_fullNameController.text, _maxFullNameLength),
        phoneNumber: TeduhPhoneField.formatPhoneNumber(
          _selectedCountryCode,
          _clampTrimmed(_phoneController.text, _maxPhoneDigits),
        ),
        gender: _selectedGender,
        avatarAsset: _selectedAvatar,
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perubahan profil berhasil disimpan.'),
        backgroundColor: AppColors.forestGreen,
      ),
    );
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TeduhLoadingOverlay(
      isLoading: _isSaving,
      message: 'Menyimpan profil...',
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: 'Simpan Perubahan',
          isDisabled: _isSaving,
          onPressed: _saveChanges,
        ),
        body: Column(
          children: [
            const TeduhScrollHeader(
              title: 'Ubah Profil',
              scrollProgress: 1.0,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),
            Expanded(
              child: ColoredBox(
                color: AppColors.warmIvory,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        DefaultSection(
                          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                          showBottomDivider: true,
                          child: Center(
                            child: AvatarPresetSelector(
                              selectedGender: _selectedGender,
                              selectedAvatarAsset: _selectedAvatar,
                              onAvatarSelected: (asset) =>
                                  setState(() => _selectedAvatar = asset),
                            ),
                          ),
                        ),
                        DefaultSection(
                          title: 'Informasi Pribadi',
                          titleStyle: textTheme.titleLarge,
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                          headerSpacing: 14,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                validator: (val) => FormValidator.validateName(
                                  val,
                                  maxLength: _maxFullNameLength,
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
                                initialCountryCode: _selectedCountryCode,
                                maxLength: _maxPhoneDigits,
                                onCountryCodeChanged: (code) =>
                                    _selectedCountryCode = code,
                              ),
                              const SizedBox(height: 14),

                              _buildLabel(textTheme, 'Jenis Kelamin'),
                              GenderRadioGroup(
                                value: _selectedGender,
                                enabled: !_isSaving,
                                onChanged: _onGenderChanged,
                              ),
                            ],
                          ),
                        ),
                      ],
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
}
