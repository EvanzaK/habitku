import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../domain/models/habit_entity.dart';
import '../../domain/models/habit_type_enum.dart';
import '../../domain/models/habit_category_enum.dart';
import '../../domain/models/custom_category.dart';
import '../controllers/habit_controller.dart';

/// Modal Bottom Sheet Form Tambah / Edit Kebiasaan Baru
class HabitFormModal extends ConsumerStatefulWidget {
  final HabitEntity? habitToEdit;
  final ValueChanged<HabitEntity> onSave;

  const HabitFormModal({
    super.key,
    this.habitToEdit,
    required this.onSave,
  });

  @override
  ConsumerState<HabitFormModal> createState() => _HabitFormModalState();
}

class _HabitFormModalState extends ConsumerState<HabitFormModal> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _targetController = TextEditingController(text: '3');
  final _unitController = TextEditingController(text: 'kali');
  final _newSubItemController = TextEditingController();

  HabitType _selectedType = HabitType.checklist;
  HabitCategory _selectedCategory = HabitCategory.spiritual;
  String _customCategoryName = '';
  String _customCategoryEmoji = '';
  int? _customCategoryColor;
  String _selectedTimeOfDay = 'morning';

  bool _hasSubItems = false;
  List<String> _subItems = [];

  // Pengaturan Notifikasi Alarm, Ringtone & Getar
  bool _enableAlarm = true;
  TimeOfDay _selectedAlarmTime = const TimeOfDay(hour: 7, minute: 0);
  bool _enableSound = true;
  bool _enableVibrate = true;

  @override
  void initState() {
    super.initState();
    if (widget.habitToEdit != null) {
      final h = widget.habitToEdit!;
      _titleController.text = h.title;
      _descController.text = h.description;
      _targetController.text = h.targetValue.toInt().toString();
      _unitController.text = h.unit;
      _selectedType = h.type;
      _selectedCategory = h.category;
      _customCategoryName = h.customCategoryName;
      _customCategoryEmoji = h.customCategoryEmoji;
      _customCategoryColor = h.customCategoryColor;
      _selectedTimeOfDay = h.timeOfDay;
      _hasSubItems = (h.type == HabitType.numeric) && h.subItems.isNotEmpty;
      _subItems = (h.type == HabitType.numeric) ? List.from(h.subItems) : [];
      _enableAlarm = h.reminderAlarms.isNotEmpty;
      if (h.reminderAlarms.isNotEmpty) {
        final parts = h.reminderAlarms.first.split(':');
        if (parts.length == 2) {
          _selectedAlarmTime = TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 7,
            minute: int.tryParse(parts[1]) ?? 0,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    _newSubItemController.dispose();
    super.dispose();
  }

  void _applyPreset({
    required String title,
    required String desc,
    required HabitCategory category,
    required HabitType type,
    required double target,
    required String unit,
    required List<String> subItems,
  }) {
    setState(() {
      _titleController.text = title;
      _descController.text = desc;
      _selectedCategory = category;
      _customCategoryName = '';
      _customCategoryEmoji = '';
      _customCategoryColor = null;
      _selectedType = type;
      _targetController.text = target.toInt().toString();
      _unitController.text = unit;
      _hasSubItems = (type == HabitType.numeric) && subItems.isNotEmpty;
      _subItems = (type == HabitType.numeric) ? List.from(subItems) : [];
    });
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama kebiasaan wajib diisi')),
      );
      return;
    }

    final isNumeric = _selectedType == HabitType.numeric;
    final activeSubItems = (isNumeric && _hasSubItems) ? _subItems : <String>[];
    final targetVal = isNumeric ? (double.tryParse(_targetController.text) ?? 1.0) : 1.0;

    String computedMeta = '';
    if (isNumeric && activeSubItems.isNotEmpty) {
      computedMeta = '${activeSubItems.length} Sesi';
    } else if (isNumeric) {
      computedMeta = 'Target ${targetVal.toInt()} ${_unitController.text.trim()} / hari';
    } else if (_selectedType == HabitType.timer) {
      final timerVal = double.tryParse(_targetController.text) ?? 15.0;
      computedMeta = '${timerVal.toInt()} menit';
    } else if (_selectedType == HabitType.breakHabit) {
      computedMeta = 'Break Bad Habit';
    } else {
      computedMeta = 'Checklist (Ya/Tidak)';
    }

    final timeStr =
        '${_selectedAlarmTime.hour.toString().padLeft(2, '0')}:${_selectedAlarmTime.minute.toString().padLeft(2, '0')}';

    final isEditing = widget.habitToEdit != null;
    final savedHabit = HabitEntity(
      id: isEditing ? widget.habitToEdit!.id : DateTime.now().millisecondsSinceEpoch,
      title: title,
      description: _descController.text.trim(),
      type: _selectedType,
      category: _selectedCategory,
      customCategoryName: _customCategoryName,
      customCategoryEmoji: _customCategoryEmoji,
      customCategoryColor: _customCategoryColor,
      targetValue: (isNumeric && _hasSubItems) ? activeSubItems.length.toDouble() : targetVal,
      unit: _selectedType == HabitType.checklist ? 'checklist' : _unitController.text.trim(),
      subItems: activeSubItems,
      completedSubItems: isEditing && isNumeric ? widget.habitToEdit!.completedSubItems : const [],
      currentValueToday: isEditing ? widget.habitToEdit!.currentValueToday : 0.0,
      isCompletedToday: isEditing ? widget.habitToEdit!.isCompletedToday : false,
      currentStreak: isEditing ? widget.habitToEdit!.currentStreak : 0,
      bestStreak: isEditing ? widget.habitToEdit!.bestStreak : 0,
      timeOfDay: _selectedTimeOfDay,
      timeMeta: computedMeta,
      reminderAlarms: _enableAlarm ? [timeStr] : const [],
      createdAt: isEditing ? widget.habitToEdit!.createdAt : DateTime.now(),
    );

    // Jadwalkan notifikasi alarm dengan ringtone & getar jika diaktifkan
    if (_enableAlarm) {
      ReminderScheduler.scheduleHabitAlarm(
        habitId: savedHabit.id,
        habitTitle: title,
        timeStr: timeStr,
        sound: _enableSound,
        vibrate: _enableVibrate,
      );
    } else {
      ReminderScheduler.cancelHabitAlarm(savedHabit.id);
    }

    widget.onSave(savedHabit);
    Navigator.pop(context);
  }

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
                    _customCategoryName = newCat.name;
                    _customCategoryEmoji = newCat.emoji;
                    _customCategoryColor = newCat.colorValue;
                  });
                  Navigator.pop(dlgContext);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: HabitKuColors.emeraldDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Simpan & Pilih', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNumeric = _selectedType == HabitType.numeric;
    final habitState = ref.watch(habitControllerProvider);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Handle & Title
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
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.habitToEdit != null
                          ? 'Edit Kebiasaan ✏️'
                          : 'Tambah Kebiasaan Detail 🌿',
                      style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.habitToEdit != null
                          ? 'Perbarui rincian, target, dan pengingat kebiasaan'
                          : 'Catat berapa kali atau rincian sesi dalam sehari',
                      style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Pilihan Template Frekuensi Cepat
            Text(
              'CONTOH TARGET CEPAT',
              style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildPresetChip(
                    label: '🍽️ Pola Makan (3x)',
                    onTap: () => _applyPreset(
                      title: 'Pola Makan Sehat',
                      desc: 'Sarapan, makan siang, & makan malam teratur',
                      category: HabitCategory.relaxation,
                      type: HabitType.numeric,
                      target: 3,
                      unit: 'kali',
                      subItems: ['Sarapan', 'Makan Siang', 'Makan Malam'],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildPresetChip(
                    label: '🕌 Salat 5 Waktu',
                    onTap: () => _applyPreset(
                      title: 'Salat 5 Waktu',
                      desc: 'Menjaga kewajiban salat tepat waktu',
                      category: HabitCategory.spiritual,
                      type: HabitType.numeric,
                      target: 5,
                      unit: 'waktu',
                      subItems: ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildPresetChip(
                    label: '💧 Minum Air (8 Gelas)',
                    onTap: () => _applyPreset(
                      title: 'Minum Air Putih',
                      desc: 'Hidrasi cukup sepanjang hari',
                      category: HabitCategory.hydration,
                      type: HabitType.numeric,
                      target: 8,
                      unit: 'gelas',
                      subItems: [],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildPresetChip(
                    label: '🏃 Olahraga (30 Menit)',
                    onTap: () => _applyPreset(
                      title: 'Gerak Aktif Harian',
                      desc: 'Jalan santai / lari / peregangan',
                      category: HabitCategory.fitness,
                      type: HabitType.timer,
                      target: 30,
                      unit: 'menit',
                      subItems: [],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Nama Habit
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Nama Kebiasaan',
                hintText: 'Contoh: Pola Makan, Salat 5 Waktu, Minum Air',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 10),

            // Deskripsi / Niat
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: 'Deskripsi Singkat / Catatan',
                hintText: 'Contoh: Catat berapa kali makan dalam sehari',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 14),

            // Tipe Habit Selector
            Text('Tipe Kebiasaan', style: HabitKuTextStyles.meta.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HabitType.values.map((t) {
                final isSelected = t == _selectedType;
                return ChoiceChip(
                  label: Text(
                    t == HabitType.numeric
                        ? 'Target Berapa Kali (Numerik)'
                        : t.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? HabitKuColors.emeraldDark : HabitKuColors.textSecondary,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: HabitKuColors.spiritualIconBg,
                  backgroundColor: HabitKuColors.canvasBg,
                  side: BorderSide(
                    color: isSelected ? HabitKuColors.emeraldDark : HabitKuColors.borderLight,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedType = t;
                      if (t != HabitType.numeric) {
                        _hasSubItems = false;
                        _subItems = [];
                      }
                    });
                  },
                );
              }).toList(),
            ),
            if (_selectedType == HabitType.checklist) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: HabitKuColors.spiritualCardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: HabitKuColors.spiritualBorder),
                ),
                child: Row(
                  children: [
                    const Text('📋', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TIPE CHECKLIST (YA / TIDAK)',
                            style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Status harian ditandai Ya (selesai) atau Tidak (belum), tanpa rincian sesi.',
                            style: HabitKuTextStyles.body.copyWith(fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),

            // Bagian Pengaturan Target Frekuensi (Jika Numeric)
            if (isNumeric) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: HabitKuColors.spiritualCardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: HabitKuColors.spiritualBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🎯', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(
                          'PENGATURAN TARGET BERAPA KALI SEHARI',
                          style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Target Stepper & Satuan
                    Row(
                      children: [
                        // Stepper Tombol
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: HabitKuColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 18),
                                onPressed: () {
                                  final current = int.tryParse(_targetController.text) ?? 1;
                                  if (current > 1) {
                                    setState(() {
                                      _targetController.text = (current - 1).toString();
                                    });
                                  }
                                },
                              ),
                              SizedBox(
                                width: 44,
                                child: TextField(
                                  controller: _targetController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, size: 18),
                                onPressed: () {
                                  final current = int.tryParse(_targetController.text) ?? 1;
                                  setState(() {
                                    _targetController.text = (current + 1).toString();
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Input Satuan
                        Expanded(
                          child: TextField(
                            controller: _unitController,
                            decoration: InputDecoration(
                              labelText: 'Satuan Target',
                              hintText: 'kali, gelas, waktu, porsi...',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: HabitKuColors.borderLight),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Quick unit chips
                    Wrap(
                      spacing: 6,
                      children: ['kali', 'waktu', 'gelas', 'porsi', 'halaman'].map((u) {
                        return ActionChip(
                          label: Text(u, style: const TextStyle(fontSize: 10)),
                          backgroundColor: _unitController.text == u ? HabitKuColors.emeraldDark : Colors.white,
                          labelStyle: TextStyle(
                            color: _unitController.text == u ? Colors.white : HabitKuColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          onPressed: () {
                            setState(() {
                              _unitController.text = u;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),

                    // Toggle Rincian Sesi Khusus
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rincian Sesi Spesifik',
                                style: HabitKuTextStyles.meta.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Centang per sesi (misal: Subuh, Dzuhur... atau Sarapan, Siang...)',
                                style: HabitKuTextStyles.body.copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _hasSubItems,
                          activeColor: HabitKuColors.emeraldDark,
                          onChanged: (val) {
                            setState(() {
                              _hasSubItems = val;
                              if (val && _subItems.isEmpty) {
                                _subItems = ['Sesi 1', 'Sesi 2', 'Sesi 3'];
                              }
                            });
                          },
                        ),
                      ],
                    ),

                    // Sesi chips list
                    if (_hasSubItems) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _subItems.map((item) {
                          return Chip(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: HabitKuColors.emeraldDark, width: 0.8),
                            label: Text(
                              item,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: HabitKuColors.emeraldDark),
                            ),
                            deleteIcon: const Icon(Icons.close, size: 14),
                            onDeleted: () {
                              setState(() {
                                _subItems.remove(item);
                                _targetController.text = _subItems.length.toString();
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _newSubItemController,
                              decoration: InputDecoration(
                                hintText: 'Tambah sesi (misal: Camilan, Tahajud...)',
                                hintStyle: const TextStyle(fontSize: 11),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              final text = _newSubItemController.text.trim();
                              if (text.isNotEmpty) {
                                setState(() {
                                  _subItems.add(text);
                                  _targetController.text = _subItems.length.toString();
                                  _newSubItemController.clear();
                                });
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: HabitKuColors.emeraldDark,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                            child: const Text('Tambah', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Kategori Selector
            Text('Kategori', style: HabitKuTextStyles.meta.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...HabitCategory.values.map((cat) {
                  final isSelected = _customCategoryName.isEmpty && cat == _selectedCategory;
                  return ChoiceChip(
                    avatar: Text(cat.emoji),
                    label: Text(
                      cat.displayName,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? cat.accent : HabitKuColors.textSecondary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: cat.iconBg,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected ? cat.accent : HabitKuColors.borderLight,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = cat;
                        _customCategoryName = '';
                        _customCategoryEmoji = '';
                        _customCategoryColor = null;
                      });
                    },
                  );
                }),
                ...habitState.customCategories.map((customCat) {
                  final isSelected = _customCategoryName.toLowerCase() == customCat.name.toLowerCase();
                  return ChoiceChip(
                    avatar: Text(customCat.emoji),
                    label: Text(
                      customCat.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? customCat.accent : HabitKuColors.textSecondary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: customCat.iconBg,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected ? customCat.accent : HabitKuColors.borderLight,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _customCategoryName = customCat.name;
                        _customCategoryEmoji = customCat.emoji;
                        _customCategoryColor = customCat.colorValue;
                      });
                    },
                  );
                }),
                ActionChip(
                  avatar: const Icon(Icons.add_circle_outline_rounded, size: 16, color: HabitKuColors.emeraldDark),
                  label: const Text(
                    '+ Tambah Manual',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: HabitKuColors.emeraldDark,
                    ),
                  ),
                  backgroundColor: HabitKuColors.spiritualIconBg,
                  side: const BorderSide(
                    color: HabitKuColors.emeraldDark,
                  ),
                  onPressed: _showAddCustomCategoryDialog,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Section Pengingat & Alarm Jam Tertentu (Ringtone & Getar)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAF9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HabitKuColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text('⏰', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Text(
                            'PENGINGAT & ALARM JAM TERTENTU',
                            style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
                          ),
                        ],
                      ),
                      Switch.adaptive(
                        value: _enableAlarm,
                        activeColor: HabitKuColors.emeraldDark,
                        onChanged: (val) => setState(() => _enableAlarm = val),
                      ),
                    ],
                  ),
                  if (_enableAlarm) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Pilih jam alarm pengingat kebiasaan ini:',
                      style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: 8),
                    // Tombol Pemilih Jam
                    InkWell(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _selectedAlarmTime,
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.light(
                                  primary: HabitKuColors.emeraldDark,
                                  onPrimary: Colors.white,
                                  surface: Colors.white,
                                  onSurface: HabitKuColors.textPrimary,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() => _selectedAlarmTime = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: HabitKuColors.emeraldDark.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.access_time_filled, color: HabitKuColors.emeraldDark, size: 20),
                                const SizedBox(width: 10),
                                Text(
                                  'Jam Alarm: ${_selectedAlarmTime.hour.toString().padLeft(2, '0')}:${_selectedAlarmTime.minute.toString().padLeft(2, '0')}',
                                  style: HabitKuTextStyles.habitTitle.copyWith(fontSize: 13),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: HabitKuColors.spiritualIconBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Ubah Jam 🕒',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: HabitKuColors.emeraldDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Opsi Ringtone & Getar
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _enableSound = !_enableSound),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: _enableSound ? HabitKuColors.emeraldDark.withOpacity(0.08) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _enableSound ? HabitKuColors.emeraldDark : HabitKuColors.borderLight,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _enableSound ? Icons.volume_up : Icons.volume_off,
                                    size: 16,
                                    color: _enableSound ? HabitKuColors.emeraldDark : Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Ringtone (Suara)',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: _enableSound ? HabitKuColors.emeraldDark : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _enableVibrate = !_enableVibrate),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: _enableVibrate ? HabitKuColors.emeraldDark.withOpacity(0.08) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _enableVibrate ? HabitKuColors.emeraldDark : HabitKuColors.borderLight,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _enableVibrate ? Icons.vibration : Icons.mobile_off,
                                    size: 16,
                                    color: _enableVibrate ? HabitKuColors.emeraldDark : Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Getaran (Vibrate)',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: _enableVibrate ? HabitKuColors.emeraldDark : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: HabitKuColors.emeraldDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                ),
                child: Text(
                  widget.habitToEdit != null
                      ? 'Simpan Perubahan ✨'
                      : 'Simpan Kebiasaan Baru 🌿',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChip({
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HabitKuColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: HabitKuColors.emeraldDark,
          ),
        ),
      ),
    );
  }
}
