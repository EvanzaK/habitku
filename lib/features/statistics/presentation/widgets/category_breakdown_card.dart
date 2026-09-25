import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

import '../../../habits/domain/models/habit_entity.dart';
import '../../../habits/domain/models/habit_category_enum.dart';

/// Kartu Konsistensi Per Kategori (Dinamis Berdasarkan Habit Nyata Pengguna)
class CategoryBreakdownCard extends StatelessWidget {
  final List<HabitEntity> habits;

  const CategoryBreakdownCard({
    super.key,
    this.habits = const [],
  });

  @override
  Widget build(BuildContext context) {
    // Kelompokkan kategori yang benar-benar ada dalam kebiasaan pengguna
    final activeCategoryNames = <String>{};
    for (final h in habits) {
      activeCategoryNames.add(h.categoryDisplayName);
    }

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
                'Konsistensi Per Kategori',
                style: HabitKuTextStyles.habitTitle,
              ),
              if (activeCategoryNames.isNotEmpty)
                Text(
                  '${activeCategoryNames.length} Kategori Aktif',
                  style: HabitKuTextStyles.meta.copyWith(
                    color: HabitKuColors.emeraldDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          if (habits.isEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
              decoration: BoxDecoration(
                color: HabitKuColors.canvasBg,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: HabitKuColors.borderLight, width: 1.0),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.pie_chart_outline_rounded,
                    size: 32,
                    color: HabitKuColors.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum Ada Kategori Aktif',
                    style: HabitKuTextStyles.habitTitle.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tambahkan kebiasaan seperti Hidrasi, Gerak Aktif, atau Spiritual di Beranda untuk melihat rasio konsistensi di sini.',
                    textAlign: TextAlign.center,
                    style: HabitKuTextStyles.meta.copyWith(
                      fontSize: 11,
                      color: HabitKuColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            ...activeCategoryNames.map((catName) {
              final catHabits = habits.where((h) => h.categoryDisplayName == catName).toList();
              final sample = catHabits.first;
              final total = catHabits.length;
              final completed = catHabits.where((h) => h.isCompletedToday).length;
              final percentage = total == 0 ? 0.0 : (completed / total);
              final streak = catHabits.map((h) => h.currentStreak).fold(0, (max, s) => s > max ? s : max);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _buildCategoryBar(
                  emoji: sample.categoryEmoji,
                  label: sample.categoryDisplayName,
                  percentageText: '${(percentage * 100).toInt()}% ($completed/$total selesai${streak > 0 ? ' • $streak hari' : ''})',
                  percentage: percentage,
                  color: sample.categoryAccent,
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryBar({
    required String emoji,
    required String label,
    required String percentageText,
    required double percentage,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: HabitKuTextStyles.meta.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              percentageText,
              style: HabitKuTextStyles.meta.copyWith(
                color: HabitKuColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: HabitKuColors.borderLight,
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
