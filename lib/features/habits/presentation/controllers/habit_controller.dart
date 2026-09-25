import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/initial_seed_data.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/models/habit_entity.dart';
import '../../domain/models/habit_log_entity.dart';
import '../../domain/models/custom_category.dart';

/// State list habit di HabitKu dengan Riwayat Log Harian & Kategori Kustom
class HabitListState {
  final List<HabitEntity> habits;
  final List<HabitLogEntity> logs;
  final List<CustomCategory> customCategories;
  final String activeFilter; // 'semua', 'pagi', 'siang', 'malam'

  const HabitListState({
    required this.habits,
    this.logs = const [],
    this.customCategories = const [],
    this.activeFilter = 'semua',
  });

  HabitListState copyWith({
    List<HabitEntity>? habits,
    List<HabitLogEntity>? logs,
    List<CustomCategory>? customCategories,
    String? activeFilter,
  }) {
    return HabitListState(
      habits: habits ?? this.habits,
      logs: logs ?? this.logs,
      customCategories: customCategories ?? this.customCategories,
      activeFilter: activeFilter ?? this.activeFilter,
    );
  }

  // Filtered habits
  List<HabitEntity> get filteredHabits {
    if (activeFilter == 'pagi') {
      return habits.where((h) => h.timeOfDay == 'morning').toList();
    } else if (activeFilter == 'siang') {
      return habits.where((h) => h.timeOfDay == 'afternoon').toList();
    } else if (activeFilter == 'malam') {
      return habits.where((h) => h.timeOfDay == 'evening').toList();
    }
    return habits;
  }

  int get completedCount => habits.where((h) => h.isCompletedToday).length;
  int get totalCount => habits.length;
  double get energyPercentage =>
      totalCount == 0 ? 0.0 : (completedCount / totalCount) * 100;

  /// Daftar seluruh log diurutkan dari yang terbaru
  List<HabitLogEntity> get logsSorted {
    final list = List<HabitLogEntity>.from(logs);
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }
}

class HabitNotifier extends StateNotifier<HabitListState> {
  HabitNotifier({List<HabitEntity>? initialHabits})
      : super(HabitListState(habits: initialHabits ?? InitialSeedData.defaultHabits)) {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final savedHabits = await StorageService.loadHabits();
    final savedLogs = await StorageService.loadLogs();
    final savedCategories = await StorageService.loadCustomCategories();
    if (savedHabits != null || savedLogs != null || savedCategories != null) {
      state = state.copyWith(
        habits: savedHabits ?? state.habits,
        logs: savedLogs ?? state.logs,
        customCategories: savedCategories != null
            ? savedCategories.map((m) => CustomCategory.fromJson(m)).toList()
            : state.customCategories,
      );
    }
  }

  void _saveToStorage() {
    StorageService.saveHabits(state.habits);
    StorageService.saveLogs(state.logs);
    StorageService.saveCustomCategories(
      state.customCategories.map((c) => c.toJson()).toList(),
    );
  }

  void setFilter(String filter) {
    state = state.copyWith(activeFilter: filter);
  }

  /// Perekaman log harian otomatis saat kebiasaan diperbarui
  void _recordHabitLog({
    required HabitEntity habit,
    required bool isCompleted,
    required double recordedValue,
    required List<String> completedSubItems,
  }) {
    final now = DateTime.now();
    final dateStr =
        "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final updatedLogs = List<HabitLogEntity>.from(state.logs);
    final existingIndex = updatedLogs.indexWhere(
      (l) => l.habitId == habit.id && l.dateString == dateStr,
    );

    final newLog = HabitLogEntity(
      id: existingIndex >= 0
          ? updatedLogs[existingIndex].id
          : now.millisecondsSinceEpoch,
      habitId: habit.id,
      habitTitle: habit.title,
      categoryName: habit.categoryDisplayName,
      dateString: dateStr,
      isCompleted: isCompleted,
      recordedValue: recordedValue,
      targetValue: habit.targetValue,
      unit: habit.unit,
      completedSubItems: List<String>.from(completedSubItems),
      timestamp: now,
    );

    if (existingIndex >= 0) {
      updatedLogs[existingIndex] = newLog;
    } else {
      updatedLogs.add(newLog);
    }

    state = state.copyWith(logs: updatedLogs);
    _saveToStorage();
  }

  /// 1-Tap Toggle Selesai untuk habit checklist / borongan
  void toggleCompletion(int habitId) {
    HabitEntity? targetHabit;
    bool nextCompleted = false;
    double nextVal = 0.0;
    List<String> nextSubItems = [];

    final updatedHabits = state.habits.map((h) {
      if (h.id == habitId) {
        targetHabit = h;
        nextCompleted = !h.isCompletedToday;
        nextVal = nextCompleted
            ? (h.targetValue > 0 ? h.targetValue : 1.0)
            : 0.0;
        nextSubItems = nextCompleted ? List<String>.from(h.subItems) : [];
        return h.copyWith(
          isCompletedToday: nextCompleted,
          currentValueToday: nextVal,
          completedSubItems: nextSubItems,
          currentStreak: nextCompleted
              ? h.currentStreak + 1
              : (h.currentStreak > 0 ? h.currentStreak - 1 : 0),
        );
      }
      return h;
    }).toList();

    state = state.copyWith(habits: updatedHabits);

    if (targetHabit != null) {
      _recordHabitLog(
        habit: targetHabit!,
        isCompleted: nextCompleted,
        recordedValue: nextVal,
        completedSubItems: nextSubItems,
      );
    }
  }

