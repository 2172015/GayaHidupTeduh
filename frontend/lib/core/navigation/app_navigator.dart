import 'package:flutter/material.dart';

import '../../models/user/user_model.dart';
import '../../screens/admin/admin_master_account_screen.dart';
import '../../screens/admin/admin_transactions_screen.dart';
import '../../screens/admin/admin_users_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/booking/counselor_list_screen.dart';
import '../../screens/counseling/client/counseling_screen.dart';
import '../../screens/counseling/counselor/counselor_sessions_screen.dart';
import '../../screens/diary/client/diary_screen.dart';
import '../../screens/home/admin/admin_dashboard_screen.dart';
import '../../screens/home/client/home_screen.dart';
import '../../screens/home/counselor/counselor_dashboard_screen.dart';
import '../../screens/mood/client/mood_history_screen.dart';
import '../../screens/profile/client/profile_screen.dart';
import '../../screens/profile/counselor/counselor_account_screen.dart';
import '../../screens/schedule/counselor/counselor_schedule_screen.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../config/supabase_config.dart';

class AppNavigator {
  AppNavigator._();

  static UserModel? _currentUser;
  static UserModel? get currentUser => _currentUser;

  static String _currentFullname = 'User';
  static String _currentUserId = '';
  static String _currentCounselorId = '';

  static String get currentUserId => _currentUserId.isNotEmpty
      ? _currentUserId
      : (SupabaseConfig.client.auth.currentUser?.id ?? '');

  static String get currentFullname => _currentFullname;

  static String? _currentAvatarAsset;
  static String? get currentAvatarAsset =>
      _currentAvatarAsset ?? _currentUser?.profilePicture;

  static String get currentCounselorId => _currentCounselorId.isNotEmpty
      ? _currentCounselorId
      : (SupabaseConfig.client.auth.currentUser?.id ?? '');

  static void setActiveUser({
    required String fullname,
    String userId = '',
    String? avatarAsset,
  }) {
    if (fullname.trim().isNotEmpty) {
      _currentFullname = fullname.trim();
    }
    if (userId.trim().isNotEmpty) {
      _currentUserId = userId.trim();
    }
    if (avatarAsset != null && avatarAsset.trim().isNotEmpty) {
      _currentAvatarAsset = avatarAsset.trim();
    }
  }

  static void setActiveSession(UserModel user) {
    _currentUser = user;
    _currentUserId = user.id;
    _currentFullname = user.fullName.trim().isNotEmpty
        ? user.fullName.trim()
        : user.username;
    _currentAvatarAsset = user.profilePicture;
    if (user.role.isCounselor) {
      _currentCounselorId = user.id;
    }
  }

  static void clearSession() {
    _currentUser = null;
    _currentUserId = '';
    _currentFullname = 'User';
    _currentCounselorId = '';
    _currentAvatarAsset = null;
  }

  /// Arahkan user otomatis sesuai role (`client`, `counselor`, `admin`)
  static void routeByRole(BuildContext context, UserModel user) {
    setActiveSession(user);

    if (user.role.isCounselor) {
      toCounselorDashboard(context);
      return;
    }

    if (user.role.isAdmin) {
      toAdminDashboard(context);
      return;
    }

    toHome(context, fullname: user.fullName);
  }

  static Future<void> logout(
    BuildContext context, {
    AuthService? authService,
  }) async {
    final service = authService ?? SupabaseAuthService();
    await service.logout();
    clearSession();
    if (!context.mounted) return;
    toLogin(context);
  }

  /// Handler terpusat untuk TeduhBottomNav di semua halaman utama
  static void onBottomNavTapped(
    BuildContext context, {
    required int currentIndex,
    required int targetIndex,
  }) {
    if (currentIndex == targetIndex) return;

    switch (targetIndex) {
      case 0:
        toHome(context);
        break;
      case 1:
        toDiary(context);
        break;
      case 2:
        toCounseling(context);
        break;
      case 3:
        toProfile(context);
        break;
    }
  }

