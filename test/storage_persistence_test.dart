import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:habitku/core/services/storage_service.dart';
import 'package:habitku/features/habits/domain/models/habit_entity.dart';
import 'package:habitku/features/habits/domain/models/habit_category_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_type_enum.dart';
import 'package:habitku/features/habits/domain/models/habit_log_entity.dart';
import 'package:habitku/features/profile/domain/models/user_profile_entity.dart';
import 'package:habitku/features/habits/presentation/controllers/habit_controller.dart';
import 'package:habitku/features/profile/presentation/controllers/profile_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('StorageService & Auto-Save Persistence Tests', () {
    test('StorageService save and load habits correctly', () async {
      final habits = [
        HabitEntity(
          id: 501,
          title: 'Salat 5 Waktu',
          description: 'Subuh sampai Isya',
          type: HabitType.numeric,
          category: HabitCategory.spiritual,
          targetValue: 5.0,
          unit: 'waktu',
          subItems: ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'],
          completedSubItems: ['Subuh', 'Dzuhur'],
          currentValueToday: 2.0,
          currentStreak: 5,
          timeMeta: '5 Sesi',
          createdAt: DateTime.now(),
        ),
      ];

      await StorageService.saveHabits(habits);
      final loaded = await StorageService.loadHabits();

      expect(loaded, isNotNull);
      expect(loaded!.length, 1);
      expect(loaded.first.id, 501);
      expect(loaded.first.title, 'Salat 5 Waktu');
      expect(loaded.first.completedSubItems, ['Subuh', 'Dzuhur']);
      expect(loaded.first.currentStreak, 5);
    });

    test('StorageService save and load logs correctly', () async {
      final logs = [
        HabitLogEntity(
          id: 601,
          habitId: 501,
          habitTitle: 'Salat 5 Waktu',
          categoryName: 'Spiritual',
          dateString: '2026-09-21',
          isCompleted: false,
          recordedValue: 2.0,
          targetValue: 5.0,
          unit: 'waktu',
          completedSubItems: ['Subuh', 'Dzuhur'],
          timestamp: DateTime.now(),
        ),
      ];

      await StorageService.saveLogs(logs);
      final loaded = await StorageService.loadLogs();

      expect(loaded, isNotNull);
      expect(loaded!.length, 1);
      expect(loaded.first.habitId, 501);
      expect(loaded.first.recordedValue, 2.0);
    });

    test('StorageService save and load profile correctly', () async {
      const profile = UserProfileEntity(
        name: 'Ahmad',
        fullName: 'Ahmad Fauzi',
        bio: 'Konsisten setiap hari',
        totalXp: 150,
        currentLevel: 1,
        morningBriefingTime: '06:00',
        eveningReviewTime: '21:00',
      );

      await StorageService.saveProfile(profile);
      final loaded = await StorageService.loadProfile();

      expect(loaded, isNotNull);
      expect(loaded!.name, 'Ahmad');
      expect(loaded.fullName, 'Ahmad Fauzi');
      expect(loaded.morningBriefingTime, '06:00');
    });

    test('HabitNotifier auto-persists and auto-loads state', () async {
      // Create notifier and add habit
      final notifier1 = HabitNotifier(initialHabits: []);
      final habit = HabitEntity(
        id: 701,
        title: 'Minum 8 Gelas Air',
        type: HabitType.numeric,
        category: HabitCategory.hydration,
        targetValue: 8.0,
        unit: 'gelas',
        createdAt: DateTime.now(),
      );

      notifier1.addHabit(habit);
      // Let async save complete
      await Future.delayed(const Duration(milliseconds: 50));

      // Verify saved in StorageService
      final savedHabits = await StorageService.loadHabits();
      expect(savedHabits, isNotNull);
      expect(savedHabits!.any((h) => h.id == 701), true);

      // Create new notifier simulating app restart / reload after update
      final notifier2 = HabitNotifier(initialHabits: []);
      await Future.delayed(const Duration(milliseconds: 50));

      expect(notifier2.state.habits.any((h) => h.id == 701), true);
    });

    test('ProfileNotifier auto-persists and auto-loads profile', () async {
      final notifier1 = ProfileNotifier();
      notifier1.updateProfile(
        name: 'Budi',
        fullName: 'Budi Santoso',
        bio: 'Hidup sehat',
        avatarUrl: '',
      );

      await Future.delayed(const Duration(milliseconds: 50));

      // Create new notifier simulating app restart
      final notifier2 = ProfileNotifier();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(notifier2.state.name, 'Budi');
      expect(notifier2.state.fullName, 'Budi Santoso');
    });
  });
}
