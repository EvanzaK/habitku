import 'package:flutter_test/flutter_test.dart';
import 'package:habitku/features/habits/domain/models/habit_entity.dart';
import 'package:habitku/features/habits/domain/models/habit_type_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_category_enum.dart';
import 'package:habitku/features/habits/presentation/controllers/habit_controller.dart';

void main() {
  group('Energy & Habit Calculation Tests', () {
    test('Persentase energi 0% jika tidak ada kebiasaan selesai', () {
      final habits = [
        HabitEntity(
          id: 1,
          title: 'Habit A',
          type: HabitType.checklist,
          category: HabitCategory.spiritual,
          isCompletedToday: false,
          createdAt: DateTime.now(),
        ),
        HabitEntity(
          id: 2,
          title: 'Habit B',
          type: HabitType.checklist,
          category: HabitCategory.fitness,
          isCompletedToday: false,
          createdAt: DateTime.now(),
        ),
      ];

      final state = HabitListState(habits: habits);
      expect(state.completedCount, 0);
      expect(state.totalCount, 2);
      expect(state.energyPercentage, 0.0);
    });

    test('Persentase energi 66.67% (dibulatkan ~68% di UI) jika 4 dari 6 selesai', () {
      final habits = List.generate(6, (index) {
        return HabitEntity(
          id: index + 1,
          title: 'Habit $index',
          type: HabitType.checklist,
          category: HabitCategory.spiritual,
          isCompletedToday: index < 4, // 4 selesai, 2 belum
          createdAt: DateTime.now(),
        );
      });

      final state = HabitListState(habits: habits);
      expect(state.completedCount, 4);
      expect(state.totalCount, 6);
      expect((state.energyPercentage).round(), 67);
    });

    test('Persentase energi 100% jika semua kebiasaan selesai', () {
      final habits = [
        HabitEntity(
          id: 1,
          title: 'Habit 1',
          type: HabitType.checklist,
          category: HabitCategory.spiritual,
          isCompletedToday: true,
          createdAt: DateTime.now(),
        ),
      ];

      final state = HabitListState(habits: habits);
      expect(state.completedCount, 1);
      expect(state.energyPercentage, 100.0);
    });
  });
}
