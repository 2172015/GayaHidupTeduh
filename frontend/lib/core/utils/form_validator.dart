import '../l10n/app_i18n.dart';

class FormValidator {
  static const int maxNameLength = 60;
  static const int maxUsernameLength = 24;
  static const int maxEmailLength = 100;
  static const int maxPhoneLength = 13;
  static const int maxPasswordLength = 64;

  static final RegExp _nameRegex = RegExp(r"^[a-zA-ZÀ-ÿ\s'.-]+$");

  static String? validateName(String? value, {int maxLength = maxNameLength}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppI18n.t('val_wajib_diisi');
    if (text.length < 2) {
      return AppI18n.t('val_min_karakter', params: {'min': 2});
    }
    if (text.length > maxLength) {
      return AppI18n.t('val_maks_karakter', params: {'max': maxLength});
    }
    if (!_nameRegex.hasMatch(text)) {
      return AppI18n.t('val_nama_huruf');
    }
    return null;
  }

  static String? validateUsername(
    String? value, {
    int maxLength = maxUsernameLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppI18n.t('val_wajib_diisi');
    if (text.length < 4) {
      return AppI18n.t('val_min_karakter', params: {'min': 4});
    }
    if (text.length > maxLength) {
      return AppI18n.t('val_maks_karakter', params: {'max': maxLength});
    }
    if (!RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(text)) {
      return AppI18n.t('val_username_karakter');
    }
    return null;
  }

  static String? validateEmail(
    String? value, {
    int maxLength = maxEmailLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppI18n.t('val_wajib_diisi');
    if (text.length > maxLength) {
      return AppI18n.t('val_maks_karakter', params: {'max': maxLength});
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(text)) return AppI18n.t('val_email_tidak_valid');
    return null;
  }

  static String? validatePhone(
    String? value, {
    int maxLength = maxPhoneLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppI18n.t('val_wajib_diisi');
    if (text.length < 9 || text.length > maxLength) {
      return AppI18n.t('val_telepon_digit', params: {'max': maxLength});
    }
    return null;
  }

  static String? validatePassword(
    String? value, {
    int maxLength = maxPasswordLength,
  }) {
    final text = value ?? '';
    if (text.isEmpty) return AppI18n.t('val_wajib_diisi');
    if (text.length < 8) {
      return AppI18n.t('val_min_karakter', params: {'min': 8});
    }
    if (text.length > maxLength) {
      return AppI18n.t('val_maks_karakter', params: {'max': maxLength});
    }
    if (!RegExp(r'[A-Z]').hasMatch(text)) {
      return AppI18n.t('val_sandi_kapital');
    }
    if (!RegExp(r'[0-9]').hasMatch(text)) {
      return AppI18n.t('val_sandi_angka');
    }
    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(text)) {
      return AppI18n.t('val_sandi_simbol');
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? value,
    String password, {
    int maxLength = maxPasswordLength,
  }) {
    if (value == null || value.isEmpty) return AppI18n.t('val_wajib_diisi');
    if (value.length > maxLength) {
      return AppI18n.t('val_maks_karakter', params: {'max': maxLength});
    }
    if (value != password) return AppI18n.t('val_konfirmasi_sandi_beda');
    return null;
  }

  static String? validateLoginIdentifier(
    String? value, {
    int maxLength = maxEmailLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppI18n.t('val_wajib_diisi');
    if (text.length > maxLength) {
      return AppI18n.t('val_maks_karakter', params: {'max': maxLength});
    }
    if (text.contains(' ')) return AppI18n.t('val_tanpa_spasi');
    return null;
  }

  static String? validateLoginPassword(
    String? value, {
    int maxLength = maxPasswordLength,
  }) {
    final text = value ?? '';
    if (text.isEmpty) return AppI18n.t('val_wajib_diisi');
    if (text.length > maxLength) {
      return AppI18n.t('val_maks_karakter', params: {'max': maxLength});
    }
    return null;
  }
}
