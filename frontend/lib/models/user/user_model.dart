import '../counseling/counselor_detail.dart';
import 'role_model.dart';
import 'user_gender.dart';
import 'user_profile.dart';

class UserModel {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String phoneNumber;
  final UserGender gender;
  final String? profilePicture;
  final RoleModel role;
  final CounselorDetail? counselorDetail;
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
    this.profilePicture,
    this.role = RoleModel.client,
    this.counselorDetail,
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

  UserProfile toUserProfile() {
    return UserProfile(
      id: id,
      username: username,
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      gender: gender,
      avatarAsset: resolvedProfilePicture,
      role: role,
      counselorDetail: counselorDetail,
    );
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? fullName,
    String? phoneNumber,
    UserGender? gender,
    String? profilePicture,
    RoleModel? role,
    CounselorDetail? counselorDetail,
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
      profilePicture: profilePicture ?? this.profilePicture,
      role: role ?? this.role,
      counselorDetail: counselorDetail ?? this.counselorDetail,
      acceptsPromoEmails: acceptsPromoEmails ?? this.acceptsPromoEmails,
      createdAt: createdAt ?? this.createdAt,
      password: password ?? this.password,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawGender = json['gender']?.toString();
    final parsedGender = UserGender.values.firstWhere(
      (g) => g.name == rawGender,
      orElse: () => UserGender.preferNotToSay,
    );

    final parsedRole = json['role'] is Map<String, dynamic>
        ? RoleModel.fromJson(json['role'] as Map<String, dynamic>)
        : RoleModel.fromName(json['role']?.toString());

    final parsedDetail = json['counselor_detail'] is Map<String, dynamic>
        ? CounselorDetail.fromJson(
            json['counselor_detail'] as Map<String, dynamic>,
          )
        : null;

    final parsedFullName = (json['full_name'] ?? '').toString().trim();
    final fallbackName =
        '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}'.trim();

    return UserModel(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      fullName: parsedFullName.isNotEmpty ? parsedFullName : fallbackName,
      phoneNumber: json['phone_number'] ?? '',
      gender: parsedGender,
      profilePicture: json['profile_picture'],
      role: parsedRole,
      counselorDetail: parsedDetail,
      acceptsPromoEmails: json['accepts_promo_emails'] as bool?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toRegisterJson() {
    return {
      'username': username,
      'email': email,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'gender': gender.name,
      'role_id': role.id,
      'profile_picture': resolvedProfilePicture,
      if (acceptsPromoEmails != null)
        'accepts_promo_emails': acceptsPromoEmails,
      if (password != null) 'password': password,
    };
  }
}
