/// Model peran pengguna (`roles`) yang berelasi 1-to-N ke tabel `users`.
library;

class RoleModel {
  static const RoleModel client = RoleModel(
    id: 1,
    name: 'client',
    displayName: 'Klien',
  );

  static const RoleModel counselor = RoleModel(
    id: 2,
    name: 'counselor',
    displayName: 'Konselor',
  );

  static const RoleModel admin = RoleModel(
    id: 3,
    name: 'admin',
    displayName: 'Admin',
  );

  static const List<RoleModel> all = [client, counselor, admin];

  final int id;
  final String name;
  final String displayName;

  const RoleModel({
    required this.id,
    required this.name,
    required this.displayName,
  });

  bool get isClient => name == 'client';
  bool get isCounselor => name == 'counselor';
  bool get isAdmin => name == 'admin';

  factory RoleModel.fromName(String? rawName) {
    final normalized = (rawName ?? '').trim().toLowerCase();
    return all.firstWhere(
      (r) => r.name == normalized,
      orElse: () => RoleModel.client,
    );
  }

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      id: (json['id'] as num?)?.toInt() ?? 1,
      name: (json['name'] ?? 'client').toString().toLowerCase(),
      displayName: (json['display_name'] ?? 'Klien').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'display_name': displayName,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoleModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
