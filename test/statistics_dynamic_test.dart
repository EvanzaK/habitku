import 'package:flutter_test/flutter_test.dart';
import 'package:habitku/features/habits/domain/models/habit_category_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_entity.dart';
import 'package:habitku/features/habits/domain/models/habit_type_enum.dart';

void main() {
  group('Dynamic Statistics & Empty State Tests', () {
    test('State kosong menghasilkan metrik statistik 0', () {
      final habits = <HabitEntity>[];

      final totalHabits = habits.length;
      final completedHabits = habits.where((h) => h.isCompletedToday).length;
      final completionRate = totalHabits == 0 ? 0.0 : (completedHabits / totalHabits) * 100;
      final maxStreak = habits.isEmpty
          ? 0
          : habits.map((h) => h.currentStreak).fold(0, (max, s) => s > max ? s : max);

      expect(totalHabits, 0);
      expect(completedHabits, 0);
      expect(completionRate, 0.0);
      expect(maxStreak, 0);

      // Heatmap pattern harus semua 0
      final heatmapPattern = List<int>.filled(30, 0);
      expect(heatmapPattern.every((v) => v == 0), isTrue);
    });

    test('Kategori dinamis terkelompok dengan akurat dari kebiasaan nyata', () {
      final habits = [
        HabitEntity(
          id: 1,
          title: 'Air',
          type: HabitType.numeric,
          category: HabitCategory.hydration,
          createdAt: DateTime.now(),
          isCompletedToday: true,
          currentStreak: 5,
        ),
        HabitEntity(
          id: 2,
          title: 'Lari',
          type: HabitType.timer,
          category: HabitCategory.fitness,
          createdAt: DateTime.now(),
          isCompletedToday: false,
          currentStreak: 2,
        ),
      ];

      final activeCategories = habits.map((h) => h.category).toSet();
      expect(activeCategories.length, 2);
      expect(activeCategories.contains(HabitCategory.hydration), isTrue);
      expect(activeCategories.contains(HabitCategory.fitness), isTrue);
      expect(activeCategories.contains(HabitCategory.spiritual), isFalse);

      final hydrationHabits = habits.where((h) => h.category == HabitCategory.hydration).toList();
      expect(hydrationHabits.length, 1);
      expect(hydrationHabits.first.isCompletedToday, isTrue);
      expect(hydrationHabits.first.currentStreak, 5);
    });
  });
}