  /// Navigasi Tab Utama (membersihkan stack agar highlight nav bar selalu akurat)
  static void toHome(BuildContext context, {String? fullname}) {
    if (fullname != null && fullname.trim().isNotEmpty) {
      _currentFullname = fullname.trim();
    }

    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(HomeScreen(fullname: _currentFullname)),
      (route) => false,
    );
  }

  static void toDiary(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(DiaryScreen(userId: currentUserId)),
      (route) => false,
    );
  }

  static Future<void> toMoodHistory(BuildContext context) {
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MoodHistoryScreen(userId: currentUserId),
      ),
    );
  }

  /// Navigasi Autentikasi
  static void toLogin(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  static void toRegister(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
    );
  }

  static void toCounseling(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(CounselingScreen(userId: currentUserId)),
      (route) => false,
    );
  }

  static Future<void> toBookSession(BuildContext context) {
    final service = SupabaseBookingService()..clearCart();
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            CounselorListScreen(userId: currentUserId, bookingService: service),
      ),
    );
  }

  static void toProfile(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(ProfileScreen(userId: currentUserId)),
      (route) => false,
    );
  }

  static PageRouteBuilder<void> _buildTabRoute(Widget page) {
    return PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => page,
      transitionDuration: const Duration(milliseconds: 160),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  static void setActiveCounselor({
    required String counselorId,
    required String fullname,
    String? avatarAsset,
  }) {
    _currentCounselorId = counselorId;
    if (fullname.trim().isNotEmpty) {
      _currentFullname = fullname.trim();
    }
    if (avatarAsset != null && avatarAsset.trim().isNotEmpty) {
      _currentAvatarAsset = avatarAsset.trim();
    }
  }

  static void onCounselorBottomNavTapped(
    BuildContext context, {
    required int currentIndex,
    required int targetIndex,
  }) {
    if (currentIndex == targetIndex) return;
    switch (targetIndex) {
      case 0:
        toCounselorDashboard(context);
        break;
      case 1:
        toCounselorSchedule(context);
        break;
      case 2:
        toCounselorSessions(context);
        break;
      case 3:
        toCounselorProfile(context);
        break;
    }
  }

  static void toCounselorDashboard(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(CounselorDashboardScreen(counselorId: currentCounselorId)),
      (route) => false,
    );
  }

  static void toCounselorSessions(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(CounselorSessionsScreen(counselorId: currentCounselorId)),
      (route) => false,
    );
  }

  static void toCounselorSchedule(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(CounselorScheduleScreen(counselorId: currentCounselorId)),
      (route) => false,
    );
  }

  static void toCounselorProfile(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(CounselorAccountScreen(counselorId: currentCounselorId)),
      (route) => false,
    );
  }

  static void onAdminBottomNavTapped(
    BuildContext context, {
    required int currentIndex,
    required int targetIndex,
  }) {
    if (currentIndex == targetIndex) return;
    switch (targetIndex) {
      case 0:
        toAdminDashboard(context);
        break;
      case 1:
        toAdminUsers(context);
        break;
      case 2:
        toAdminTransactions(context);
        break;
      case 3:
        toAdminMasterAccount(context);
        break;
    }
  }

  static void toAdminDashboard(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(const AdminDashboardScreen()),
      (route) => false,
    );
  }

  static void toAdminUsers(
    BuildContext context, {
    String? initialRoleId,
    bool initialOnlyPendingVerification = false,
  }) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(
        AdminUsersScreen(
          initialRoleId: initialRoleId,
          initialOnlyPendingVerification: initialOnlyPendingVerification,
        ),
      ),
      (route) => false,
    );
  }

  static void toAdminTransactions(
    BuildContext context, {
    String? initialStatus,
  }) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(AdminTransactionsScreen(initialStatus: initialStatus)),
      (route) => false,
    );
  }

  static void toAdminMasterAccount(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(const AdminMasterAccountScreen()),
      (route) => false,
    );
  }
}
