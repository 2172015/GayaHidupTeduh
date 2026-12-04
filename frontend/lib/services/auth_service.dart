import '../models/user/user_model.dart';
import '../models/user/user_profile.dart';

abstract class AuthService {
  Future<UserModel?> getCurrentUser();
  Future<UserModel> register(UserModel user);
  Future<UserModel> login(String username, String password);
}

class MockAuthService implements AuthService {
  final String _demoClientUsername = 'Client';
  final String _demoClientPassword = 'client123';

  @override
  Future<UserModel?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 900));
    return null;
  }

  @override
  Future<UserModel> register(UserModel user) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final defaultAvatar = UserProfile.defaultAvatarForGender(user.gender);
    return user.copyWith(
      id: user.id.isNotEmpty
          ? user.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      profilePicture: (user.profilePicture ?? '').trim().isNotEmpty
          ? user.profilePicture
          : defaultAvatar,
    );
  }

  @override
  Future<UserModel> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (username == _demoClientUsername && password == _demoClientPassword) {
      return const UserModel(
        id: '1',
        username: 'Client',
        email: 'user@teduh.id',
        fullName: 'User Teduh',
        phoneNumber: '+6281234567890',
        profilePicture: 'assets/images/profilepicture/male_1.jpg',
      );
    }
    throw Exception(
      'Nama pengguna atau kata sandi salah. (Demo: $_demoClientUsername / $_demoClientPassword)',
    );
  }
}
