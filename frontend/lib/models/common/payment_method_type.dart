enum PaymentMethodType {
  qris(
    dbValue: 'qris',
    title: 'QRIS',
    subtitle: 'GoPay, OVO, Dana, Mobile Banking',
    logoAsset: 'assets/images/payment/Logo QRIS.png',
  ),
  bcaVirtualAccount(
    dbValue: 'bca_va',
    title: 'Bank Transfer',
    subtitle: 'Bank BCA',
    logoAsset: 'assets/images/payment/Logo BCA.png',
  );

  final String dbValue;
  final String title;
  final String subtitle;
  final String logoAsset;

  const PaymentMethodType({
    required this.dbValue,
    required this.title,
    required this.subtitle,
    required this.logoAsset,
  });

  String get label => title;

  static PaymentMethodType fromDbValue(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'qris' => PaymentMethodType.qris,
      _ => PaymentMethodType.bcaVirtualAccount,
    };
  }
}
