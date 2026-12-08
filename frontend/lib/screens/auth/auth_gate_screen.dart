import 'package:flutter/material.dart';

import '../../core/navigation/app_navigator.dart';
import '../../services/auth_service.dart';
import '../../widgets/dialogs/loading_screen.dart';
import 'login_screen.dart';

class AuthGateScreen extends StatefulWidget {
  final AuthService? authService;

  const AuthGateScreen({super.key, this.authService});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? SupabaseAuthService();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final currentUser = await _authService.getCurrentUser();
    if (!mounted) return;

    if (currentUser != null) {
      AppNavigator.routeByRole(context, currentUser);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const LoadingScreen(message: 'Menyiapkan ruang tenangmu...');
  }
}
