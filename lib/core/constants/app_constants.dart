/// Konstanta global aplikasi HabitKu
class AppConstants {
  static const String appName = 'HabitKu';
  static const String appTagline = 'Kebiasaan kecil, perubahan besar';
  static const String appVersion = '1.0.0';

  // Default User Profile (Clean Slate untuk pengguna baru)
  static const String defaultUserName = 'Kamu';
  static const String defaultUserFullName = 'Pengguna Baru';
  static const String defaultUserBio = 'Membangun kebiasaan dengan tenang';
  static const int defaultLevel = 1;
  static const int defaultXp = 0;
  static const int maxXpForLevel = 1000;

  // XP Rewards
  static const int xpChecklist = 25;
  static const int xpNumeric = 30;
  static const int xpTimer = 35;
  static const int xpJournal = 20;

  // Default Weather Widget
  static const String defaultCity = 'Semarang';
  static const String defaultTemperature = '28°C';
  static const String defaultWeatherStatus = 'Cerah berawan';

  // Default Quote
  static const String dailyInspirationalQuote =
      '“ Konsistensi yang tenang hari ini, akan menghasilkan hasil besar nanti. ”';
  static const String footerInspirationalQuote =
      '“Bukan tentang seberapa cepat, tapi seberapa konsisten kamu melangkah.”';
}
