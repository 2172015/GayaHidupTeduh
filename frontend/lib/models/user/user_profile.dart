import '../counseling/counselor_detail.dart';
import '../counseling/verification_doc.dart';
import 'role_model.dart';
import 'user_gender.dart';

class UserProfile {
  final String id;
  final String userCode;
  final String username;
  final String email;
  final String fullName;
  final String phoneNumber;
  final UserGender gender;
  final String avatarAsset;
  final String? bio;
  final RoleModel role;
  final CounselorDetail? counselorDetail;

  const UserProfile({
    required this.id,
    this.userCode = '',
    required this.username,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    this.gender = UserGender.preferNotToSay,
    this.avatarAsset = 'assets/images/profilepicture/male_1.jpg',
    this.bio,
    this.role = RoleModel.client,
    this.counselorDetail,
  });

  bool get isClient => role.isClient;
  bool get isCounselor => role.isCounselor;
  bool get isAdmin => role.isAdmin;
  bool get isVerifiedCounselor =>
      isCounselor && (counselorDetail?.isVerified ?? false);

  /// Mengembalikan aset foto profil default berdasarkan [gender].
  static String defaultAvatarForGender(UserGender gender) {
    return switch (gender) {
      UserGender.female => 'assets/images/profilepicture/female_1.jpg',
      UserGender.male => 'assets/images/profilepicture/male_1.jpg',
      UserGender.preferNotToSay => 'assets/images/profilepicture/male_1.jpg',
    };
  }

  static UserGender parseGender(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'male' || 'laki-laki' => UserGender.male,
      'female' || 'perempuan' => UserGender.female,
      _ => UserGender.preferNotToSay,
    };
  }

  static String genderToDbValue(UserGender gender) {
    return switch (gender) {
      UserGender.male => 'male',
      UserGender.female => 'female',
      UserGender.preferNotToSay => 'prefer_not_to_say',
    };
  }

  static RoleModel _parseRole(Map<String, dynamic> json) {
    final roleMap = json['user_roles'] is Map<String, dynamic>
        ? json['user_roles'] as Map<String, dynamic>
        : null;
    final roleName = roleMap?['role_name']?.toString().toLowerCase() ?? '';
    final roleId = json['user_role_id']?.toString().toUpperCase() ?? '';

    if (roleName == 'counselor' || roleId == 'ROL002') {
      return RoleModel.counselor;
    }
    if (roleName == 'admin' || roleId == 'ROL003') {
      return RoleModel.admin;
    }
    return RoleModel.client;
  }

  factory UserProfile.fromSupabase(
    Map<String, dynamic> json, {
    String email = '',
  }) {
    final id = json['id']?.toString() ?? '';
    final gender = parseGender(json['gender']?.toString());
    final rawAvatar = json['avatar_asset']?.toString().trim() ?? '';
    final role = _parseRole(json);
    final bio = json['bio']?.toString();

    final rawCounselor = json['counselor_details'];
    Map<String, dynamic>? counselorMap;
    if (rawCounselor is Map<String, dynamic>) {
      counselorMap = rawCounselor;
    } else if (rawCounselor is List && rawCounselor.isNotEmpty) {
      final first = rawCounselor.first;
      if (first is Map<String, dynamic>) {
        counselorMap = first;
      }
    }

    final parsedCounselor = counselorMap != null
        ? CounselorDetail(
            userId: id,
            professionTitle:
                counselorMap['profession_title']?.toString().trim() ??
                'Counselor',
            specialty: counselorMap['specialty']?.toString().trim() ?? '',
            bio: bio ?? '',
            feePerSession: (counselorMap['default_fee'] as num?)?.toInt() ?? 0,
            verificationStatus: CounselorVerificationStatus.fromDbValue(
              counselorMap['verification_status']?.toString(),
            ),
            verifiedGraceUntil: DateTime.tryParse(
              counselorMap['verified_grace_until']?.toString() ?? '',
            )?.toLocal(),
            verificationNote: counselorMap['verification_note']?.toString(),
            latestVerificationRequestId: counselorMap['latest_request_id']
                ?.toString(),
            latestReviewedByAdminName: counselorMap['latest_review_admin_name']
                ?.toString(),
            latestReviewedAt: DateTime.tryParse(
              counselorMap['latest_reviewed_at']?.toString() ?? '',
            )?.toLocal(),
            rating: 0.0,
            reviewCount: 0,
            bookedSlots: const [],
            reviews: const [],
          )
        : null;

    return UserProfile(
      id: id,
      userCode: json['user_code']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: email.isNotEmpty ? email : (json['email']?.toString() ?? ''),
      fullName: json['full_name']?.toString() ?? '',
      phoneNumber: json['phone']?.toString() ?? '',
      gender: gender,
      avatarAsset: rawAvatar.isNotEmpty
          ? rawAvatar
          : defaultAvatarForGender(gender),
      bio: bio,
      role: role,
      counselorDetail: parsedCounselor,
    );
  }

  Map<String, dynamic> toProfileUpdateMap() {
    final trimmedBio = bio?.trim();
    return {
      'full_name': fullName.trim(),
      'username': username.trim(),
      'phone': phoneNumber.trim(),
      'gender': genderToDbValue(gender),
      'avatar_asset': avatarAsset.trim(),
      'bio': (trimmedBio == null || trimmedBio.isEmpty) ? null : trimmedBio,
    };
  }

  UserProfile copyWith({
    String? id,
    String? userCode,
    String? username,
    String? email,
    String? fullName,
    String? phoneNumber,
    UserGender? gender,
    String? avatarAsset,
    String? bio,
    RoleModel? role,
    CounselorDetail? counselorDetail,
  }) {
    return UserProfile(
      id: id ?? this.id,
      userCode: userCode ?? this.userCode,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      gender: gender ?? this.gender,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      bio: bio ?? this.bio,
      role: role ?? this.role,
      counselorDetail: counselorDetail ?? this.counselorDetail,
    );
  }
}
