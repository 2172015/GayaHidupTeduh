import 'user_gender.dart';

class UserProfile {
  final String id;
  final String username;
  final String email;
  final String fullName;
  final String phoneNumber;
  final UserGender gender;
  final String description;
  final String avatarAsset;

  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    this.gender = UserGender.preferNotToSay,
    this.description = '',
    this.avatarAsset = 'assets/images/profilepicture/male_1.jpg',
  });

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
    String? description,
    String? avatarAsset,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      gender: gender ?? this.gender,
      description: description ?? this.description,
      avatarAsset: avatarAsset ?? this.avatarAsset,
    );
  }
}
