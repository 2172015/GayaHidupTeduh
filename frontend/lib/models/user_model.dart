import 'user_gender.dart';
import 'user_profile.dart';

class UserModel {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String phoneNumber;
  final UserGender gender;
  final String? description;
  final String? profilePicture;
  final String role;
  final bool? acceptsPromoEmails;
  final DateTime? createdAt;

  // Hanya dipakai sementara saat payload register / dummy lokal
  final String? password;

  const UserModel({
    this.id = '',
    required this.username,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    this.gender = UserGender.preferNotToSay,
    this.description,
    this.profilePicture,
    this.role = 'user',
    this.acceptsPromoEmails,
    this.createdAt,
    this.password,
  });

  /// Path foto profil aktif (otomatis fallback ke default sesuai [gender]).
  String get resolvedProfilePicture {
    final pic = profilePicture?.trim() ?? '';
    if (pic.isNotEmpty) return pic;
    return UserProfile.defaultAvatarForGender(gender);
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? fullName,
    String? phoneNumber,
    UserGender? gender,
    String? description,
    String? profilePicture,
    String? role,
    bool? acceptsPromoEmails,
    DateTime? createdAt,
    String? password,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      gender: gender ?? this.gender,
      description: description ?? this.description,
      profilePicture: profilePicture ?? this.profilePicture,
      role: role ?? this.role,
      acceptsPromoEmails: acceptsPromoEmails ?? this.acceptsPromoEmails,
      createdAt: createdAt ?? this.createdAt,
      password: password ?? this.password,
    );
  }

  /// Untuk parsing response JSON dari Laravel nanti
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawGender = json['gender']?.toString();
    final parsedGender = UserGender.values.firstWhere(
      (g) => g.name == rawGender,
      orElse: () => UserGender.preferNotToSay,
    );

    final parsedFullName = (json['full_name'] ?? '').toString().trim();
    final fallbackName = '${json['first_name'] ?? ''}${json['last_name'] ?? ''}'
        .trim();

    return UserModel(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      fullName: parsedFullName.isNotEmpty ? parsedFullName : fallbackName,
      phoneNumber: json['phone_number'] ?? '',
      gender: parsedGender,
      description: json['description'],
      profilePicture: json['profile_picture'],
      role: json['role'] ?? 'user',
      acceptsPromoEmails: json['accepts_promo_emails'] as bool?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  /// Untuk mengirim data ke endpoint register Laravel nanti
  Map<String, dynamic> toRegisterJson() {
    return {
      'username': username,
      'email': email,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'gender': gender.name,
      'profile_picture': resolvedProfilePicture,
      if (acceptsPromoEmails != null)
        'accepts_promo_emails': acceptsPromoEmails,
      if (password != null) 'password': password,
      if (description != null) 'description': description,
    };
  }
}
