class FormValidator {
  static const int maxNameLength = 60;
  static const int maxUsernameLength = 24;
  static const int maxEmailLength = 100;
  static const int maxPhoneLength = 13;
  static const int maxPasswordLength = 64;

  static final RegExp _nameRegex = RegExp(r"^[a-zA-ZÀ-ÿ\s'.-]+$");

  static String? validateName(String? value, {int maxLength = maxNameLength}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Wajib diisi.';
    if (text.length < 2) return 'Minimal 2 karakter.';
    if (text.length > maxLength) return 'Maksimal $maxLength karakter.';
    if (!_nameRegex.hasMatch(text)) {
      return 'Hanya boleh berisi huruf.';
    }
    return null;
  }

  static String? validateUsername(
    String? value, {
    int maxLength = maxUsernameLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Wajib diisi.';
    if (text.length < 4) return 'Minimal 4 karakter.';
    if (text.length > maxLength) return 'Maksimal $maxLength karakter.';
    if (!RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(text)) {
      return 'Hanya huruf, angka, titik (.), dan garis bawah (_).';
    }
    return null;
  }

  static String? validateEmail(
    String? value, {
    int maxLength = maxEmailLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Wajib diisi.';
    if (text.length > maxLength) return 'Maksimal $maxLength karakter.';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(text)) return 'Format email tidak valid.';
    return null;
  }

  static String? validatePhone(
    String? value, {
    int maxLength = maxPhoneLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Wajib diisi.';
    if (text.length < 9 || text.length > maxLength) {
      return 'Nomor telepon harus 9–$maxLength digit.';
    }
    return null;
  }

  static String? validatePassword(
    String? value, {
    int maxLength = maxPasswordLength,
  }) {
    final text = value ?? '';
    if (text.isEmpty) return 'Wajib diisi.';
    if (text.length < 8) return 'Minimal 8 karakter.';
    if (text.length > maxLength) return 'Maksimal $maxLength karakter.';
    if (!RegExp(r'[A-Z]').hasMatch(text)) {
      return 'Harus mengandung minimal 1 huruf kapital.';
    }
    if (!RegExp(r'[0-9]').hasMatch(text)) {
      return 'Harus mengandung minimal 1 angka.';
    }
    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(text)) {
      return 'Harus mengandung minimal 1 simbol (contoh: @, #, !).';
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? value,
    String password, {
    int maxLength = maxPasswordLength,
  }) {
    if (value == null || value.isEmpty) return 'Wajib diisi.';
    if (value.length > maxLength) return 'Maksimal $maxLength karakter.';
    if (value != password) return 'Konfirmasi kata sandi tidak cocok.';
    return null;
  }

  static String? validateLoginIdentifier(
    String? value, {
    int maxLength = maxEmailLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Wajib diisi.';
    if (text.length > maxLength) return 'Maksimal $maxLength karakter.';
    if (text.contains(' ')) return 'Tidak boleh mengandung spasi.';
    return null;
  }

  static String? validateLoginPassword(
    String? value, {
    int maxLength = maxPasswordLength,
  }) {
    final text = value ?? '';
    if (text.isEmpty) return 'Wajib diisi.';
    if (text.length > maxLength) return 'Maksimal $maxLength karakter.';
    return null;
  }
}
