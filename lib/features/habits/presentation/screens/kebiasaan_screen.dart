import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../domain/models/habit_category_enum.dart';
import '../../domain/models/habit_entity.dart';
import '../../domain/models/custom_category.dart';
import '../controllers/habit_controller.dart';
import '../widgets/habit_management_card.dart';
import 'habit_form_modal.dart';

/// Layar Tab 3: Kelola Kebiasaan (Habit Management)
class KebiasaanScreen extends ConsumerStatefulWidget {
  const KebiasaanScreen({super.key});

  @override
  ConsumerState<KebiasaanScreen> createState() => _KebiasaanScreenState();
}

class _KebiasaanScreenState extends ConsumerState<KebiasaanScreen> {
  String _selectedCategoryFilter = 'Semua';

  void _showAddCustomCategoryDialog() {
    final nameController = TextEditingController();
    String selectedEmoji = '⚡';
    int selectedColor = 0xFF144D42;

    final quickEmojis = ['⚡', '💰', '💼', '👨‍👩‍👦', '🎨', '🎓', '💤', '🍎', '🌿', '🎯', '⭐', '🚗'];
    final quickColors = [
      0xFF144D42, // Emerald
      0xFF1E40AF, // Ocean Blue
      0xFF6B21A8, // Royal Purple
      0xFFBE185D, // Rose Pink
      0xFFB45309, // Amber Gold
      0xFF0F766E, // Teal
      0xFFC2410C, // Coral Orange
      0xFF3730A3, // Indigo
    ];

    showDialog(
      context: context,
      builder: (dlgContext) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Text('🏷️', style: TextStyle(fontSize: 20)),
                SizedBox(width: 8),
                Text('Tambah Kategori Baru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nama Kategori', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Keuangan, Karier, Hobi...',
                      hintStyle: const TextStyle(fontSize: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Pilih Ikon Emoji', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: quickEmojis.map((emoji) {
                      final isSel = selectedEmoji == emoji;
                      return InkWell(
                        onTap: () => setDlgState(() => selectedEmoji = emoji),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSel ? Color(selectedColor).withOpacity(0.15) : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSel ? Color(selectedColor) : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Text(emoji, style: const TextStyle(fontSize: 18)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text('Pilih Warna Tema', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: quickColors.map((colorVal) {
                      final isSel = selectedColor == colorVal;
                      return InkWell(
                        onTap: () => setDlgState(() => selectedColor = colorVal),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Color(colorVal),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSel ? Colors.black : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: isSel ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dlgContext),
                child: const Text('Batal', style: TextStyle(color: HabitKuColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () {
                  final catName = nameController.text.trim();
                  if (catName.isEmpty) return;
                  final newCat = CustomCategory(
                    name: catName,
                    emoji: selectedEmoji,
                    colorValue: selectedColor,
                  );
                  ref.read(habitControllerProvider.notifier).addCustomCategory(newCat);
                  setState(() {
                    _selectedCategoryFilter = newCat.name;
                  });
                  Navigator.pop(dlgContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Kategori "$catName" berhasil ditambahkan! 🏷️'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: HabitKuColors.emeraldDark,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: HabitKuColors.emeraldDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Simpan Kategori', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openAddHabitModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HabitFormModal(
        onSave: (newHabit) {
          ref.read(habitControllerProvider.notifier).addHabit(newHabit);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Kebiasaan "${newHabit.title}" berhasil ditambahkan! 🌿'),
              backgroundColor: HabitKuColors.emeraldDark,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  void _openEditHabitModal(HabitEntity habit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HabitFormModal(
        habitToEdit: habit,
        onSave: (updatedHabit) {
          ref.read(habitControllerProvider.notifier).updateHabit(updatedHabit);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Kebiasaan "${updatedHabit.title}" berhasil diperbarui! ✨'),
              backgroundColor: HabitKuColors.emeraldDark,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  void _confirmDeleteHabit(HabitEntity habit) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 24),
            SizedBox(width: 8),
            Text('Hapus Kebiasaan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus kebiasaan "${habit.title}"?\nSemua progres dan riwayat log terkait kebiasaan ini akan dihapus.',
          style: const TextStyle(fontSize: 13, height: 1.4, color: HabitKuColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: HabitKuColors.textSecondary, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(habitControllerProvider.notifier).deleteHabit(habit.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Kebiasaan "${habit.title}" telah dihapus 🗑️'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showHabitDetail(HabitEntity habit) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24.0),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: HabitKuColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: habit.categoryIconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      habit.categoryEmoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.categoryDisplayName.toUpperCase(),
                        style: HabitKuTextStyles.categoryTag(habit.categoryAccent),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        habit.title,
                        style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (habit.description.isNotEmpty) ...[
              Text(
                habit.description,
                style: HabitKuTextStyles.body.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 12),
            ],
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: HabitKuColors.canvasBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HabitKuColors.borderLight),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _detailMetric('Streak Saat Ini', '🔥 ${habit.currentStreak} Hari'),
                  Container(width: 1, height: 28, color: HabitKuColors.borderLight),
                  _detailMetric('Waktu', habit.timeMeta.isNotEmpty ? habit.timeMeta : 'Setiap Hari'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openEditHabitModal(habit);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16, color: HabitKuColors.emeraldDark),
                    label: const Text('Edit', style: TextStyle(color: HabitKuColors.emeraldDark, fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: HabitKuColors.emeraldDark),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _confirmDeleteHabit(habit);
                    },
                    icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                    label: const Text('Hapus', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup', style: TextStyle(color: HabitKuColors.textSecondary, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailMetric(String label, String val) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: HabitKuColors.textSecondary)),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: HabitKuColors.textPrimary)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final habitState = ref.watch(habitControllerProvider);
    final allHabits = habitState.habits;

    final filteredHabits = _selectedCategoryFilter == 'Semua'
        ? allHabits
        : allHabits.where((h) {
            final sel = _selectedCategoryFilter.toLowerCase();
            return h.categoryDisplayName.toLowerCase() == sel ||
                   h.category.displayName.toLowerCase() == sel;
          }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kelola Kebiasaan 🌿',
                    style: HabitKuTextStyles.greeting.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${allHabits.length} habit aktif dalam rutinitas harianmu',
                    style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                  ),
                ],
              ),
              InkWell(
                onTap: _openAddHabitModal,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: HabitKuColors.emeraldDark,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Horizontal Filter Chips Dinamis
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Semua (${allHabits.length})', 'Semua'),
                const SizedBox(width: 8),
                ...HabitCategory.values.map((cat) {
                  final count = allHabits.where((h) => h.customCategoryName.isEmpty && h.category == cat).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: _buildFilterChip(
                      '${cat.emoji} ${cat.displayName}${count > 0 ? " ($count)" : ""}',
                      cat.displayName,
                    ),
                  );
                }),
                ...habitState.customCategories.map((customCat) {
                  final count = allHabits.where((h) => h.customCategoryName.toLowerCase() == customCat.name.toLowerCase()).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: _buildFilterChip(
                      '${customCat.emoji} ${customCat.name.toUpperCase()}${count > 0 ? " ($count)" : ""}',
                      customCat.name,
                    ),
                  );
                }),
                InkWell(
                  onTap: _showAddCustomCategoryDialog,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: HabitKuColors.spiritualIconBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: HabitKuColors.emeraldDark, width: 1.0),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 14, color: HabitKuColors.emeraldDark),
                        SizedBox(width: 4),
                        Text(
                          'Kategori Baru',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: HabitKuColors.emeraldDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Habit Cards List
          if (filteredHabits.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36.0, horizontal: 20.0),
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: HabitKuColors.borderLight),
              ),
              child: Column(
                children: [
                  const Text('🌿', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 10),
                  Text(
                    allHabits.isEmpty
                        ? 'Belum Ada Kebiasaan'
                        : 'Tidak ada kebiasaan di kategori ini',
                    style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    allHabits.isEmpty
                        ? 'Kustomisasikan kebiasaan sesuai rutinitas pribadimu.\nTekan tombol di bawah untuk menambahkan.'
                        : 'Coba pilih kategori lain atau tambahkan kebiasaan baru.',
                    textAlign: TextAlign.center,
                    style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                  ),
                ],
              ),
            )
          else
            ...filteredHabits.map((habit) {
              return HabitManagementCard(
                habit: habit,
                onTap: () => _showHabitDetail(habit),
                onEdit: () => _openEditHabitModal(habit),
                onDelete: () => _confirmDeleteHabit(habit),
              );
            }),

          const SizedBox(height: 16),

          // Bottom Action Button "+ Tambah Kebiasaan Baru"
          Center(
            child: ElevatedButton.icon(
              onPressed: _openAddHabitModal,
              style: ElevatedButton.styleFrom(
                backgroundColor: HabitKuColors.emeraldDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                elevation: 2,
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Tambah Kebiasaan Baru',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 80), // Extra bottom padding for Bottom Navigation Bar
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final isSelected = _selectedCategoryFilter == key;
    return InkWell(
      onTap: () => setState(() => _selectedCategoryFilter = key),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? HabitKuColors.emeraldDark : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? HabitKuColors.emeraldDark : HabitKuColors.borderLight,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : HabitKuColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
