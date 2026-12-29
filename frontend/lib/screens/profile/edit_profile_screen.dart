/// Halaman penyuntingan profil bersama untuk Klien dan Konselor.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import '../../models/counseling/counselor_detail.dart';
import '../../models/counseling/verification_doc.dart';
import '../../models/user/user_gender.dart';
import '../../models/user/user_profile.dart';
import '../../services/profile_service.dart';
import '../../widgets/dialogs/teduh_confirm_dialog.dart';
import '../../widgets/dialogs/teduh_loading_overlay.dart';
import '../../widgets/inputs/gender_radio_group.dart';
import '../../widgets/inputs/teduh_phone_field.dart';
import '../../widgets/inputs/teduh_text_field.dart';
import '../../widgets/layout/teduh_bottom_action_bar.dart';
import '../../widgets/layout/teduh_scaffold.dart';
import '../../widgets/layout/teduh_scroll_header.dart';
import '../../widgets/sections/default_section.dart';
import 'widgets/avatar_preset_selector.dart';
import 'widgets/verification_docs_picker_section.dart';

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

  late final String _initialProfession;
  late final String _initialSpecialty;

  late String _selectedCountryCode;
  late UserGender _selectedGender;
  late String _selectedAvatar;
  PickedAvatarPhoto? _pendingPickedPhoto;
  List<VerificationDoc> _existingDocs = [];
  final List<PendingVerificationDoc> _pendingDocs = [];
  bool _isSaving = false;

  bool get _isCounselor => widget.profile.isCounselor;

  bool get _hasCredentialChanged =>
      _isCounselor &&
      (_professionController.text.trim() != _initialProfession ||
          _specialtyController.text.trim() != _initialSpecialty);

  bool get _shouldShowVerificationDocs {
    if (!_isCounselor) return false;
    if (_hasCredentialChanged) return true;
    final status =
        widget.profile.counselorDetail?.verificationStatus ??
        CounselorVerificationStatus.unverified;
    return status != CounselorVerificationStatus.verified;
  }

  DateTime get _gracePreviewDate {
    final existingGrace = widget.profile.counselorDetail?.verifiedGraceUntil;
    if (existingGrace != null && DateTime.now().isBefore(existingGrace)) {
      return existingGrace.toLocal();
    }
    return SupabaseProfileService.endOfCurrentMonthWibUtc().toLocal();
  }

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
    _initialProfession = _professionController.text.trim();
    _initialSpecialty = _specialtyController.text.trim();

    _feeController = TextEditingController(
      text: detail != null ? detail.feePerSession.toString() : '',
    );
    _bioController = TextEditingController(
      text: _clampInitial(
        detail?.bio ?? widget.profile.bio ?? '',
        _maxBioLength,
      ),
    );

    _selectedGender = widget.profile.gender;
    _selectedAvatar = widget.profile.avatarAsset;

    _fullNameController.addListener(_onFormFieldChanged);
    _phoneController.addListener(_onFormFieldChanged);
    _professionController.addListener(_onFormFieldChanged);
    _specialtyController.addListener(_onFormFieldChanged);
    _bioController.addListener(_onFormFieldChanged);

    if (_isCounselor) {
      _loadExistingVerificationDocs();
    }
  }

  Future<void> _loadExistingVerificationDocs() async {
    try {
      final docs = await widget.profileService.getVerificationDocs(
        widget.profile.id,
      );
      if (!mounted) return;
      setState(() => _existingDocs = docs);
    } catch (e) {
      debugPrint('EditProfileScreen loadVerificationDocs error: $e');
    }
  }

  Future<void> _deleteExistingDoc(VerificationDoc doc) async {
    final confirmed = await TeduhConfirmDialog.show(
      context,
      title: context.tr('verif_dokumen_hapus_judul'),
      message: context.tr(
        'verif_dokumen_hapus_pesan',
        params: {'name': doc.fileName},
      ),
      confirmLabel: context.tr('verif_dokumen_hapus_tombol'),
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await widget.profileService.deleteVerificationDoc(doc);
      if (!mounted) return;
      setState(() {
        _existingDocs.removeWhere((d) => d.id == doc.id);
        _isSaving = false;
      });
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
      final isUsingCustomPhoto =
          _pendingPickedPhoto != null ||
          _selectedAvatar.startsWith('http://') ||
          _selectedAvatar.startsWith('https://');

      if (!_isCounselor && !isUsingCustomPhoto) {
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

    final credentialChanged = _hasCredentialChanged;
    setState(() => _isSaving = true);

    try {
      String resolvedAvatar = _selectedAvatar;
      if (_pendingPickedPhoto != null) {
        resolvedAvatar = await widget.profileService.uploadAvatar(
          userId: widget.profile.id,
          bytes: _pendingPickedPhoto!.bytes,
          fileExt: _pendingPickedPhoto!.fileExt,
        );
      }

      CounselorDetail? updatedDetail = widget.profile.counselorDetail;
      final trimmedBio = _clampTrimmed(_bioController.text, _maxBioLength);

      if (_isCounselor) {
        final parsedFee =
            int.tryParse(_feeController.text.trim()) ??
            updatedDetail?.feePerSession ??
            150000;
        updatedDetail =
            (updatedDetail ??
                    CounselorDetail(
                      userId: widget.profile.id,
                      professionTitle: 'Counselor',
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
                  bio: trimmedBio,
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
          avatarAsset: resolvedAvatar,
          bio: _isCounselor ? trimmedBio : widget.profile.bio,
          counselorDetail: updatedDetail,
        ),
      );

      final bool triggeredVerification =
          _isCounselor && (credentialChanged || _pendingDocs.isNotEmpty);

      UserProfile resultProfile = updated;
      if (_isCounselor && _pendingDocs.isNotEmpty) {
        await widget.profileService.uploadVerificationDocs(
          counselorId: widget.profile.id,
          docs: List<PendingVerificationDoc>.from(_pendingDocs),
        );
        resultProfile = await widget.profileService.getProfile(
          widget.profile.id,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              triggeredVerification
                  ? 'profil_edit_sukses_verif'
                  : 'profil_edit_sukses',
            ),
          ),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context, resultProfile);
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
      message: context.tr('profil_edit_menyimpan'),
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: context.tr('profil_edit_simpan'),
          isDisabled: _isSaving,
          onPressed: _saveChanges,
        ),
        body: Column(
          children: [
            TeduhScrollHeader(
              title: context.tr('profil_edit_judul'),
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
                              previewImageBytes: _pendingPickedPhoto?.bytes,
                              onAvatarSelected: (asset) => setState(() {
                                _selectedAvatar = asset;
                                _pendingPickedPhoto = null;
                              }),
                              onPhotoPicked: (picked) => setState(() {
                                _pendingPickedPhoto = picked;
                              }),
                            ),
                          ),
                        ),
                        DefaultSection(
                          title: context.tr('profil_edit_info_pribadi'),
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
                                    ? context.tr('profil_edit_nama_gelar')
                                    : context.tr('auth_label_nama_lengkap'),
                                currentLength: _fullNameController.text.length,
                                maxLength: _maxFullNameLength,
                              ),
                              TeduhTextField(
                                controller: _fullNameController,
                                hintText: _isCounselor
                                    ? context.tr('profil_edit_hint_nama_gelar')
                                    : context.tr('auth_hint_nama_lengkap'),
                                maxLength: _maxFullNameLength,
                                textCapitalization: TextCapitalization.words,
                                validator: (val) => _isCounselor
                                    ? ((val == null || val.trim().length < 2)
                                          ? context.tr(
                                              'val_min_karakter',
                                              params: {'min': 2},
                                            )
                                          : null)
                                    : FormValidator.validateName(
                                        val,
                                        maxLength: _maxFullNameLength,
                                      ),
                              ),
                              const SizedBox(height: 14),

                              _buildLabelWithCounter(
                                textTheme: textTheme,
                                label: context.tr('auth_label_telepon'),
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

                              _buildLabel(
                                textTheme,
                                context.tr('auth_label_gender'),
                              ),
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
                            title: context.tr('profil_edit_info_praktik'),
                            titleStyle: textTheme.titleLarge,
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                            headerSpacing: 14,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabelWithCounter(
                                  textTheme: textTheme,
                                  label: context.tr('profil_edit_profesi'),
                                  currentLength:
                                      _professionController.text.length,
                                  maxLength: _maxProfessionLength,
                                ),
                                TeduhTextField(
                                  controller: _professionController,
                                  hintText: context.tr(
                                    'profil_edit_hint_profesi',
                                  ),
                                  maxLength: _maxProfessionLength,
                                  textCapitalization: TextCapitalization.words,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? context.tr('val_wajib_diisi')
                                      : null,
                                ),
                                const SizedBox(height: 14),

                                _buildLabelWithCounter(
                                  textTheme: textTheme,
                                  label: context.tr('profil_edit_spesialisasi'),
                                  currentLength:
                                      _specialtyController.text.length,
                                  maxLength: _maxSpecialtyLength,
                                ),
                                TeduhTextField(
                                  controller: _specialtyController,
                                  hintText: context.tr(
                                    'profil_edit_hint_spesialisasi',
                                  ),
                                  maxLength: _maxSpecialtyLength,
                                  textCapitalization: TextCapitalization.words,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? context.tr('val_wajib_diisi')
                                      : null,
                                ),

                                // Tampil saat profesi/spesialisasi diubah, atau selama status konselor belum verified
                                if (_shouldShowVerificationDocs) ...[
                                  const SizedBox(height: 14),
                                  VerificationDocsPickerSection(
                                    isCurrentlyVerified:
                                        widget.profile.isVerifiedCounselor,
                                    graceEndDate: _gracePreviewDate,
                                    existingDocs: _existingDocs,
                                    pendingDocs: _pendingDocs,
                                    isBusy: _isSaving,
                                    onAddPendingDocs: (docs) => setState(
                                      () => _pendingDocs.addAll(docs),
                                    ),
                                    onRemovePendingDoc: (index) => setState(
                                      () => _pendingDocs.removeAt(index),
                                    ),
                                    onDeleteExistingDoc: _deleteExistingDoc,
                                  ),
                                ],

                                const SizedBox(height: 14),

                                _buildLabel(
                                  textTheme,
                                  context.tr('profil_edit_tarif'),
                                ),
                                TeduhTextField(
                                  controller: _feeController,
                                  hintText: context.tr(
                                    'profil_edit_hint_tarif',
                                  ),
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  validator: (v) {
                                    final n = int.tryParse((v ?? '').trim());
                                    if (n == null || n <= 0) {
                                      return context.tr(
                                        'profil_edit_galat_tarif',
                                      );
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),

                                _buildLabelWithCounter(
                                  textTheme: textTheme,
                                  label: context.tr('profil_edit_bio'),
                                  currentLength: _bioController.text.length,
                                  maxLength: _maxBioLength,
                                ),
                                TeduhTextField(
                                  controller: _bioController,
                                  hintText: context.tr('profil_edit_hint_bio'),
                                  maxLength: _maxBioLength,
                                  maxLines: 4,
                                  minLines: 3,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? context.tr('profil_edit_galat_bio')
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
