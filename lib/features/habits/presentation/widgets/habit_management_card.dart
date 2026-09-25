import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../domain/models/habit_entity.dart';
import '../../domain/models/habit_type_enum.dart';

/// Kartu Manajemen Kebiasaan (Layar Kebiasaan)
class HabitManagementCard extends StatelessWidget {
  final HabitEntity habit;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const HabitManagementCard({
    super.key,
    required this.habit,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  String get _displayTimeMeta {
    if (habit.type == HabitType.numeric && habit.subItems.isNotEmpty) {
      return '${habit.subItems.length} Sesi';
    }
    if (habit.type == HabitType.checklist) {
      return 'Checklist (Ya/Tidak)';
    }
    return habit.timeMeta;
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = habit.categoryCardBg;
    final borderCol = habit.categoryBorder;
    final iconBg = habit.categoryIconBg;
    final emoji = habit.categoryEmoji;
    final accent = habit.categoryAccent;
    final displayMeta = _displayTimeMeta;

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: borderCol, width: 1.0),
      ),
      child: Row(
        children: [
          // Icon Circle
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _buildTypeSubtitle(),
                  style: HabitKuTextStyles.categoryTag(accent),
                ),
                const SizedBox(height: 2),
                Text(
                  habit.title,
                  style: HabitKuTextStyles.habitTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      habit.type == HabitType.breakHabit
                          ? '🛡️ ${habit.currentStreak} Hari Bersih'
                          : '🔥 ${habit.currentStreak} Hari Streak',
                      style: HabitKuTextStyles.meta.copyWith(
                        fontSize: 10,
                        color: habit.type == HabitType.breakHabit
                            ? HabitKuColors.emeraldDark
                            : const Color(0xFFB45309),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (displayMeta.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        '•  $displayMeta',
                        style: HabitKuTextStyles.meta.copyWith(
                          fontSize: 9.5,
                          color: HabitKuColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Action Buttons (Edit, Hapus, Detail Arrow)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onEdit != null)
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: HabitKuColors.emeraldDark,
                    size: 18,
                  ),
                  tooltip: 'Edit Kebiasaan',
                  splashRadius: 18,
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                ),
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 18,
                  ),
                  tooltip: 'Hapus Kebiasaan',
                  splashRadius: 18,
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                ),
              ],
              const SizedBox(width: 4),
              IconButton(
                onPressed: onTap,
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  color: HabitKuColors.textSecondary,
                  size: 18,
                ),
                tooltip: 'Detail Kebiasaan',
                splashRadius: 18,
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _buildTypeSubtitle() {
    switch (habit.type) {
      case HabitType.checklist:
        return 'CHECKLIST (YA/TIDAK) • SETIAP HARI';
      case HabitType.numeric:
        return 'NUMERIK • TARGET ${habit.targetValue.toInt()} ${habit.unit.toUpperCase()}';
      case HabitType.timer:
        return 'DURASI • ${habit.targetValue.toInt()} MENIT';
      case HabitType.breakHabit:
        return 'BREAK HABIT • PEMBERSIHAN';
    }
  }
}
