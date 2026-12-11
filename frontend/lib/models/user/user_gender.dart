import '../../core/l10n/app_i18n.dart';

enum UserGender {
  male(labelKey: 'gender_laki_laki'),
  female(labelKey: 'gender_perempuan'),
  preferNotToSay(labelKey: 'gender_tidak_mencantumkan');

  final String labelKey;

  const UserGender({required this.labelKey});

  String get label => AppI18n.t(labelKey);
}
