import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Rak Medali Pencapaian (Dinamis Berdasarkan Pencapaian Riil)
class BadgeShowcaseCard extends StatelessWidget {
  final int totalHabits;
  final int maxStreak;
  final List<String> unlockedBadgeIds;

  const BadgeShowcaseCard({
    super.key,
    this.totalHabits = 0,
    this.maxStreak = 0,
    this.unlockedBadgeIds = const [],
  });

  @override
  Widget build(BuildContext context) {
    // Evaluasi status medali riil
    final isFirstStepUnlocked = totalHabits > 0 || unlockedBadgeIds.contains('badge_first_step');
    final isWeekStreakUnlocked = maxStreak >= 7 || unlockedBadgeIds.contains('badge_week_streak');
    final isHydrationUnlocked = unlockedBadgeIds.contains('badge_hydration_master');

    int unlockedCount = 0;
    if (isFirstStepUnlocked) unlockedCount++;
    if (isWeekStreakUnlocked) unlockedCount++;
    if (isHydrationUnlocked) unlockedCount++;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: HabitKuColors.borderLight, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Medali Pencapaian',
                style: HabitKuTextStyles.habitTitle,
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                decoration: BoxDecoration(
                  color: HabitKuColors.pillInactive,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$unlockedCount dari 8 Terbuka',
                  style: HabitKuTextStyles.meta.copyWith(
                    fontSize: 9.5,
                    color: unlockedCount > 0 ? HabitKuColors.emeraldDark : HabitKuColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3 Kolom Medali (Responsif Terkunci vs Terbuka)
          Row(
            children: [
              Expanded(
                child: _buildBadgeTile(
                  isUnlocked: isFirstStepUnlocked,
                  emoji: '🌱',
                  title: 'Langkah Awal',
                  subtitle: isFirstStepUnlocked ? 'Habit Pertama' : 'Buat 1 Habit',
                  bgColor: HabitKuColors.spiritualCardBg,
                  borderColor: HabitKuColors.spiritualBorder,
                  textColor: HabitKuColors.emeraldDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildBadgeTile(
                  isUnlocked: isWeekStreakUnlocked,
                  emoji: '🔥',
                  title: '7 Hari Juara',
                  subtitle: isWeekStreakUnlocked ? 'Streak 1 Minggu' : 'Streak 7 Hari',
                  bgColor: HabitKuColors.fitnessCardBg,
                  borderColor: HabitKuColors.fitnessBorder,
                  textColor: HabitKuColors.fitnessAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildBadgeTile(
                  isUnlocked: isHydrationUnlocked,
                  emoji: '💧',
                  title: 'Master Hidrasi',
                  subtitle: isHydrationUnlocked ? '14 Hari Minum' : '14 Hari Minum',
                  bgColor: HabitKuColors.hydrationCardBg,
                  borderColor: HabitKuColors.hydrationBorder,
                  textColor: HabitKuColors.hydrationAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeTile({
    required bool isUnlocked,
    required String emoji,
    required String title,
    required String subtitle,
    required Color bgColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 6.0),
      decoration: BoxDecoration(
        color: isUnlocked ? bgColor : HabitKuColors.canvasBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: isUnlocked ? borderColor : HabitKuColors.borderLight,
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          Text(
            isUnlocked ? emoji : '🔒',
            style: TextStyle(
              fontSize: 24,
              color: isUnlocked ? null : HabitKuColors.textSecondary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: HabitKuTextStyles.meta.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isUnlocked ? textColor : HabitKuColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: HabitKuTextStyles.meta.copyWith(
              fontSize: 8.5,
              fontWeight: FontWeight.w400,
              color: HabitKuColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
