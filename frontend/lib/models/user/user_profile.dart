import '../counseling/counselor_detail.dart';
import 'role_model.dart';
import 'user_gender.dart';

class UserProfile {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String phoneNumber;
  final UserGender gender;
  final String avatarAsset;
  final RoleModel role;
  final CounselorDetail? counselorDetail;

  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    this.gender = UserGender.preferNotToSay,
    this.avatarAsset = 'assets/images/profilepicture/male_1.jpg',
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

  UserProfile copyWith({
    String? id,
    String? username,
    String? email,
    String? fullName,
    String? phoneNumber,
    UserGender? gender,
    String? avatarAsset,
    RoleModel? role,
    CounselorDetail? counselorDetail,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      gender: gender ?? this.gender,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      role: role ?? this.role,
      counselorDetail: counselorDetail ?? this.counselorDetail,
    );
  }
}
