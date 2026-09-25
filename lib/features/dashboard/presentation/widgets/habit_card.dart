import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../../habits/domain/models/habit_entity.dart';
import '../../../habits/domain/models/habit_type_enum.dart';

/// Kartu Ritual Harian HabitKu dengan Trio Warna Pastel Kategori & Kategori Dinamis
class HabitCard extends StatelessWidget {
  final HabitEntity habit;
  final VoidCallback onToggle;
  final void Function(double delta)? onStepperChanged;
  final void Function(String subItem)? onSubItemToggle;
  final VoidCallback? onTimerTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onToggle,
    this.onStepperChanged,
    this.onSubItemToggle,
    this.onTimerTap,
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
    final isNumericNoSubItems =
        habit.type == HabitType.numeric && habit.subItems.isEmpty;
    final hasOverTarget = habit.type == HabitType.numeric &&
        habit.currentValueToday > habit.targetValue;
    final displayMeta = _displayTimeMeta;

    final cardBg = habit.categoryCardBg;
    final borderCol = habit.isCompletedToday
        ? HabitKuColors.checkGreen.withOpacity(0.5)
        : habit.categoryBorder;
    final iconBg = habit.categoryIconBg;
    final emoji = habit.categoryEmoji;
    final accent = habit.categoryAccent;
    final displayName = habit.categoryDisplayName;

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: borderCol,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: HabitKuColors.emeraldDark.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ikon Lingkaran Pastel (44x44 dp)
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

