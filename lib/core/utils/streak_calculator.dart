/// Algoritma penghitung streak konsistensi dan konsumsi streak freeze
class StreakCalculator {
  /// Menghitung streak aktif berdasarkan tanggal-tanggal selesai (format YYYY-MM-DD)
  static int calculateCurrentStreak(
    List<String> completedDates, {
    DateTime? referenceDate,
    int availableFreezes = 0,
  }) {
    if (completedDates.isEmpty) return 0;

    final ref = referenceDate ?? DateTime.now();
    final sortedDates = completedDates.toSet().toList()
      ..sort((a, b) => b.compareTo(a)); // urutkan dari paling baru

    final todayStr = formatDate(ref);
    final yesterdayStr = formatDate(ref.subtract(const Duration(days: 1)));

    // Jika hari ini belum dicentang, kita cek apakah kemarin dicentang
    int streak = 0;
    DateTime checkDate = ref;

    if (!sortedDates.contains(todayStr)) {
      // Periksa kemarin
      if (sortedDates.contains(yesterdayStr)) {
        checkDate = ref.subtract(const Duration(days: 1));
      } else {
        return 0; // Streak terputus
      }
    }

    // Hitung mundur hari demi hari
    while (true) {
      final dateStr = formatDate(checkDate);
      if (sortedDates.contains(dateStr)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        // Cek apakah ada freeze tersedia untuk menutupi 1 hari libur/sakit
        if (availableFreezes > 0) {
          availableFreezes--;
          checkDate = checkDate.subtract(const Duration(days: 1));
        } else {
          break;
        }
      }
    }

    return streak;
  }

  static String formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
