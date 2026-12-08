/// Model peran pengguna (`user_roles`) yang berelasi 1-to-N ke tabel `profiles`.
library;

class RoleModel {
  static const RoleModel client = RoleModel(
    id: 'ROL001',
    name: 'client',
    displayName: 'Klien',
  );

  static const RoleModel counselor = RoleModel(
    id: 'ROL002',
    name: 'counselor',
    displayName: 'Konselor',
  );

  static const RoleModel admin = RoleModel(
    id: 'ROL003',
    name: 'admin',
    displayName: 'Admin',
  );

  static const List<RoleModel> all = [client, counselor, admin];

  final String id;
  final String name;
  final String displayName;

  const RoleModel({
    required this.id,
    required this.name,
    required this.displayName,
  });

  bool get isClient => name == 'client' || id == 'ROL001';
  bool get isCounselor => name == 'counselor' || id == 'ROL002';
  bool get isAdmin => name == 'admin' || id == 'ROL003';

  factory RoleModel.fromId(String? rawId) {
    final normalized = (rawId ?? '').trim().toUpperCase();
    return all.firstWhere(
      (r) => r.id == normalized,
      orElse: () => RoleModel.client,
    );
  }

  factory RoleModel.fromName(String? rawName) {
    final normalized = (rawName ?? '').trim().toLowerCase();
    return all.firstWhere(
      (r) => r.name == normalized,
      orElse: () => RoleModel.client,
    );
  }

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString();
    final rawName = (json['role_name'] ?? json['name'])?.toString();

    if (rawId != null && rawId.toUpperCase().startsWith('ROL')) {
      final matched = RoleModel.fromId(rawId);
      return RoleModel(
        id: matched.id,
        name: (rawName ?? matched.name).toLowerCase(),
        displayName: json['display_name']?.toString() ?? matched.displayName,
      );
    }

    return RoleModel.fromName(rawName);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'role_name': name,
    'display_name': displayName,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoleModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
