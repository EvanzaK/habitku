import 'dart:ui';
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/main_navigation_screen.dart';

/// Konfigurasi ScrollBehavior global untuk menghasilkan inersia dan kelenturan (bouncing)
/// sehalus mungkin di iOS Safari, Android, dan Web.
class HabitKuScrollBehavior extends MaterialScrollBehavior {
  const HabitKuScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}

/// Root Widget HabitKu Application
class HabitKuApp extends StatelessWidget {
  const HabitKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabitKu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const HabitKuScrollBehavior(),
      home: const MainNavigationScreen(),
    );
  }
}
