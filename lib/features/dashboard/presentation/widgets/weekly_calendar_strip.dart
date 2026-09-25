import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../controllers/weekly_calendar_controller.dart';

/// Strip Kalender Mingguan Horizontal 7 Kapsul Hari
class WeeklyCalendarStrip extends StatelessWidget {
  final WeeklyCalendarState calendarState;
  final ValueChanged<int> onDaySelected;

  const WeeklyCalendarStrip({
    super.key,
    required this.calendarState,
    required this.onDaySelected,
  });

  static const _dayNames = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];
  static const _monthNames = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  String _formatHeaderDate(DateTime d) {
    final dayName = _dayNames[(d.weekday - 1).clamp(0, 6)];
    final monthName = _monthNames[(d.month - 1).clamp(0, 11)];
    return '$dayName, ${d.day} $monthName ${d.year}';
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final selectedDay = calendarState.selectedDay;
    final isSelectedToday = _isToday(selectedDay.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Tanggal Real-Time Bahasa Indonesia
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 2.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatHeaderDate(selectedDay.date),
                style: HabitKuTextStyles.meta.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: HabitKuColors.emeraldDark,
                ),
              ),
              if (isSelectedToday)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1F2E6),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: HabitKuColors.emeraldDark.withOpacity(0.2),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    'Hari Ini',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: HabitKuColors.emeraldDark,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // 7 Kapsul Hari Horizontal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(calendarState.days.length, (index) {
            final day = calendarState.days[index];
            final isSelected = calendarState.selectedIndex == index;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: GestureDetector(
                  onTap: () => onDaySelected(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      vertical: isSelected ? 10.0 : 8.0,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? HabitKuColors.emeraldDark : Colors.white,
                      borderRadius: BorderRadius.circular(isSelected ? 18.0 : 14.0),
                      border: Border.all(
                        color: isSelected
                            ? HabitKuColors.emeraldDark
                            : HabitKuColors.borderLight,
                        width: 1.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: HabitKuColors.emeraldDark.withOpacity(0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          day.dayNameShort,
                          style: HabitKuTextStyles.calendarDayLabel.copyWith(
                            fontSize: 8.5,
                            color: isSelected
                                ? HabitKuColors.mintAccent
                                : HabitKuColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${day.dayNumber}',
                          style: HabitKuTextStyles.calendarDayNumber.copyWith(
                            fontSize: isSelected ? 13.5 : 12.0,
                            color: isSelected ? Colors.white : HabitKuColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Indikator Titik Hijau Konsistensi (hanya tampil jika ritual hari ini sudah tuntas)
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: day.isCompleted
                                ? (isSelected ? Colors.white : HabitKuColors.checkGreen)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
