/// Utility pemformatan tanggal bahasa Indonesia untuk HabitKu
class DateFormatter {
  static const List<String> dayNamesFull = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu'
  ];

  static const List<String> dayNamesShort = [
    'SEN',
    'SEL',
    'RAB',
    'KAM',
    'JUM',
    'SAB',
    'MIN'
  ];

  static const List<String> monthNamesFull = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];

  /// Format: "Senin, 18 September"
  static String formatGreetingDate(DateTime date) {
    final dayName = dayNamesFull[date.weekday - 1];
    final monthName = monthNamesFull[date.month - 1];
    return '$dayName, ${date.day} $monthName';
  }

  /// Singkatan hari: "RAB"
  static String getDayShort(int weekday) {
    if (weekday < 1 || weekday > 7) return 'SEN';
    return dayNamesShort[weekday - 1];
  }

  /// String kunci tanggal: "2026-09-18"
  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
