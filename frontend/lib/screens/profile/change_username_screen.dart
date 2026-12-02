/// Halaman pembaruan username pengguna.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/user_profile.dart';
import '../../services/profile_service.dart';
import '../../widgets/common/teduh_bottom_action_bar.dart';
import '../../widgets/common/teduh_loading_overlay.dart';
import '../../widgets/common/teduh_scaffold.dart';
import '../../widgets/common/teduh_scroll_header.dart';
import '../../widgets/inputs/teduh_text_field.dart';
import '../../widgets/sections/default_hero_section.dart';
import '../../widgets/sections/default_section.dart';

class ChangeUsernameScreen extends StatefulWidget {
  final UserProfile profile;
  final ProfileService profileService;

  const ChangeUsernameScreen({
    super.key,
    required this.profile,
    required this.profileService,
  });

  @override
  State<ChangeUsernameScreen> createState() => _ChangeUsernameScreenState();
}

class _ChangeUsernameScreenState extends State<ChangeUsernameScreen> {
  static const int _maxUsernameLength = 24;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.profile.username);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Username tidak boleh kosong.';
    }
    if (trimmed.length < 4) {
      return 'Username minimal 4 karakter.';
    }
    if (trimmed.contains(' ')) {
      return 'Username tidak boleh mengandung spasi.';
    }
    final validPattern = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!validPattern.hasMatch(trimmed)) {
      return 'Username hanya boleh berisi huruf, angka, dan underscore (_).';
    }
    if (trimmed == widget.profile.username) {
      return 'Masukkan username baru yang berbeda dari sebelumnya.';
    }
    return null;
  }

  Future<void> _saveUsername() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final updated = await widget.profileService.updateUsername(
        userId: widget.profile.id,
        newUsername: _usernameController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username berhasil diperbarui.'),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      Navigator.pop(context, updated);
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
      message: 'Memperbarui username...',
      child: TeduhScaffold(
        backgroundColor: AppColors.forestGreen,
        useGradient: false,
        safeAreaTop: false,
        bottomActionBar: TeduhBottomActionBar.primary(
          label: 'Simpan Username',
          isDisabled: _isSaving,
          onPressed: _saveUsername,
        ),
        body: Column(
          children: [
            const TeduhScrollHeader(
              title: 'Ubah Username',
              scrollProgress: 1.0,
              showBackButton: true,
              initialBackgroundColor: AppColors.forestGreen,
              scrolledBackgroundColor: AppColors.forestGreen,
            ),
            DefaultHeroSection(
              backgroundColor: AppColors.forestGreen,
              title: 'Ubah Username',
              titleStyle: textTheme.displaySmall,
              subtitle: 'Gunakan minimal 4 karakter tanpa spasi sebagai identitas unikmu di Gaya Hidup Teduh.',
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
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 8),
                            child: Text(
                              'Username Baru',
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.forestGreen,
                              ),
                            ),
                          ),
                          TeduhTextField(
                            controller: _usernameController,
                            hintText: 'username_baru',
                            maxLength: _maxUsernameLength,
                            prefixText: '@ ',
                            prefixStyle: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.forestGreen,
                            ),
                            validator: _validateUsername,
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
}
