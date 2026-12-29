import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gaya_hidup_teduh/screens/auth/auth_gate_screen.dart';
import 'package:gaya_hidup_teduh/screens/auth/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/l10n/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_clock.dart';
import 'core/utils/session_timeout_manager.dart';
import 'widgets/dialogs/demo_clock_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocaleController.instance.init();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  await AppClock.instance.init();

  runApp(const GayaHidupTeduhApp());
}

class GayaHidupTeduhApp extends StatefulWidget {
  const GayaHidupTeduhApp({super.key});

  @override
  State<GayaHidupTeduhApp> createState() => _GayaHidupTeduhAppState();
}

class _GayaHidupTeduhAppState extends State<GayaHidupTeduhApp>
    with WidgetsBindingObserver {
  static final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();

  bool _isCheckingResumeSession = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      unawaited(SessionTimeoutManager.touchActivity());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_checkSessionOnResume());
    }
  }

  Future<void> _checkSessionOnResume() async {
    if (_isCheckingResumeSession) return;
    if (SupabaseConfig.client.auth.currentSession == null) return;

    _isCheckingResumeSession = true;
    try {
      final isValid = await SessionTimeoutManager.validateOrExpireSession();
      if (!isValid && mounted) {
        _navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } finally {
      _isCheckingResumeSession = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguageMode>(
      valueListenable: LocaleController.instance,
      builder: (context, languageMode, _) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'Gaya Hidup Teduh',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          scrollBehavior: const TeduhScrollBehavior(),
          locale: languageMode.toLocale(),
          supportedLocales: const [Locale('id'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (deviceLocale, supportedLocales) {
            if (deviceLocale?.languageCode == 'en') {
              return const Locale('en');
            }
            return const Locale('id');
          },
          builder: (context, child) => _PhoneFrame(
            child: DemoClockOverlay(navigatorKey: _navigatorKey, child: child!),
          ),
          home: const AuthGateScreen(),
        );
      },
    );
  }
}

/// Mengaktifkan scroll menggunakan pointer/mouse, menghilangkan overscroll stretch,
/// serta menampilkan scrollbar interaktif di seluruh halaman aplikasi Gaya Hidup Teduh.
class TeduhScrollBehavior extends MaterialScrollBehavior {
  const TeduhScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) != Axis.vertical) return child;
    return Scrollbar(
      controller: details.controller,
      interactive: true,
      radius: const Radius.circular(8),
      child: child,
    );
  }
}

/// Di web layar lebar: batasi aplikasi ke lebar HP dengan sudut membulat.
/// Di layar sempit (HP asli / browser HP): tampil penuh tanpa bingkai.
class _PhoneFrame extends StatelessWidget {
  static const double _maxWidth = 430;
  static const double _maxHeight = 932;
  static const double _radius = 32;

  final Widget child;
  const _PhoneFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    final size = MediaQuery.sizeOf(context);
    final isWide = size.width > _maxWidth + 48;
    if (!isWide) return child;

    final frameHeight = size.height > _maxHeight + 48
        ? _maxHeight
        : size.height - 48;

    return ColoredBox(
      color: const Color(0xFFE4E1D8),
      child: Center(
        child: Container(
          width: _maxWidth,
          height: frameHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 32,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_radius),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: Size(_maxWidth, frameHeight),
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
