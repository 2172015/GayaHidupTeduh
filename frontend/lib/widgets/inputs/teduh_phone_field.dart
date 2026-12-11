import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_i18n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validator.dart';
import 'teduh_text_field.dart';

class TeduhPhoneField extends StatelessWidget {
  static const int defaultMaxDigits = 13;

  static const List<String> _knownDialCodes = [
    '+62',
    '+60',
    '+65',
    '+66',
    '+63',
    '+84',
    '+61',
    '+81',
    '+82',
    '+86',
    '+91',
    '+44',
    '+1',
  ];

  final TextEditingController controller;
  final ValueChanged<String> onCountryCodeChanged;
  final String initialCountryCode;
  final int maxLength;
  final Color? fillColor;
  final double? borderRadius;

  const TeduhPhoneField({
    super.key,
    required this.controller,
    required this.onCountryCodeChanged,
    this.initialCountryCode = 'ID',
    this.maxLength = defaultMaxDigits,
    this.fillColor,
    this.borderRadius,
  });

  /// Menggabungkan dial code + nomor HP tanpa angka '0' berlebih di depan.
  static String formatPhoneNumber(String dialCode, String rawPhone) {
    var cleaned = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.startsWith('0')) {
      cleaned = cleaned.substring(1);
    }
    return '$dialCode$cleaned';
  }

  /// Memisahkan nomor telepon lengkap (misal `'+62 812-3456-7890'`) menjadi
  /// pasangan kode negara (`'+62'`) dan digit lokal (`'81234567890'`).
  static ({String dialCode, String localNumber}) splitPhoneNumber(
    String fullPhone, {
    String fallbackDialCode = '+62',
  }) {
    final compact = fullPhone.replaceAll(RegExp(r'[\s\-()]'), '');
    if (compact.isEmpty) {
      return (dialCode: fallbackDialCode, localNumber: '');
    }

    if (compact.startsWith('+')) {
      for (final code in _knownDialCodes) {
        if (compact.startsWith(code)) {
          return (dialCode: code, localNumber: compact.substring(code.length));
        }
      }
      final match = RegExp(r'^(\+\d{1,3})(\d+)$').firstMatch(compact);
      if (match != null) {
        return (dialCode: match.group(1)!, localNumber: match.group(2)!);
      }
    }

    final digits = compact.replaceAll(RegExp(r'[^0-9]'), '');
    final local = digits.startsWith('0') ? digits.substring(1) : digits;
    return (dialCode: fallbackDialCode, localNumber: local);
  }

  @override
  Widget build(BuildContext context) {
    return TeduhTextField(
      controller: controller,
      hintText: '81234567890',
      keyboardType: TextInputType.phone,
      maxLength: maxLength,
      fillColor: fillColor,
      borderRadius: borderRadius,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (v) => FormValidator.validatePhone(v, maxLength: maxLength),
      prefixIcon: CountryCodePicker(
        onChanged: (country) {
          onCountryCodeChanged(country.dialCode ?? '+62');
        },
        initialSelection: initialCountryCode,
        favorite: const ['+62', 'ID'],
        showCountryOnly: false,
        showOnlyCountryWhenClosed: false,
        alignLeft: false,
        padding: const EdgeInsets.only(left: 6),
        flagWidth: 22,
        textStyle: const TextStyle(
          color: AppColors.forestGreen,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        dialogTextStyle: const TextStyle(color: Color(0xFF383329)),
        searchDecoration: InputDecoration(
          hintText: context.tr('telepon_cari_negara'),
          prefixIcon: const Icon(Icons.search),
        ),
      ),
    );
  }
}
