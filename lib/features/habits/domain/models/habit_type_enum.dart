/// 4 Tipe Kebiasaan yang didukung di HabitKu (Opsi B Multi-Tipe)
enum HabitType {
  /// Biner (Ya / Tidak): Cukup 1-tap untuk mencentang selesai
  checklist,

  /// Kuantitatif / Numerik: Memiliki target angka dan satuan (+/- stepper)
  numeric,

  /// Durasi / Timer: Stopwatch atau countdown aktif dalam aplikasi
  timer,

  /// Kebiasaan Buruk: Penghitung hari bersih bebas kebiasaan negatif
  breakHabit;

  String get label {
    switch (this) {
      case HabitType.checklist:
        return 'Checklist (Ya/Tidak)';
      case HabitType.numeric:
        return 'Target Numerik';
      case HabitType.timer:
        return 'Durasi / Timer';
      case HabitType.breakHabit:
        return 'Break Bad Habit';
    }
  }
}
