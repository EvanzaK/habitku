import 'package:flutter_riverpod/flutter_riverpod.dart';

class CalendarDayItem {
  final String dayNameShort; // "SEN", "SEL", "RAB"
  final int dayNumber;        // 16, 17, 18
  final DateTime date;
  final bool isCompleted;     // Menentukan titik hijau di bawah

  const CalendarDayItem({
    required this.dayNameShort,
    required this.dayNumber,
    required this.date,
    required this.isCompleted,
  });
}

class WeeklyCalendarState {
  final List<CalendarDayItem> days;
  final int selectedIndex; // Index hari aktif yang dipilih (default: 2 = RAB 18)

  const WeeklyCalendarState({
    required this.days,
    this.selectedIndex = 2,
  });

  CalendarDayItem get selectedDay => days[selectedIndex];

  WeeklyCalendarState copyWith({
    List<CalendarDayItem>? days,
    int? selectedIndex,
  }) {
    return WeeklyCalendarState(
      days: days ?? this.days,
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }
}

class WeeklyCalendarNotifier extends StateNotifier<WeeklyCalendarState> {
  WeeklyCalendarNotifier() : super(_generateInitialState());

  static WeeklyCalendarState _generateInitialState() {
    final now = DateTime.now();
    // Senin dari minggu saat ini (1 = Senin ... 7 = Minggu)
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final shortNames = ['SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB', 'MIN'];

    final items = List.generate(7, (i) {
      final date = monday.add(Duration(days: i));
      return CalendarDayItem(
        dayNameShort: shortNames[i],
        dayNumber: date.day,
        date: date,
        isCompleted: false, // Akun baru bersih dimulai tanpa checklist palsu
      );
    });

    final todayIndex = (now.weekday - 1).clamp(0, 6);
    return WeeklyCalendarState(days: items, selectedIndex: todayIndex);
  }

  void selectDay(int index) {
    if (index >= 0 && index < state.days.length) {
      state = state.copyWith(selectedIndex: index);
    }
  }

  /// Sinkronkan titik hijau hari ini dengan kebiasaan yang sebenarnya selesai
  void updateTodayCompletion({required int totalHabits, required int completedHabits}) {
    final now = DateTime.now();
    final todayIndex = (now.weekday - 1).clamp(0, 6);
    if (todayIndex < state.days.length) {
      final isAllDone = totalHabits > 0 && completedHabits == totalHabits;
      final updatedDays = List<CalendarDayItem>.from(state.days);
      final current = updatedDays[todayIndex];
      if (current.isCompleted != isAllDone) {
        updatedDays[todayIndex] = CalendarDayItem(
          dayNameShort: current.dayNameShort,
          dayNumber: current.dayNumber,
          date: current.date,
          isCompleted: isAllDone,
        );
        state = state.copyWith(days: updatedDays);
      }
    }
  }
}

final weeklyCalendarProvider =
    StateNotifierProvider<WeeklyCalendarNotifier, WeeklyCalendarState>((ref) {
  return WeeklyCalendarNotifier();
});
