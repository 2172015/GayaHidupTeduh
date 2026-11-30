import '../models/user_model.dart';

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
    return user;
  }

  @override
  Future<UserModel> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (username == _demoClientUsername && password == _demoClientPassword) {
      return UserModel(
        id: '1',
        username: username,
        email: 'user@teduh.id',
        firstName: 'User',
        lastName: 'Teduh',
        phoneNumber: '+6281234567890',
      );
    }
    throw Exception(
      'Username atau password salah. (Demo: $_demoClientUsername / $_demoClientPassword)',
    );
  }
}
