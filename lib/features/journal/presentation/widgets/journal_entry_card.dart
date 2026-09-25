import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../domain/models/journal_entry_entity.dart';

/// Kartu Entri Jurnal / Catatan Refleksi
class JournalEntryCard extends StatelessWidget {
  final JournalEntryEntity entry;
  final VoidCallback? onTap;

  const JournalEntryCard({
    super.key,
    required this.entry,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Determine color theme based on tag
    final isRose = entry.tag.toUpperCase().contains('BUKU') ||
        entry.tag.toUpperCase().contains('LITERASI');

    final cardBg = isRose ? const Color(0xFFFFF8F8) : const Color(0xFFFBF9FE);
    final borderCol = isRose ? const Color(0xFFFECDD3) : const Color(0xFFDDD6FE);
    final tagBg = isRose ? const Color(0xFFFFE4E6) : const Color(0xFFEDE9FE);
    final tagText = isRose ? const Color(0xFFE11D48) : const Color(0xFF7C3AED);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: borderCol, width: 1.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x05000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Tag & Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: tagBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    entry.tag.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: tagText,
                    ),
                  ),
                ),
                Text(
                  _formatDate(),
                  style: HabitKuTextStyles.meta.copyWith(
                    fontSize: 10,
                    color: HabitKuColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Title
            Text(
              entry.title,
              style: HabitKuTextStyles.habitTitle.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 4),

            // Content
            Text(
              entry.content,
              style: HabitKuTextStyles.body.copyWith(
                fontSize: 11.5,
                color: HabitKuColors.textSecondary,
                height: 1.4,
              ),
            ),

            // Linked habit chip
            if (entry.linkedHabitTitle != null &&
                entry.linkedHabitTitle!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1F2E6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check,
                      size: 11,
                      color: HabitKuColors.emeraldDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      entry.linkedHabitTitle!,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: HabitKuColors.emeraldDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate() {
    final now = DateTime.now();
    final isToday = entry.createdAt.year == now.year &&
        entry.createdAt.month == now.month &&
        entry.createdAt.day == now.day;
    final hour = entry.createdAt.hour.toString().padLeft(2, '0');
    final min = entry.createdAt.minute.toString().padLeft(2, '0');

    if (isToday) {
      return 'Hari Ini • $hour:$min WIB';
    }
    return 'Kemarin • $hour:$min WIB';
  }
}