              // Konten Tengah
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bar Tag Kategori & Meta Sesi
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Text(
                          displayName,
                          style: HabitKuTextStyles.categoryTag(accent),
                        ),
                        if (displayMeta.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              displayMeta,
                              style: TextStyle(
                                fontSize: 9.5,
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (hasOverTarget)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: HabitKuColors.emeraldDark,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '+${(habit.currentValueToday - habit.targetValue).toInt()} ${habit.unit} ekstra',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),

                    // Judul Habit (Lebar penuh, tanpa pemotongan canggung)
                    Text(
                      habit.title,
                      style: HabitKuTextStyles.habitTitle.copyWith(
                        fontSize: 15,
                        decoration: habit.isCompletedToday
                            ? TextDecoration.none
                            : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Subtitle / Deskripsi
                    if (habit.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        habit.description,
                        style: HabitKuTextStyles.body.copyWith(
                          color: HabitKuColors.textSecondary,
                          fontSize: 11.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Sisi Kanan: Menu Opsi (Edit / Hapus) & Tombol Aksi
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEdit != null || onDelete != null)
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        size: 19,
                        color: HabitKuColors.textSecondary,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      splashRadius: 16,
                      tooltip: 'Opsi Kebiasaan',
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      onSelected: (val) {
                        if (val == 'edit') onEdit?.call();
                        if (val == 'delete') onDelete?.call();
                      },
                      itemBuilder: (context) => [
                        if (onEdit != null)
                          const PopupMenuItem(
                            value: 'edit',
                            height: 38,
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined,
                                    size: 16, color: HabitKuColors.emeraldDark),
                                SizedBox(width: 8),
                                Text('Edit Kebiasaan',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        if (onDelete != null)
                          const PopupMenuItem(
                            value: 'delete',
                            height: 38,
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded,
                                    size: 16, color: Colors.redAccent),
                                SizedBox(width: 8),
                                Text('Hapus Kebiasaan',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.redAccent)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 4),
                  _buildActionButton(isNumericNoSubItems),
                ],
              ),
            ],
          ),

          // Progress Bar untuk Tipe Numerik
          if (habit.type == HabitType.numeric) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: habit.targetValue > 0
                          ? (habit.currentValueToday / habit.targetValue)
                              .clamp(0.0, 1.0)
                          : 0.0,
                      backgroundColor: Colors.black.withOpacity(0.06),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        habit.isCompletedToday
                            ? HabitKuColors.checkGreen
                            : HabitKuColors.emeraldDark,
                      ),
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${habit.currentValueToday.toInt()} / ${habit.targetValue.toInt()} ${habit.unit}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: habit.isCompletedToday
                        ? HabitKuColors.checkGreen
                        : HabitKuColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],

          // Sesi Rincian (Sub-Items) e.g. Salat 5 Waktu / Waktu Makan (Hanya untuk tipe target numerik)
          if (habit.type == HabitType.numeric && habit.subItems.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: habit.subItems.map((item) {
                final isDone = habit.completedSubItems.contains(item);
                return InkWell(
                  onTap: () => onSubItemToggle?.call(item),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDone
                          ? HabitKuColors.emeraldDark.withOpacity(0.12)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDone
                            ? HabitKuColors.emeraldDark
                            : HabitKuColors.borderLight,
                        width: isDone ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isDone
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 13,
                          color: isDone
                              ? HabitKuColors.emeraldDark
                              : HabitKuColors.textSecondary,
                        ),
                        const SizedBox(width: 4.5),
                        Text(
                          item,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isDone ? FontWeight.w700 : FontWeight.w500,
                            color: isDone
                                ? HabitKuColors.emeraldDark
                                : HabitKuColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton(bool isNumericNoSubItems) {
    // Tipe Quick Timer (e.g. Jeda Santai Sore)
    if (habit.type == HabitType.timer && habit.targetValue <= 5) {
      return InkWell(
        onTap: onTimerTap ?? onToggle,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: HabitKuColors.emeraldDark,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⏱️', style: TextStyle(fontSize: 10)),
              const SizedBox(width: 4),
              Text(
                '${habit.targetValue.toInt()} mnt',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Tipe Numerik Mandiri Tanpa Sub-Items (Stepper Cepat [-] [val] [+])
    if (isNumericNoSubItems) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: habit.isCompletedToday
                ? HabitKuColors.checkGreen
                : HabitKuColors.borderLight,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => onStepperChanged?.call(-1.0),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Icon(
                  Icons.remove_rounded,
                  size: 15,
                  color: habit.currentValueToday > 0
                      ? HabitKuColors.textPrimary
                      : HabitKuColors.textSecondary.withOpacity(0.4),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '${habit.currentValueToday.toInt()}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: habit.isCompletedToday
                      ? HabitKuColors.checkGreen
                      : HabitKuColors.textPrimary,
                ),
              ),
            ),
            InkWell(
              onTap: () => onStepperChanged?.call(1.0),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(3.0),
                decoration: BoxDecoration(
                  color: habit.isCompletedToday
                      ? HabitKuColors.checkGreen
                      : HabitKuColors.emeraldDark,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Tombol Status Eksplisit Tipe Checklist (Ya / Tidak)
    if (habit.type == HabitType.checklist) {
      final isDone = habit.isCompletedToday;
      return InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
          decoration: BoxDecoration(
            color: isDone ? HabitKuColors.checkGreen : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDone ? HabitKuColors.checkGreen : HabitKuColors.borderLight,
              width: 1.2,
            ),
            boxShadow: isDone
                ? [
                    BoxShadow(
                      color: HabitKuColors.checkGreen.withOpacity(0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 14,
                color: isDone ? Colors.white : HabitKuColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                isDone ? 'Ya' : 'Tidak',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDone ? Colors.white : HabitKuColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Default Checklist / Sub-Items Indicator
    if (habit.isCompletedToday) {
      return GestureDetector(
        onTap: onToggle,
        child: Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: HabitKuColors.checkGreen,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 17,
            ),
          ),
        ),
      );
    } else {
      return GestureDetector(
        onTap: onToggle,
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFD1D5DB),
              width: 2.0,
            ),
          ),
          child: (habit.type == HabitType.numeric && habit.subItems.isNotEmpty)
              ? Center(
                  child: Text(
                    '${habit.completedSubItems.length}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: HabitKuColors.textSecondary,
                    ),
                  ),
                )
              : null,
        ),
      );
    }
  }
}
