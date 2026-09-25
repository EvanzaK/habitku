import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../domain/models/journal_entry_entity.dart';

/// Modal Bottom Sheet Editor Catatan Jurnal
class JournalEditorModal extends StatefulWidget {
  final ValueChanged<JournalEntryEntity> onSave;

  const JournalEditorModal({super.key, required this.onSave});

  @override
  State<JournalEditorModal> createState() => _JournalEditorModalState();
}

class _JournalEditorModalState extends State<JournalEditorModal> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedTag = 'REFLEKSI PAGI';

  final List<String> _tags = [
    'REFLEKSI PAGI',
    'INSIGHT BUKU',
    'EVALUASI MALAM',
    'MOMEN SYUKUR',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan isi catatan wajib diisi')),
      );
      return;
    }

    final entry = JournalEntryEntity(
      id: DateTime.now().millisecondsSinceEpoch,
      dateString: DateTime.now().toIso8601String().substring(0, 10),
      title: title,
      content: content,
      tag: _selectedTag,
      createdAt: DateTime.now(),
    );

    widget.onSave(entry);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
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
            const SizedBox(height: 14),
            Text(
              'Tulis Refleksi & Jurnal 📝',
              style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 14),

            // Tag Selector
            const Text(
              'Pilih Kategori Catatan',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: HabitKuColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _tags.map((t) {
                  final isSelected = _selectedTag == t;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(t, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                      selected: isSelected,
                      selectedColor: HabitKuColors.emeraldDark,
                      backgroundColor: HabitKuColors.canvasBg,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : HabitKuColors.textSecondary,
                      ),
                      onSelected: (_) => setState(() => _selectedTag = t),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Title input
            TextField(
              controller: _titleController,
              style: HabitKuTextStyles.habitTitle,
              decoration: InputDecoration(
                labelText: 'Judul Refleksi',
                hintText: 'Misal: Ketenangan Jalan Pagi',
                filled: true,
                fillColor: HabitKuColors.canvasBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.emeraldDark, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Content input
            TextField(
              controller: _contentController,
              maxLines: 4,
              style: HabitKuTextStyles.body.copyWith(fontSize: 12),
              decoration: InputDecoration(
                labelText: 'Isi Refleksi / Insight',
                hintText: 'Tuliskan apa yang kamu rasakan, pelajari, atau syukuri hari ini...',
                alignLabelWithHint: true,
                filled: true,
                fillColor: HabitKuColors.canvasBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: HabitKuColors.emeraldDark, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: HabitKuColors.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HabitKuColors.emeraldDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Simpan Jurnal',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
