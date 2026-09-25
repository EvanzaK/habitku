import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitku/core/database/initial_seed_data.dart';
import 'package:habitku/features/habits/domain/models/habit_entity.dart';
import 'package:habitku/features/journal/domain/models/journal_entry_entity.dart';
import 'package:habitku/features/profile/domain/models/user_profile_entity.dart';

void main() {
  group('Offline JSON Backup & Restore Tests', () {
    test('Akun baru memiliki daftar kebiasaan dan jurnal awal kosong', () {
      expect(InitialSeedData.defaultHabits.isEmpty, true);
      expect(InitialSeedData.defaultJournalEntries.isEmpty, true);
      expect(InitialSeedData.defaultProfile.totalXp, 0);
      expect(InitialSeedData.defaultProfile.currentLevel, 1);
    });

    test('HabitEntity serialization round-trip berhasil', () {
      final habit = InitialSeedData.sampleTestHabits.first;
      final jsonMap = habit.toJson();
      final restored = HabitEntity.fromJson(jsonMap);

      expect(restored.id, habit.id);
      expect(restored.title, habit.title);
      expect(restored.type, habit.type);
      expect(restored.category, habit.category);
      expect(restored.targetValue, habit.targetValue);
      expect(restored.currentStreak, habit.currentStreak);
    });

    test('JournalEntryEntity serialization round-trip berhasil', () {
      final journal = InitialSeedData.sampleTestJournals.first;
      final jsonMap = journal.toJson();
      final restored = JournalEntryEntity.fromJson(jsonMap);

      expect(restored.id, journal.id);
      expect(restored.title, journal.title);
      expect(restored.content, journal.content);
      expect(restored.tag, journal.tag);
    });

    test('UserProfileEntity serialization round-trip berhasil', () {
      final profile = InitialSeedData.defaultProfile;
      final jsonMap = profile.toJson();
      final restored = UserProfileEntity.fromJson(jsonMap);

      expect(restored.name, profile.name);
      expect(restored.fullName, profile.fullName);
      expect(restored.totalXp, profile.totalXp);
      expect(restored.currentLevel, profile.currentLevel);
      expect(restored.isMorningBriefingActive, profile.isMorningBriefingActive);
      expect(restored.morningBriefingTime, profile.morningBriefingTime);
    });

    test('Full App Backup JSON payload encode/decode valid', () {
      final backupPayload = {
        'appName': 'HabitKu',
        'version': '1.0.0',
        'exportedAt': DateTime.now().toIso8601String(),
        'profile': InitialSeedData.defaultProfile.toJson(),
        'habits': InitialSeedData.sampleTestHabits.map((h) => h.toJson()).toList(),
        'journals': InitialSeedData.sampleTestJournals.map((j) => j.toJson()).toList(),
      };

      final jsonStr = json.encode(backupPayload);
      expect(jsonStr.isNotEmpty, true);

      final decoded = json.decode(jsonStr) as Map<String, dynamic>;
      expect(decoded['appName'], 'HabitKu');
      expect((decoded['habits'] as List).length, 2);
      expect((decoded['journals'] as List).length, 1);
    });
  });
}
