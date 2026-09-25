import 'package:flutter_test/flutter_test.dart';
import 'package:habitku/features/dashboard/presentation/controllers/weekly_calendar_controller.dart';

void main() {
  group('WeeklyCalendarController Real-Time Tests', () {
    test('Kalender mingguan otomatis mengarah ke tanggal dan hari hari ini', () {
      final notifier = WeeklyCalendarNotifier();
      final state = notifier.state;

      final now = DateTime.now();
      final expectedIndex = (now.weekday - 1).clamp(0, 6);

      expect(state.days.length, 7);
      expect(state.selectedIndex, expectedIndex);
      expect(state.selectedDay.dayNumber, now.day);
      expect(state.selectedDay.date.year, now.year);
      expect(state.selectedDay.date.month, now.month);
    });

    test('updateTodayCompletion memperbarui status checklist hari ini', () {
      final notifier = WeeklyCalendarNotifier();
      
      // Awalnya false
      expect(notifier.state.selectedDay.isCompleted, isFalse);

      // Selesaikan semua
      notifier.updateTodayCompletion(totalHabits: 3, completedHabits: 3);
      expect(notifier.state.selectedDay.isCompleted, isTrue);

      // Jika belum selesai semua
      notifier.updateTodayCompletion(totalHabits: 3, completedHabits: 2);
      expect(notifier.state.selectedDay.isCompleted, isFalse);

      // Jika 0 kebiasaan
      notifier.updateTodayCompletion(totalHabits: 0, completedHabits: 0);
      expect(notifier.state.selectedDay.isCompleted, isFalse);
    });
  });
}
