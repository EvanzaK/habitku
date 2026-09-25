import '../../features/habits/domain/models/habit_entity.dart';
import '../../features/habits/domain/models/habit_type_enum.dart';
import '../../features/habits/domain/models/habit_category_enum.dart';
import '../../features/journal/domain/models/journal_entry_entity.dart';
import '../../features/profile/domain/models/user_profile_entity.dart';

/// Data awal (Seed Data) untuk akun baru yang bersih (Clean Slate),
/// di mana pengguna mengisi sendiri kebiasaan dan datanya dari awal.
class InitialSeedData {
  /// Akun baru dimulai dengan daftar kebiasaan kosong
  static List<HabitEntity> get defaultHabits => [];

  /// Akun baru dimulai dengan jurnal kosong
  static List<JournalEntryEntity> get defaultJournalEntries => [];

  /// Profil segar pengguna baru (Level 1, 0 XP)
  static UserProfileEntity get defaultProfile => const UserProfileEntity();

  /// Template / Rekomendasi kebiasaan cepat yang dapat dipilih pengguna
  static List<HabitEntity> get quickSuggestionTemplates => [
        HabitEntity(
          id: 101,
          title: 'Minum 8 Gelas Air',
          description: 'Hidrasi tubuh teratur sepanjang hari',
          type: HabitType.numeric,
          category: HabitCategory.hydration,
          targetValue: 8.0,
          currentValueToday: 0.0,
          unit: 'gelas',
          stepIncrement: 1.0,
          timeOfDay: 'morning',
          timeMeta: '8 gelas • Sepanjang Hari',
          createdAt: DateTime.now(),
        ),
        HabitEntity(
          id: 102,
          title: 'Olahraga Ringan 15 Menit',
          description: 'Jalan santai, peregangan, atau lari kecil',
          type: HabitType.timer,
          category: HabitCategory.fitness,
          targetValue: 15.0,
          unit: 'menit',
          timeOfDay: 'morning',
          timeMeta: '15 menit • Pagi',
          createdAt: DateTime.now(),
        ),
        HabitEntity(
          id: 103,
          title: 'Membaca Buku 10 Halaman',
          description: 'Satu bab inspirasi setiap malam',
          type: HabitType.numeric,
          category: HabitCategory.literacy,
          targetValue: 10.0,
          currentValueToday: 0.0,
          unit: 'halaman',
          stepIncrement: 5.0,
          timeOfDay: 'evening',
          timeMeta: '10 halaman • Malam',
          createdAt: DateTime.now(),
        ),
      ];

  /// Data sampel untuk pengujian unit (Unit Tests)
  static List<HabitEntity> get sampleTestHabits => [
        HabitEntity(
          id: 1,
          title: 'Ketenangan Pagi',
          description: 'Salat dhuha • Dzikir • Doa',
          type: HabitType.checklist,
          category: HabitCategory.spiritual,
          timeOfDay: 'morning',
          timeMeta: '15 menit • ☀️ Pagi',
          currentStreak: 12,
          bestStreak: 14,
          isCompletedToday: true,
          createdAt: DateTime.now().subtract(const Duration(days: 14)),
        ),
        HabitEntity(
          id: 2,
          title: 'Minum Infus Kammil',
          description: 'Setiap ± 2 jam • 09:30 - 21:00',
          type: HabitType.numeric,
          category: HabitCategory.hydration,
          targetValue: 8.0,
          currentValueToday: 8.0,
          unit: 'gelas',
          stepIncrement: 1.0,
          timeOfDay: 'morning',
          timeMeta: '8 gelas • ☀️ Pagi',
          currentStreak: 14,
          bestStreak: 16,
          isCompletedToday: true,
          createdAt: DateTime.now().subtract(const Duration(days: 16)),
        ),
      ];

  static List<JournalEntryEntity> get sampleTestJournals => [
        JournalEntryEntity(
          id: 1,
          dateString: '2026-09-18',
          title: 'Ketenangan Jalan Pagi',
          content: 'Berhasil bangun lebih awal dan jalan santai 30 menit.',
          tag: 'REFLEKSI PAGI',
          createdAt: DateTime.now(),
        ),
      ];
}
