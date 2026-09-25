/// Entitas Catatan & Refleksi Harian (Jurnal)
class JournalEntryEntity {
  final int id;
  final String dateString; // 'YYYY-MM-DD'
  final String title;
  final String content;
  final String tag; // "REFLEKSI PAGI", "INSIGHT BUKU"
  final int? linkedHabitId;
  final String? linkedHabitTitle;
  final DateTime createdAt;

  const JournalEntryEntity({
    required this.id,
    required this.dateString,
    required this.title,
    required this.content,
    required this.tag,
    this.linkedHabitId,
    this.linkedHabitTitle,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateString': dateString,
      'title': title,
      'content': content,
      'tag': tag,
      'linkedHabitId': linkedHabitId,
      'linkedHabitTitle': linkedHabitTitle,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory JournalEntryEntity.fromJson(Map<String, dynamic> json) {
    return JournalEntryEntity(
      id: json['id'] as int? ?? 0,
      dateString: json['dateString'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      tag: json['tag'] as String? ?? 'REFLEKSI',
      linkedHabitId: json['linkedHabitId'] as int?,
      linkedHabitTitle: json['linkedHabitTitle'] as String?,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
