import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/habits/domain/models/habit_entity.dart';
import '../../features/habits/domain/models/habit_log_entity.dart';
import '../../features/profile/domain/models/user_profile_entity.dart';

/// Layanan Penyimpanan Lokal Permanen (Persistent Local Storage)
/// Menyimpan data habits, logs, dan profil ke internal storage HP menggunakan SharedPreferences.
/// Data tetap tersimpan aman saat aplikasi ditutup, HP direstart, maupun saat update APK rilis baru.
class StorageService {
  static const String _keyHabits = 'habitku_persistent_habits_v1';
  static const String _keyLogs = 'habitku_persistent_logs_v1';
  static const String _keyProfile = 'habitku_persistent_profile_v1';
  static const String _keyCustomCategories = 'habitku_persistent_custom_categories_v1';

  static SharedPreferences? _prefs;

  static Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Simpan seluruh daftar kebiasaan ke storage lokal
  static Future<void> saveHabits(List<HabitEntity> habits) async {
    try {
      final prefs = await _getPrefs();
      final jsonList = habits.map((h) => h.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await prefs.setString(_keyHabits, jsonString);
    } catch (e) {
      // Ignore or log error
    }
  }

  /// Muat daftar kebiasaan dari storage lokal
  static Future<List<HabitEntity>?> loadHabits() async {
    try {
      final prefs = await _getPrefs();
      final jsonString = prefs.getString(_keyHabits);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        return decoded
            .map((item) => HabitEntity.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // Ignore or log error
    }
    return null;
  }

  /// Simpan seluruh riwayat log ke storage lokal
  static Future<void> saveLogs(List<HabitLogEntity> logs) async {
    try {
      final prefs = await _getPrefs();
      final jsonList = logs.map((l) => l.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      await prefs.setString(_keyLogs, jsonString);
    } catch (e) {
      // Ignore or log error
    }
  }

  /// Muat riwayat log dari storage lokal
  static Future<List<HabitLogEntity>?> loadLogs() async {
    try {
      final prefs = await _getPrefs();
      final jsonString = prefs.getString(_keyLogs);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        return decoded
            .map((item) => HabitLogEntity.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // Ignore or log error
    }
    return null;
  }

  /// Simpan profil pengguna ke storage lokal
  static Future<void> saveProfile(UserProfileEntity profile) async {
    try {
      final prefs = await _getPrefs();
      final jsonString = jsonEncode(profile.toJson());
      await prefs.setString(_keyProfile, jsonString);
    } catch (e) {
      // Ignore or log error
    }
  }

  /// Muat profil pengguna dari storage lokal
  static Future<UserProfileEntity?> loadProfile() async {
    try {
      final prefs = await _getPrefs();
      final jsonString = prefs.getString(_keyProfile);
      if (jsonString != null && jsonString.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(jsonString);
        return UserProfileEntity.fromJson(decoded);
      }
    } catch (e) {
      // Ignore or log error
    }
    return null;
  }

  /// Simpan daftar kategori kustom ke storage lokal
  static Future<void> saveCustomCategories(List<Map<String, dynamic>> categories) async {
    try {
      final prefs = await _getPrefs();
      final jsonString = jsonEncode(categories);
      await prefs.setString(_keyCustomCategories, jsonString);
    } catch (e) {
      // Ignore or log error
    }
  }

  /// Muat daftar kategori kustom dari storage lokal
  static Future<List<Map<String, dynamic>>?> loadCustomCategories() async {
    try {
      final prefs = await _getPrefs();
      final jsonString = prefs.getString(_keyCustomCategories);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        return decoded
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      }
    } catch (e) {
      // Ignore or log error
    }
    return null;
  }

  /// Hapus semua data (Reset Akun Bersih)
  static Future<void> clearAll() async {
    try {
      final prefs = await _getPrefs();
      await prefs.remove(_keyHabits);
      await prefs.remove(_keyLogs);
      await prefs.remove(_keyProfile);
      await prefs.remove(_keyCustomCategories);
    } catch (e) {
      // Ignore or log error
    }
  }
}
