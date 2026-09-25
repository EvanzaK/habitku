import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitku/features/habits/domain/models/habit_entity.dart';
import 'package:habitku/features/habits/domain/models/habit_category_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_type_enum.dart';
import 'package:habitku/features/habits/domain/models/custom_category.dart';
import 'package:habitku/features/habits/presentation/controllers/habit_controller.dart';
import 'package:habitku/features/dashboard/presentation/widgets/habit_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Checklist Habits & Custom Categories Tests', () {
    test('HabitEntity with CustomCategory returns correct dynamic getters', () {
      final habit = HabitEntity(
        id: 301,
        title: 'Membaca Dokumentasi Flutter',
        type: HabitType.checklist,
        category: HabitCategory.literacy,
        customCategoryName: 'Belajar Koding',
        customCategoryEmoji: '💻',
        customCategoryColor: 0xFF2E7D32,
        createdAt: DateTime.now(),
      );

      expect(habit.categoryDisplayName, 'Belajar Koding');
      expect(habit.categoryEmoji, '💻');
      expect(habit.categoryAccent, const Color(0xFF2E7D32));

      // Serialization and deserialization preserves custom category
      final json = habit.toJson();
      final restored = HabitEntity.fromJson(json);
      expect(restored.customCategoryName, 'Belajar Koding');
      expect(restored.customCategoryEmoji, '💻');
      expect(restored.customCategoryColor, 0xFF2E7D32);
      expect(restored.type, HabitType.checklist);
    });

    testWidgets('HabitCard displays "Tidak" for uncompleted checklist and "Ya" when completed', (tester) async {
      bool toggled = false;

      // Uncompleted checklist habit
      final uncompletedHabit = HabitEntity(
        id: 302,
        title: 'Makan Sayur',
        type: HabitType.checklist,
        category: HabitCategory.fitness,
        targetValue: 1.0,
        currentValueToday: 0.0,
        // Even if subItems accidentally exists, checklist must never show them
        subItems: ['Pagi', 'Siang'],
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: uncompletedHabit,
              onToggle: () => toggled = true,
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Verify Checklist meta is displayed
      expect(find.text('Checklist (Ya/Tidak)'), findsOneWidget);
      // Verify sub-session chips are NOT displayed
      expect(find.text('Pagi'), findsNothing);
      expect(find.text('Siang'), findsNothing);

      // Verify "Tidak" button is displayed
      expect(find.text('Tidak'), findsOneWidget);

      // Tap on "Tidak" button to toggle
      await tester.tap(find.text('Tidak'));
      await tester.pump();
      expect(toggled, true);

      // Now pump completed checklist habit
      final completedHabit = uncompletedHabit.copyWith(
        currentValueToday: 1.0,
        isCompletedToday: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: completedHabit,
              onToggle: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Verify "Ya" button is displayed
      expect(find.text('Ya'), findsOneWidget);
    });

    testWidgets('HabitCard displays custom category name and emoji correctly', (tester) async {
      final customCategoryHabit = HabitEntity(
        id: 303,
        title: 'Membaca Al-Qur\'an',
        type: HabitType.checklist,
        category: HabitCategory.spiritual,
        customCategoryName: 'Ibadah Harian',
        customCategoryEmoji: '📖',
        customCategoryColor: 0xFF1B5E20,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: customCategoryHabit,
              onToggle: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Displayed name is 'Ibadah Harian'
      expect(find.text('Ibadah Harian'), findsOneWidget);
      expect(find.text('📖'), findsOneWidget);
      expect(find.text('Membaca Al-Qur\'an'), findsOneWidget);
    });

    test('HabitController manages custom categories correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(habitControllerProvider.notifier);

      const customCat = CustomCategory(
        name: 'Olahraga Malam',
        emoji: '🏃',
        colorValue: 0xFFD84315,
      );

      notifier.addCustomCategory(customCat);

      var state = container.read(habitControllerProvider);
      expect(state.customCategories.any((c) => c.name == 'Olahraga Malam'), true);

      notifier.deleteCustomCategory('Olahraga Malam');

      state = container.read(habitControllerProvider);
      expect(state.customCategories.any((c) => c.name == 'Olahraga Malam'), false);
    });
  });
}