  /// Stepper numerik (+/-) - Bisa mencatat lebih dari target (misal: target 3x makan, tercatat 4x)
  void updateNumeric(int habitId, double delta) {
    HabitEntity? targetHabit;
    double nextVal = 0.0;
    bool isDone = false;
    List<String> updatedSubItems = [];

    final updatedHabits = state.habits.map((h) {
      if (h.id == habitId) {
        targetHabit = h;
        nextVal = (h.currentValueToday + delta).clamp(0.0, 99.0);
        isDone = nextVal >= h.targetValue;
        updatedSubItems = List<String>.from(h.completedSubItems);

        // Sinkronkan subItems jika ada
        if (h.subItems.isNotEmpty) {
          if (delta > 0 && updatedSubItems.length < h.subItems.length) {
            final nextItem = h.subItems.firstWhere(
              (item) => !updatedSubItems.contains(item),
              orElse: () => '',
            );
            if (nextItem.isNotEmpty) updatedSubItems.add(nextItem);
          } else if (delta < 0 && updatedSubItems.isNotEmpty) {
            updatedSubItems.removeLast();
          }
        }

        return h.copyWith(
          currentValueToday: nextVal,
          completedSubItems: updatedSubItems,
          isCompletedToday: isDone,
        );
      }
      return h;
    }).toList();

    state = state.copyWith(habits: updatedHabits);

    if (targetHabit != null) {
      _recordHabitLog(
        habit: targetHabit!,
        isCompleted: isDone,
        recordedValue: nextVal,
        completedSubItems: updatedSubItems,
      );
    }
  }

  /// Toggle checklist per sesi khusus (misal: Subuh, Dzuhur, Ashar, Maghrib, Isya)
  void toggleSubItem(int habitId, String subItemName) {
    HabitEntity? targetHabit;
    double nextVal = 0.0;
    bool isDone = false;
    List<String> updatedCompleted = [];

    final updatedHabits = state.habits.map((h) {
      if (h.id == habitId) {
        targetHabit = h;
        updatedCompleted = List<String>.from(h.completedSubItems);
        if (updatedCompleted.contains(subItemName)) {
          updatedCompleted.remove(subItemName);
        } else {
          updatedCompleted.add(subItemName);
        }
        nextVal = updatedCompleted.length.toDouble();
        isDone = h.subItems.isNotEmpty
            ? updatedCompleted.length >= h.subItems.length
            : nextVal >= h.targetValue;
        return h.copyWith(
          completedSubItems: updatedCompleted,
          currentValueToday: nextVal,
          isCompletedToday: isDone,
        );
      }
      return h;
    }).toList();

    state = state.copyWith(habits: updatedHabits);

    if (targetHabit != null) {
      _recordHabitLog(
        habit: targetHabit!,
        isCompleted: isDone,
        recordedValue: nextVal,
        completedSubItems: updatedCompleted,
      );
    }
  }

  /// Tambah kebiasaan baru
  void addHabit(HabitEntity newHabit) {
    state = state.copyWith(
      habits: [...state.habits, newHabit],
    );
    _saveToStorage();
  }

  /// Perbarui kebiasaan yang ada (Edit Habit)
  void updateHabit(HabitEntity updatedHabit) {
    final updatedHabits = state.habits.map((h) {
      if (h.id == updatedHabit.id) {
        return updatedHabit;
      }
      return h;
    }).toList();

    state = state.copyWith(habits: updatedHabits);
    _saveToStorage();

    // Sinkronisasi alarm di ReminderScheduler
    if (updatedHabit.reminderAlarms.isNotEmpty) {
      ReminderScheduler.scheduleHabitAlarm(
        habitId: updatedHabit.id,
        habitTitle: updatedHabit.title,
        timeStr: updatedHabit.reminderAlarms.first,
      );
    } else {
      ReminderScheduler.cancelHabitAlarm(updatedHabit.id);
    }
  }

  /// Hapus kebiasaan (Delete Habit)
  void deleteHabit(int habitId) {
    // Batalkan alarm terkait
    ReminderScheduler.cancelHabitAlarm(habitId);

    // Hapus dari state habits
    final updatedHabits = state.habits.where((h) => h.id != habitId).toList();
    // Hapus riwayat log terkait
    final updatedLogs = state.logs.where((l) => l.habitId != habitId).toList();

    state = state.copyWith(
      habits: updatedHabits,
      logs: updatedLogs,
    );
    _saveToStorage();
  }

  /// Tambah log riwayat (digunakan untuk import/restore data/testing)
  void addLog(HabitLogEntity log) {
    state = state.copyWith(
      logs: [...state.logs, log],
    );
    _saveToStorage();
  }

  /// Tambah kategori kustom manual
  void addCustomCategory(CustomCategory cat) {
    if (!state.customCategories.any((c) => c.name.trim().toLowerCase() == cat.name.trim().toLowerCase())) {
      state = state.copyWith(
        customCategories: [...state.customCategories, cat],
      );
      _saveToStorage();
    }
  }

  /// Hapus kategori kustom
  void deleteCustomCategory(String name) {
    final updated = state.customCategories.where((c) => c.name.toLowerCase() != name.toLowerCase()).toList();
    state = state.copyWith(customCategories: updated);
    _saveToStorage();
  }
}

final habitControllerProvider =
    StateNotifierProvider<HabitNotifier, HabitListState>((ref) {
  return HabitNotifier();
});
