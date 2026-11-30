import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:gaya_hidup_teduh/screens/auth/auth_gate_screen.dart';
// import 'package:gaya_hidup_teduh/screens/iseng/iseng.dart';

import 'core/theme/app_theme.dart';

void main() {
  runApp(const GayaHidupTeduhApp());
}

class GayaHidupTeduhApp extends StatelessWidget {
  const GayaHidupTeduhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gaya Hidup Teduh',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const TeduhScrollBehavior(),
      home: const AuthGateScreen(),
      // home: const Iseng(),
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