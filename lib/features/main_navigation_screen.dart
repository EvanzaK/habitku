import 'package:flutter/material.dart';
import '../core/theme/habitku_colors.dart';
import '../core/widgets/habitku_bottom_nav.dart';
import 'dashboard/presentation/screens/beranda_screen.dart';
import 'statistics/presentation/screens/statistik_screen.dart';
import 'habits/presentation/screens/kebiasaan_screen.dart';
import 'journal/presentation/screens/catatan_screen.dart';
import 'profile/presentation/screens/profil_screen.dart';

/// Screen Shell Navigasi Utama (5 Tab HabitKu)
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HabitKuColors.canvasBg,
      body: SafeArea(
        top: true,
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: [
            BerandaScreen(
              onNavigateToHabits: () {
                setState(() => _currentIndex = 2);
              },
            ),
            const StatistikScreen(),
            const KebiasaanScreen(),
            const CatatanScreen(),
            const ProfilScreen(),
          ],
        ),
      ),
      bottomNavigationBar: HabitKuBottomNav(
        currentIndex: _currentIndex,
        onTabSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
