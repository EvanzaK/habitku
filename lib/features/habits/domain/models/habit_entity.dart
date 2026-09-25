import 'package:flutter/material.dart';
import 'habit_type_enum.dart';
import 'habit_category_enum.dart';

/// Entitas Utama Kebiasaan (Domain Layer)
class HabitEntity {
  final int id;
  final String title;
  final String description;
  final HabitType type;
  final HabitCategory category;
  final String customCategoryName; // Nama kategori manual jika diatur pengguna
  final String customCategoryEmoji; // Emoji manual
  final int? customCategoryColor; // Nilai warna int (0xFF...)

  // Helper getters untuk kategori dinamis (bawaan maupun custom)
  String get categoryDisplayName =>
      customCategoryName.isNotEmpty ? customCategoryName : category.displayName;

  String get categoryEmoji =>
      customCategoryEmoji.isNotEmpty ? customCategoryEmoji : category.emoji;

  Color get categoryAccent =>
      customCategoryColor != null ? Color(customCategoryColor!) : category.accent;

  Color get categoryCardBg =>
      customCategoryColor != null ? Color(customCategoryColor!).withOpacity(0.08) : category.cardBg;

  Color get categoryBorder =>
      customCategoryColor != null ? Color(customCategoryColor!).withOpacity(0.25) : category.border;

  Color get categoryIconBg =>
      customCategoryColor != null ? Color(customCategoryColor!).withOpacity(0.14) : category.iconBg;
  
  // Nilai Target Numerik / Timer
  final double targetValue;
  final String unit;
  final double stepIncrement;
  final List<String> subItems; // Rincian sesi/tahapan (hanya untuk tipe target numerik)
  final List<String> completedSubItems; // Sesi yang sudah tuntas hari ini

  // Jadwal
  final List<int> scheduledDaysOfWeek; // 1=Senin ... 7=Minggu
  final String timeOfDay; // 'morning', 'afternoon', 'evening'
  final String timeMeta; // e.g. "15 menit • ☀️ Pagi"
  final List<String> reminderAlarms;

  // Statistik & Status
  final int currentStreak;
  final int bestStreak;
  final bool isCompletedToday;
  final double currentValueToday;
  final bool isArchived;
  final DateTime createdAt;

  const HabitEntity({
    required this.id,
    required this.title,
    this.description = '',
    required this.type,
    required this.category,
    this.customCategoryName = '',
    this.customCategoryEmoji = '',
    this.customCategoryColor,
    this.targetValue = 1.0,
    this.unit = '',
    this.stepIncrement = 1.0,
    this.subItems = const [],
    this.completedSubItems = const [],
    this.scheduledDaysOfWeek = const [1, 2, 3, 4, 5, 6, 7],
    this.timeOfDay = 'morning',
    this.timeMeta = '',
    this.reminderAlarms = const [],
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.isCompletedToday = false,
    this.currentValueToday = 0.0,
    this.isArchived = false,
    required this.createdAt,
  });

  HabitEntity copyWith({
    int? id,
    String? title,
    String? description,
    HabitType? type,
    HabitCategory? category,
    String? customCategoryName,
    String? customCategoryEmoji,
    int? customCategoryColor,
    double? targetValue,
    String? unit,
    double? stepIncrement,
    List<String>? subItems,
    List<String>? completedSubItems,
    List<int>? scheduledDaysOfWeek,
    String? timeOfDay,
    String? timeMeta,
    List<String>? reminderAlarms,
    int? currentStreak,
    int? bestStreak,
    bool? isCompletedToday,
    double? currentValueToday,
    bool? isArchived,
    DateTime? createdAt,
  }) {
    return HabitEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      category: category ?? this.category,
      customCategoryName: customCategoryName ?? this.customCategoryName,
      customCategoryEmoji: customCategoryEmoji ?? this.customCategoryEmoji,
      customCategoryColor: customCategoryColor ?? this.customCategoryColor,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      stepIncrement: stepIncrement ?? this.stepIncrement,
      subItems: subItems ?? this.subItems,
      completedSubItems: completedSubItems ?? this.completedSubItems,
      scheduledDaysOfWeek: scheduledDaysOfWeek ?? this.scheduledDaysOfWeek,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      timeMeta: timeMeta ?? this.timeMeta,
      reminderAlarms: reminderAlarms ?? this.reminderAlarms,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
      currentValueToday: currentValueToday ?? this.currentValueToday,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'category': category.name,
      'customCategoryName': customCategoryName,
      'customCategoryEmoji': customCategoryEmoji,
      'customCategoryColor': customCategoryColor,
      'targetValue': targetValue,
      'unit': unit,
      'stepIncrement': stepIncrement,
      'subItems': subItems,
      'completedSubItems': completedSubItems,
      'currentValueToday': currentValueToday,
      'isCompletedToday': isCompletedToday,
      'scheduledDaysOfWeek': scheduledDaysOfWeek,
      'timeOfDay': timeOfDay,
      'timeMeta': timeMeta,
      'reminderAlarms': reminderAlarms,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'isArchived': isArchived,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory HabitEntity.fromJson(Map<String, dynamic> json) {
    return HabitEntity(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      type: HabitType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => HabitType.checklist,
      ),
      category: HabitCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => HabitCategory.spiritual,
      ),
      customCategoryName: json['customCategoryName'] as String? ?? '',
      customCategoryEmoji: json['customCategoryEmoji'] as String? ?? '',
      customCategoryColor: json['customCategoryColor'] as int?,
      targetValue: (json['targetValue'] as num?)?.toDouble() ?? 1.0,
      unit: json['unit'] as String? ?? '',
      stepIncrement: (json['stepIncrement'] as num?)?.toDouble() ?? 1.0,
      subItems: (json['subItems'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      completedSubItems: (json['completedSubItems'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      scheduledDaysOfWeek: (json['scheduledDaysOfWeek'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [1, 2, 3, 4, 5, 6, 7],
      timeOfDay: json['timeOfDay'] as String? ?? 'morning',
      timeMeta: json['timeMeta'] as String? ?? '',
      reminderAlarms: (json['reminderAlarms'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      isCompletedToday: json['isCompletedToday'] as bool? ?? false,
      currentValueToday: (json['currentValueToday'] as num?)?.toDouble() ?? 0.0,
      isArchived: json['isArchived'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
