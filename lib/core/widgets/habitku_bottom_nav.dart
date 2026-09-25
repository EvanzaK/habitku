import 'package:flutter/material.dart';
import '../theme/habitku_colors.dart';
import '../theme/habitku_text_styles.dart';

/// Bilah Navigasi Bawah 5 Tab Interaktif HabitKu
class HabitKuBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const HabitKuBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: HabitKuColors.borderLight, width: 1.0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            index: 0,
            label: 'Beranda',
            icon: Icons.home_rounded,
          ),
          _buildNavItem(
            index: 1,
            label: 'Statistik',
            icon: Icons.bar_chart_rounded,
          ),
          _buildNavItem(
            index: 2,
            label: 'Kebiasaan',
            icon: Icons.eco_rounded,
          ),
          _buildNavItem(
            index: 3,
            label: 'Catatan',
            icon: Icons.edit_note_rounded,
          ),
          _buildNavItem(
            index: 4,
            label: 'Profil',
            icon: Icons.person_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final isSelected = currentIndex == index;
    final color = isSelected ? HabitKuColors.emeraldDark : HabitKuColors.textSecondary;

    return InkWell(
      onTap: () => onTabSelected(index),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: isSelected
                  ? HabitKuTextStyles.navActive
                  : HabitKuTextStyles.navInactive,
            ),
          ],
        ),
      ),
    );
  }
}
