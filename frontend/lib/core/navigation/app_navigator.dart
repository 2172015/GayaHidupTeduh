import 'package:flutter/material.dart';
import 'package:gaya_hidup_teduh/screens/booking/counselor_list_screen.dart';
import 'package:gaya_hidup_teduh/screens/booking/counselor_profile_screen.dart';
import 'package:gaya_hidup_teduh/screens/counseling/client/counseling_screen.dart';
import 'package:gaya_hidup_teduh/screens/profile/client/profile_screen.dart';
import 'package:gaya_hidup_teduh/services/counseling_service.dart';
import 'package:gaya_hidup_teduh/services/mood_service.dart';

import '../../models/counseling/counselor_detail.dart';
import '../../models/mood/mood_record.dart';
import '../../models/user/user_profile.dart';
import '../../models/user/user_model.dart';
import '../../services/auth_service.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/profile/counselor/counselor_account_screen.dart';
import '../../screens/home/counselor/counselor_dashboard_screen.dart';
import '../../screens/schedule/counselor/counselor_schedule_screen.dart';
import '../../screens/counseling/counselor/counselor_sessions_screen.dart';
import '../../screens/diary/client/diary_screen.dart';
import '../../screens/home/client/home_screen.dart';
import '../../screens/mood/client/mood_history_screen.dart';
import '../../screens/mood/client/mood_tracker_screen.dart';

class AppNavigator {
  AppNavigator._();

  static UserModel? _currentUser;
  static UserModel? get currentUser => _currentUser;

  static String _currentFullname = 'User';
  static String _currentUserId = '278392';

  static String get currentUserId => _currentUserId;
  static String get currentFullname => _currentFullname;

  static String _currentCounselorId = 'c2';
  static String get currentCounselorId => _currentCounselorId;

  static void setActiveUser({
    required String fullname,
    String userId = '278392',
  }) {
    if (fullname.trim().isNotEmpty) {
      _currentFullname = fullname.trim();
    }
    _currentUserId = userId;
  }

  static void setActiveSession(UserModel user) {
    _currentUser = user;
    _currentUserId = user.id;
    _currentFullname = user.fullName.trim().isNotEmpty
        ? user.fullName.trim()
        : user.username;
    if (user.role.isCounselor) {
      _currentCounselorId = user.id;
    }
  }

  static void clearSession() {
    _currentUser = null;
    _currentUserId = '';
    _currentFullname = 'User';
    _currentCounselorId = '';
  }

  /// Arahkan user otomatis sesuai role (`client`, `counselor`, `admin`)
  static void routeByRole(BuildContext context, UserModel user) {
    setActiveSession(user);

    if (user.role.isCounselor) {
      toCounselorDashboard(context);
      return;
    }

    if (user.role.isAdmin) {
      // Sementara sebelum AdminDashboardScreen dibuat
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Dashboard Admin')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Login Admin berhasil: ${user.fullName} (${user.userCode})',
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => logout(context),
                    child: const Text('Keluar'),
                  ),
                ],
              ),
            ),
          ),
        ),
        (route) => false,
      );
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
      _buildTabRoute(DiaryScreen(userId: _currentUserId)),
      (route) => false,
    );
  }

  /// Membuka layar pengisian check-in suasana hati harian ([MoodTrackerScreen]).
  static Future<MoodRecord?> toMoodTracker(
    BuildContext context, {
    MoodService? moodService,
  }) {
    return Navigator.push<MoodRecord>(
      context,
      MaterialPageRoute<MoodRecord>(
        builder: (_) =>
            MoodTrackerScreen(userId: _currentUserId, moodService: moodService),
      ),
    );
  }

  static Future<void> toMoodHistory(BuildContext context) {
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MoodHistoryScreen(userId: _currentUserId),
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
      _buildTabRoute(CounselingScreen(userId: _currentUserId)),
      (route) => false,
    );
  }

  static Future<void> toBookSession(BuildContext context) {
    final service = MockCounselingService()..clearCart();
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CounselorListScreen(
          userId: _currentUserId,
          counselingService: service,
        ),
      ),
    );
  }

  /// Membuka langsung profil konselor untuk tanggal terawal (+24 jam) dari Beranda,
  /// dengan tombol kembali mengarah ke [CounselorListScreen].
  static Future<void> toCounselorProfileFromHome(
    BuildContext context, {
    required UserProfile counselor,
    CounselingService? counselingService,
  }) {
    final service = (counselingService ?? MockCounselingService())..clearCart();
    final earliestDate = CounselorDetail.earliestBookableDate();

    Navigator.push<void>(
      context,
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => CounselorListScreen(
          userId: _currentUserId,
          initialDate: earliestDate,
          counselingService: service,
        ),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: const Duration(milliseconds: 220),
      ),
    );

    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CounselorProfileScreen(
          userId: _currentUserId,
          counselor: counselor,
          selectedDate: earliestDate,
          counselingService: service,
        ),
      ),
    );
  }

  static void toProfile(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(ProfileScreen(userId: _currentUserId)),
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
  }) {
    _currentCounselorId = counselorId;
    if (fullname.trim().isNotEmpty) {
      _currentFullname = fullname.trim();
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
      _buildTabRoute(
        CounselorDashboardScreen(counselorId: _currentCounselorId),
      ),
      (route) => false,
    );
  }

  static void toCounselorSessions(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(CounselorSessionsScreen(counselorId: _currentCounselorId)),
      (route) => false,
    );
  }

  static void toCounselorSchedule(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(CounselorScheduleScreen(counselorId: _currentCounselorId)),
      (route) => false,
    );
  }

  static void toCounselorProfile(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      _buildTabRoute(CounselorAccountScreen(counselorId: _currentCounselorId)),
      (route) => false,
    );
  }
}
