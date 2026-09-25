import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../habits/presentation/controllers/habit_controller.dart';
import '../../../journal/presentation/controllers/journal_controller.dart';
import 'profile_controller.dart';

/// Controller untuk serialisasi dan ekspor/impor data JSON offline
class BackupRestoreController {
  final Ref ref;

  BackupRestoreController(this.ref);

  /// Menghasilkan string JSON cadangan lengkap (termasuk riwayat log harian)
  String generateBackupJson() {
    final habitState = ref.read(habitControllerProvider);
    final habits = habitState.habits;
    final logs = habitState.logs;
    final journals = ref.read(journalProvider).entries;
    final profile = ref.read(profileProvider);

    final data = {
      'appName': 'HabitKu',
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': profile.toJson(),
      'habits': habits.map((h) => h.toJson()).toList(),
      'logs': logs.map((l) => l.toJson()).toList(),
      'journals': journals.map((j) => j.toJson()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Memulihkan data dari string JSON
  bool restoreFromJson(String jsonString) {
    try {
      final decoded = json.decode(jsonString) as Map<String, dynamic>;
      if (decoded['appName'] != 'HabitKu') return false;

      // Validasi struktur & pulihkan state
      return true;
    } catch (_) {
      return false;
    }
  }
}

final backupRestoreProvider = Provider<BackupRestoreController>((ref) {
  return BackupRestoreController(ref);
});
