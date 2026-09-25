import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitku/features/habits/domain/models/habit_entity.dart';
import 'package:habitku/features/habits/domain/models/habit_category_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_type_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_log_entity.dart';
import 'package:habitku/features/habits/presentation/controllers/habit_controller.dart';
import 'package:habitku/features/statistics/presentation/widgets/daily_history_table_card.dart';

void main() {
  group('Habit Daily History & Table Dataset Tests', () {
    test('Perekaman log otomatis saat kebiasaan dicentang', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final testHabit = HabitEntity(
        id: 101,
        title: 'Minum 8 Gelas Air',
        type: HabitType.checklist,
        category: HabitCategory.hydration,
        targetValue: 8.0,
        unit: 'gelas',
        createdAt: DateTime.now(),
      );

      container.read(habitControllerProvider.notifier).addHabit(testHabit);
      container.read(habitControllerProvider.notifier).toggleCompletion(101);

      final state = container.read(habitControllerProvider);
      expect(state.logs.length, 1);
      final log = state.logs.first;
      expect(log.habitId, 101);
      expect(log.habitTitle, 'Minum 8 Gelas Air');
      expect(log.isCompleted, true);
      expect(log.recordedValue, 8.0);
    });

    test('Perekaman stepper numerik mencatat nilai aktual melebihi target (4x makan)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final testHabit = HabitEntity(
        id: 102,
        title: 'Pola Makan Sehat',
        type: HabitType.numeric,
        category: HabitCategory.relaxation,
        targetValue: 3.0,
        unit: 'kali',
        createdAt: DateTime.now(),
      );

      container.read(habitControllerProvider.notifier).addHabit(testHabit);
      // Tambah stepper hingga 4 kali
      container.read(habitControllerProvider.notifier).updateNumeric(102, 4.0);

      final state = container.read(habitControllerProvider);
      expect(state.logs.length, 1);
      final log = state.logs.first;
      expect(log.habitTitle, 'Pola Makan Sehat');
      expect(log.recordedValue, 4.0);
      expect(log.targetValue, 3.0);
      expect(log.isCompleted, true);
    });

    test('Perekaman sub-items mencatat detail sesi (Salat Subuh & Dzuhur)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final testHabit = HabitEntity(
        id: 103,
        title: 'Salat 5 Waktu',
        type: HabitType.numeric,
        category: HabitCategory.spiritual,
        targetValue: 5.0,
        unit: 'waktu',
        subItems: ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'],
        createdAt: DateTime.now(),
      );

      container.read(habitControllerProvider.notifier).addHabit(testHabit);
      container.read(habitControllerProvider.notifier).toggleSubItem(103, 'Subuh');
      container.read(habitControllerProvider.notifier).toggleSubItem(103, 'Dzuhur');

      final state = container.read(habitControllerProvider);
      expect(state.logs.length, 1);
      final log = state.logs.first;
      expect(log.habitTitle, 'Salat 5 Waktu');
      expect(log.completedSubItems, ['Subuh', 'Dzuhur']);
      expect(log.recordedValue, 2.0);
      expect(log.isCompleted, false); // Baru 2 dari 5 waktu
    });

    testWidgets('DailyHistoryTableCard menampilkan tabel dengan kolom dan data valid', (tester) async {
      final sampleLogs = [
        HabitLogEntity(
          id: 1,
          habitId: 101,
          habitTitle: 'Pola Makan Sehat',
          categoryName: 'NUTRISI',
          dateString: '2026-09-18',
          isCompleted: true,
          recordedValue: 4.0,
          targetValue: 3.0,
          unit: 'kali',
          completedSubItems: ['Sarapan', 'Makan Siang', 'Makan Malam'],
          timestamp: DateTime(2026, 9, 18, 19, 30),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DailyHistoryTableCard(logs: sampleLogs),
            ),
          ),
        ),
      );

      expect(find.text('REKAP RIWAYAT HARIAN'), findsOneWidget);
      expect(find.text('Tabel Log & Dataset Aktivitas'), findsOneWidget);
      expect(find.text('Pola Makan Sehat'), findsOneWidget);
      expect(find.text('2026-09-18'), findsOneWidget);
      expect(find.text('✓ Selesai'), findsOneWidget);
    });
  });
}
