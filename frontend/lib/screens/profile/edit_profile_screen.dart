/// Halaman penyuntingan profil bersama untuk Klien dan Konselor.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import '../../models/counseling/counselor_detail.dart';
import '../../models/user/user_gender.dart';
import '../../models/user/user_profile.dart';
import '../../services/profile_service.dart';
import '../../widgets/inputs/gender_radio_group.dart';
import '../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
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
  static const int _maxProfessionLength = 40;
  static const int _maxSpecialtyLength = 60;
  static const int _maxBioLength = 250;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _professionController;
  late final TextEditingController _specialtyController;
  late final TextEditingController _feeController;
  late final TextEditingController _bioController;

  late String _selectedCountryCode;
  late UserGender _selectedGender;
  late String _selectedAvatar;
  bool _isSaving = false;

  bool get _isCounselor => widget.profile.isCounselor;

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

    final detail = widget.profile.counselorDetail;
    _professionController = TextEditingController(
      text: _clampInitial(detail?.professionTitle ?? '', _maxProfessionLength),
    );
    _specialtyController = TextEditingController(
      text: _clampInitial(detail?.specialty ?? '', _maxSpecialtyLength),
    );
    _feeController = TextEditingController(
      text: detail != null ? detail.feePerSession.toString() : '',
    );
    _bioController = TextEditingController(
      text: _clampInitial(detail?.bio ?? '', _maxBioLength),
    );

    _selectedGender = widget.profile.gender;
    _selectedAvatar = widget.profile.avatarAsset;

    _fullNameController.addListener(_onFormFieldChanged);
    _phoneController.addListener(_onFormFieldChanged);
    _professionController.addListener(_onFormFieldChanged);
    _specialtyController.addListener(_onFormFieldChanged);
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
    _fullNameController.removeListener(_onFormFieldChanged);
    _phoneController.removeListener(_onFormFieldChanged);
    _professionController.removeListener(_onFormFieldChanged);
    _specialtyController.removeListener(_onFormFieldChanged);
    _bioController.removeListener(_onFormFieldChanged);
    _fullNameController.dispose();
    _phoneController.dispose();
    _professionController.dispose();
    _specialtyController.dispose();
    _feeController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onGenderChanged(UserGender newGender) {
    setState(() {
      _selectedGender = newGender;
      if (!_isCounselor) {
        if (newGender == UserGender.male &&
            !AvatarPresetSelector.malePresets.contains(_selectedAvatar)) {
          _selectedAvatar = AvatarPresetSelector.malePresets.first;
        } else if (newGender == UserGender.female &&
            !AvatarPresetSelector.femalePresets.contains(_selectedAvatar)) {
          _selectedAvatar = AvatarPresetSelector.femalePresets.first;
        }
      }
    });
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    CounselorDetail? updatedDetail = widget.profile.counselorDetail;
    if (_isCounselor) {
      final parsedFee =
          int.tryParse(_feeController.text.trim()) ??
          updatedDetail?.feePerSession ??
          150000;
      updatedDetail =
          (updatedDetail ??
                  CounselorDetail(
                    userId: widget.profile.id,
                    professionTitle: 'Konselor',
                    specialty: '',
                    bio: '',
                    feePerSession: parsedFee,
                  ))
              .copyWith(
                professionTitle: _clampTrimmed(
                  _professionController.text,
                  _maxProfessionLength,
                ),
                specialty: _clampTrimmed(
                  _specialtyController.text,
                  _maxSpecialtyLength,
                ),
                feePerSession: parsedFee,
                bio: _clampTrimmed(_bioController.text, _maxBioLength),
              );
    }

    final updated = await widget.profileService.updateProfile(
      widget.profile.copyWith(
        fullName: _clampTrimmed(_fullNameController.text, _maxFullNameLength),
        phoneNumber: TeduhPhoneField.formatPhoneNumber(
          _selectedCountryCode,
          _clampTrimmed(_phoneController.text, _maxPhoneDigits),
        ),
        gender: _selectedGender,
        avatarAsset: _selectedAvatar,
        counselorDetail: updatedDetail,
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
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                          headerSpacing: 14,
                          showBottomDivider: _isCounselor,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabelWithCounter(
                                textTheme: textTheme,
                                label: _isCounselor
                                    ? 'Nama Lengkap & Gelar'
                                    : 'Nama Lengkap',
                                currentLength: _fullNameController.text.length,
                                maxLength: _maxFullNameLength,
                              ),
                              TeduhTextField(
                                controller: _fullNameController,
                                hintText: _isCounselor
                                    ? 'Contoh: Clara Elson, Psikolog'
                                    : 'Masukkan nama lengkap',
                                maxLength: _maxFullNameLength,
                                textCapitalization: TextCapitalization.words,
                                validator: (val) => _isCounselor
                                    ? ((val == null || val.trim().length < 2)
                                          ? 'Minimal 2 karakter.'
                                          : null)
                                    : FormValidator.validateName(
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

                        // Section Tambahan Khusus Konselor
                        if (_isCounselor)
                          DefaultSection(
                            title: 'Informasi Praktik',
                            titleStyle: textTheme.titleLarge,
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                            headerSpacing: 14,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabelWithCounter(
                                  textTheme: textTheme,
                                  label: 'Profesi / Peran',
                                  currentLength:
                                      _professionController.text.length,
                                  maxLength: _maxProfessionLength,
                                ),
                                TeduhTextField(
                                  controller: _professionController,
                                  hintText:
                                      'Contoh: Psikolog, Counselor, Therapist',
                                  maxLength: _maxProfessionLength,
                                  textCapitalization: TextCapitalization.words,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? 'Wajib diisi.'
                                      : null,
                                ),
                                const SizedBox(height: 14),

                                _buildLabelWithCounter(
                                  textTheme: textTheme,
                                  label: 'Spesialisasi',
                                  currentLength:
                                      _specialtyController.text.length,
                                  maxLength: _maxSpecialtyLength,
                                ),
                                TeduhTextField(
                                  controller: _specialtyController,
                                  hintText: 'Contoh: Mindfulness Specialist',
                                  maxLength: _maxSpecialtyLength,
                                  textCapitalization: TextCapitalization.words,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? 'Wajib diisi.'
                                      : null,
                                ),
                                const SizedBox(height: 14),

                                _buildLabel(
                                  textTheme,
                                  'Tarif Default per Sesi (Rp)',
                                ),
                                TeduhTextField(
                                  controller: _feeController,
                                  hintText: 'Contoh: 250000',
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  validator: (v) {
                                    final n = int.tryParse((v ?? '').trim());
                                    if (n == null || n <= 0) {
                                      return 'Masukkan nominal yang valid.';
                                    }
                                    return null;
                                  },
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
                                  hintText: 'Ceritakan pendekatan konseling dan pengalamanmu...',
                                  maxLength: _maxBioLength,
                                  maxLines: 4,
                                  minLines: 3,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? 'Bio singkat wajib diisi.'
                                      : null,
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
