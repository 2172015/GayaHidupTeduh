import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gaya_hidup_teduh/screens/auth/auth_gate_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/l10n/locale_controller.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocaleController.instance.init();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(const GayaHidupTeduhApp());
}

class GayaHidupTeduhApp extends StatelessWidget {
  const GayaHidupTeduhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguageMode>(
      valueListenable: LocaleController.instance,
      builder: (context, languageMode, _) {
        return MaterialApp(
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
          home: const AuthGateScreen(),
        );
      },
    );
  }
}

/// Mengaktifkan scroll menggunakan pointer/mouse serta scrollbar interaktif
/// di seluruh halaman aplikasi Gaya Hidup Teduh.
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
