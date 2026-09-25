import 'package:flutter_test/flutter_test.dart';
import 'package:habitku/core/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator Tests', () {
    final today = DateTime(2026, 9, 18);

    test('Harus mengembalikan 0 jika list tanggal kosong', () {
      final streak = StreakCalculator.calculateCurrentStreak([], referenceDate: today);
      expect(streak, 0);
    });

    test('Harus menghitung streak aktif jika hari ini dan kemarin dicentang', () {
      final dates = [
        '2026-09-18', // Hari ini
        '2026-09-17', // Kemarin
        '2026-09-16', // 2 hari lalu
      ];
      final streak = StreakCalculator.calculateCurrentStreak(dates, referenceDate: today);
      expect(streak, 3);
    });

    test('Streak tetap berlanjut jika hari ini belum dicentang tapi kemarin dicentang', () {
      final dates = [
        '2026-09-17', // Kemarin
        '2026-09-16', // 2 hari lalu
        '2026-09-15', // 3 hari lalu
      ];
      final streak = StreakCalculator.calculateCurrentStreak(dates, referenceDate: today);
      expect(streak, 3);
    });

    test('Streak reset jadi 0 jika hari ini dan kemarin bolong', () {
      final dates = [
        '2026-09-15', // Bolong 2 hari
        '2026-09-14',
      ];
      final streak = StreakCalculator.calculateCurrentStreak(dates, referenceDate: today);
      expect(streak, 0);
    });

    test('Streak Freeze menutupi 1 hari libur tanpa mereset streak', () {
      final dates = [
        '2026-09-18', // Hari ini
        // 2026-09-17 bolong!
        '2026-09-16', // Dicentang
        '2026-09-15', // Dicentang
      ];
      final streakWithFreeze = StreakCalculator.calculateCurrentStreak(
        dates,
        referenceDate: today,
        availableFreezes: 1,
      );
      expect(streakWithFreeze, 3);
    });
  });
}
