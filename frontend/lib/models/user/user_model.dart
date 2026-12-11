import '../counseling/counselor_detail.dart';
import 'role_model.dart';
import 'user_gender.dart';
import 'user_profile.dart';

class UserModel {
  final String id;
  final String userCode;
  final String username;
  final String email;
  final String fullName;
  final String phoneNumber;
  final UserGender gender;
  final String? profilePicture;
  final String? bio;
  final RoleModel role;
  final CounselorDetail? counselorDetail;
  final bool? acceptsPromoEmails;
  final DateTime? createdAt;

  // Hanya dipakai sementara saat payload register
  final String? password;

  const UserModel({
    this.id = '',
    this.userCode = '',
    required this.username,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    this.gender = UserGender.preferNotToSay,
    this.profilePicture,
    this.bio,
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
      userCode: userCode,
      username: username,
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      gender: gender,
      avatarAsset: resolvedProfilePicture,
      bio: bio,
      role: role,
      counselorDetail: counselorDetail,
    );
  }

  UserModel copyWith({
    String? id,
    String? userCode,
    String? username,
    String? email,
    String? fullName,
    String? phoneNumber,
    UserGender? gender,
    String? profilePicture,
    String? bio,
    RoleModel? role,
    CounselorDetail? counselorDetail,
    bool? acceptsPromoEmails,
    DateTime? createdAt,
    String? password,
  }) {
    return UserModel(
      id: id ?? this.id,
      userCode: userCode ?? this.userCode,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      gender: gender ?? this.gender,
      profilePicture: profilePicture ?? this.profilePicture,
      bio: bio ?? this.bio,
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

    final RoleModel parsedRole;
    if (json['user_roles'] is Map<String, dynamic>) {
      parsedRole = RoleModel.fromJson(
        json['user_roles'] as Map<String, dynamic>,
      );
    } else if (json['role'] is Map<String, dynamic>) {
      parsedRole = RoleModel.fromJson(json['role'] as Map<String, dynamic>);
    } else if (json['user_role_id'] != null || json['role_id'] != null) {
      parsedRole = RoleModel.fromId(
        (json['user_role_id'] ?? json['role_id']).toString(),
      );
    } else {
      parsedRole = RoleModel.fromName(json['role']?.toString());
    }

    CounselorDetail? parsedDetail;
    final rawDetail = json['counselor_details'] ?? json['counselor_detail'];
    if (rawDetail is Map<String, dynamic>) {
      parsedDetail = CounselorDetail.fromJson(rawDetail);
    } else if (rawDetail is List && rawDetail.isNotEmpty) {
      parsedDetail = CounselorDetail.fromJson(
        rawDetail.first as Map<String, dynamic>,
      );
    }

    final parsedFullName = (json['full_name'] ?? '').toString().trim();
    final fallbackName =
        '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}'.trim();

    return UserModel(
      id: json['id']?.toString() ?? '',
      userCode: json['user_code']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      fullName: parsedFullName.isNotEmpty ? parsedFullName : fallbackName,
      phoneNumber: (json['phone'] ?? json['phone_number'] ?? '').toString(),
      gender: parsedGender,
      profilePicture: (json['avatar_asset'] ?? json['profile_picture'])
          ?.toString(),
      bio: json['bio']?.toString(),
      role: parsedRole,
      counselorDetail: parsedDetail,
      acceptsPromoEmails: json['accepts_promo_emails'] as bool?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  /// Metadata yang dikirim ke `supabase.auth.signUp(data: ...)`
  /// dan otomatis dibaca oleh trigger `handle_new_auth_user()`.
  Map<String, dynamic> toSupabaseMetadata() {
    return {
      'user_role_id': role.id,
      'username': username,
      'full_name': fullName,
      'gender': gender.name,
      'avatar_asset': resolvedProfilePicture,
      'phone': phoneNumber,
      if (bio != null && bio!.trim().isNotEmpty) 'bio': bio!.trim(),
    };
  }
}
