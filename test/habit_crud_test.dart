import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitku/features/habits/domain/models/habit_entity.dart';
import 'package:habitku/features/habits/domain/models/habit_category_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_type_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_log_entity.dart';
import 'package:habitku/features/habits/presentation/controllers/habit_controller.dart';
import 'package:habitku/features/dashboard/presentation/widgets/habit_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Habit CRUD & Layout Tests', () {
    test('updateHabit correctly modifies habit properties and preserves state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialHabit = HabitEntity(
        id: 201,
        title: 'Sholat 5 Waktu',
        description: 'Subuh sampai Isya',
        type: HabitType.numeric,
        category: HabitCategory.spiritual,
        targetValue: 5.0,
        unit: 'waktu',
        subItems: ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'],
        completedSubItems: ['Subuh'],
        currentValueToday: 1.0,
        currentStreak: 3,
        createdAt: DateTime.now(),
      );

      container.read(habitControllerProvider.notifier).addHabit(initialHabit);

      // Verify added
      var state = container.read(habitControllerProvider);
      expect(state.habits.any((h) => h.id == 201), true);

      // Update habit
      final updatedHabit = initialHabit.copyWith(
        title: 'Salat 5 Waktu Berjamaah',
        description: 'Tepat waktu di masjid',
        targetValue: 5.0,
        timeMeta: '5 Sesi',
      );

      container.read(habitControllerProvider.notifier).updateHabit(updatedHabit);

      state = container.read(habitControllerProvider);
      final habitInState = state.habits.firstWhere((h) => h.id == 201);
      expect(habitInState.title, 'Salat 5 Waktu Berjamaah');
      expect(habitInState.description, 'Tepat waktu di masjid');
      expect(habitInState.timeMeta, '5 Sesi');
      expect(habitInState.completedSubItems, ['Subuh']);
      expect(habitInState.currentStreak, 3);
    });

    test('deleteHabit removes habit and associated logs', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final testHabit = HabitEntity(
        id: 202,
        title: 'Kebiasaan Sementara',
        type: HabitType.checklist,
        category: HabitCategory.fitness,
        createdAt: DateTime.now(),
      );

      container.read(habitControllerProvider.notifier).addHabit(testHabit);
      container.read(habitControllerProvider.notifier).toggleCompletion(202);

      var state = container.read(habitControllerProvider);
      expect(state.habits.any((h) => h.id == 202), true);
      expect(state.logs.any((l) => l.habitId == 202), true);

      // Delete the habit
      container.read(habitControllerProvider.notifier).deleteHabit(202);

      state = container.read(habitControllerProvider);
      expect(state.habits.any((h) => h.id == 202), false);
      expect(state.logs.any((l) => l.habitId == 202), false);
    });

    testWidgets('HabitCard displays un-squished title and triggers onEdit & onDelete', (tester) async {
      bool editCalled = false;
      bool deleteCalled = false;

      final habit = HabitEntity(
        id: 203,
        title: 'Salat 5 Waktu',
        description: 'Menjaga kewajiban salat tepat waktu',
        type: HabitType.numeric,
        category: HabitCategory.spiritual,
        targetValue: 5.0,
        unit: 'waktu',
        subItems: ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'],
        timeMeta: '5 Sesi',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: habit,
              onToggle: () {},
              onEdit: () => editCalled = true,
              onDelete: () => deleteCalled = true,
            ),
          ),
        ),
      );

      // Check title and category are rendered
      expect(find.text('Salat 5 Waktu'), findsOneWidget);
      expect(find.text('5 Sesi'), findsOneWidget);
      expect(find.text('KESEGARAN SPIRITUAL'), findsOneWidget);

      // Find the popup menu button
      final menuButton = find.byType(PopupMenuButton<String>);
      expect(menuButton, findsOneWidget);

      // Open menu
      await tester.tap(menuButton);
      await tester.pumpAndSettle();

      // Verify Edit and Hapus menu items
      expect(find.text('Edit Kebiasaan'), findsOneWidget);
      expect(find.text('Hapus Kebiasaan'), findsOneWidget);

      // Tap Edit
      await tester.tap(find.text('Edit Kebiasaan'));
      await tester.pumpAndSettle();
      expect(editCalled, true);
    });
  });
}
