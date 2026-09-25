/// Entitas Log Penyelesaian Harian Kebiasaan (Mendukung Tampilan Tabel & Dataset)
class HabitLogEntity {
  final int id;
  final int habitId;
  final String habitTitle;
  final String categoryName;
  final String dateString; // 'YYYY-MM-DD'
  final bool isCompleted;
  final double recordedValue;
  final double targetValue;
  final String unit;
  final List<String> completedSubItems;
  final DateTime timestamp;
  final String? note;

  const HabitLogEntity({
    required this.id,
    required this.habitId,
    this.habitTitle = '',
    this.categoryName = '',
    required this.dateString,
    required this.isCompleted,
    this.recordedValue = 0.0,
    this.targetValue = 1.0,
    this.unit = '',
    this.completedSubItems = const [],
    required this.timestamp,
    this.note,
  });

  HabitLogEntity copyWith({
    int? id,
    int? habitId,
    String? habitTitle,
    String? categoryName,
    String? dateString,
    bool? isCompleted,
    double? recordedValue,
    double? targetValue,
    String? unit,
    List<String>? completedSubItems,
    DateTime? timestamp,
    String? note,
  }) {
    return HabitLogEntity(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      habitTitle: habitTitle ?? this.habitTitle,
      categoryName: categoryName ?? this.categoryName,
      dateString: dateString ?? this.dateString,
      isCompleted: isCompleted ?? this.isCompleted,
      recordedValue: recordedValue ?? this.recordedValue,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      completedSubItems: completedSubItems ?? this.completedSubItems,
      timestamp: timestamp ?? this.timestamp,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'habitId': habitId,
      'habitTitle': habitTitle,
      'categoryName': categoryName,
      'dateString': dateString,
      'isCompleted': isCompleted,
      'recordedValue': recordedValue,
      'targetValue': targetValue,
      'unit': unit,
      'completedSubItems': completedSubItems,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }

  factory HabitLogEntity.fromJson(Map<String, dynamic> json) {
    return HabitLogEntity(
      id: json['id'] as int? ?? 0,
      habitId: json['habitId'] as int,
      habitTitle: json['habitTitle'] as String? ?? '',
      categoryName: json['categoryName'] as String? ?? '',
      dateString: json['dateString'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      recordedValue: (json['recordedValue'] as num?)?.toDouble() ?? 0.0,
      targetValue: (json['targetValue'] as num?)?.toDouble() ?? 1.0,
      unit: json['unit'] as String? ?? '',
      completedSubItems: (json['completedSubItems'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      note: json['note'] as String?,
    );
  }
}
