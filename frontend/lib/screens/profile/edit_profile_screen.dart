/// Halaman penyuntingan profil dan pemilihan avatar preset pengguna.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import '../../models/user_gender.dart';
import '../../models/user_profile.dart';
import '../../services/profile_service.dart';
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
  static const int _maxFirstNameLength = 30;
  static const int _maxLastNameLength = 30;
  static const int _maxPhoneDigits = TeduhPhoneField.defaultMaxDigits;
  static const int _maxBioLength = 120;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;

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

    _firstNameController = TextEditingController(
      text: _clampInitial(widget.profile.firstName, _maxFirstNameLength),
    );
    _lastNameController = TextEditingController(
      text: _clampInitial(widget.profile.lastName, _maxLastNameLength),
    );
    _phoneController = TextEditingController(
      text: _clampInitial(parsedPhone.localNumber, _maxPhoneDigits),
    );
    _bioController = TextEditingController(
      text: _clampInitial(widget.profile.description, _maxBioLength),
    );
    _selectedGender = widget.profile.gender;
    _selectedAvatar = widget.profile.avatarAsset;

    _firstNameController.addListener(_onFormFieldChanged);
    _lastNameController.addListener(_onFormFieldChanged);
    _phoneController.addListener(_onFormFieldChanged);
    _bioController.addListener(_onFormFieldChanged);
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
    _firstNameController.removeListener(_onFormFieldChanged);
    _lastNameController.removeListener(_onFormFieldChanged);
    _phoneController.removeListener(_onFormFieldChanged);
    _bioController.removeListener(_onFormFieldChanged);
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onGenderChanged(UserGender? newGender) {
    if (newGender == null) return;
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
        firstName: _clampTrimmed(
          _firstNameController.text,
          _maxFirstNameLength,
        ),
        lastName: _clampTrimmed(_lastNameController.text, _maxLastNameLength),
        phoneNumber: TeduhPhoneField.formatPhoneNumber(
          _selectedCountryCode,
          _clampTrimmed(_phoneController.text, _maxPhoneDigits),
        ),
        gender: _selectedGender,
        description: _clampTrimmed(_bioController.text, _maxBioLength),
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
          label: 'Save Changes',
          isDisabled: _isSaving,
          onPressed: _saveChanges,
        ),
        body: Column(
          children: [
            const TeduhScrollHeader(
              title: 'Edit Profile',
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
                                label: 'Nama Depan',
                                currentLength: _firstNameController.text.length,
                                maxLength: _maxFirstNameLength,
                              ),
                              TeduhTextField(
                                controller: _firstNameController,
                                hintText: 'Masukkan nama depan',
                                maxLength: _maxFirstNameLength,
                                textCapitalization: TextCapitalization.words,
                                validator: (val) => FormValidator.validateName(
                                  val,
                                  fieldName: 'Nama Depan',
                                ),
                              ),
                              const SizedBox(height: 14),

                              _buildLabelWithCounter(
                                textTheme: textTheme,
                                label: 'Nama Belakang',
                                currentLength: _lastNameController.text.length,
                                maxLength: _maxLastNameLength,
                              ),
                              TeduhTextField(
                                controller: _lastNameController,
                                hintText: 'Masukkan nama belakang',
                                maxLength: _maxLastNameLength,
                                textCapitalization: TextCapitalization.words,
                                validator: (val) => FormValidator.validateName(
                                  val,
                                  fieldName: 'Nama Belakang',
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.pureWhite,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.forestGreen.withValues(
                                      alpha: 0.35,
                                    ),
                                    width: 1.2,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<UserGender>(
                                    value: _selectedGender,
                                    isExpanded: true,
                                    dropdownColor: AppColors.pureWhite,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: AppColors.forestGreen,
                                    ),
                                    style: textTheme.bodyMedium,
                                    items: UserGender.values.map((g) {
                                      return DropdownMenuItem(
                                        value: g,
                                        child: Text(g.label),
                                      );
                                    }).toList(),
                                    onChanged: _onGenderChanged,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              _buildLabelWithCounter(
                                textTheme: textTheme,
                                label: 'Bio Singkat',
                                currentLength: _bioController.text.length,
                                maxLength: _maxBioLength,
                              ),
                              TeduhTextField(
                                controller: _bioController,
                                hintText: 'Ceritakan sedikit tentang dirimu...',
                                maxLines: 3,
                                maxLength: _maxBioLength,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                validator: (val) {
                                  if ((val ?? '').trim().length >
                                      _maxBioLength) {
                                    return 'Bio maksimal $_maxBioLength karakter';
                                  }
                                  return null;
                                },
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
