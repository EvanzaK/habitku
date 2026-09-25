import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../domain/models/journal_entry_entity.dart';
import '../controllers/journal_controller.dart';
import '../widgets/daily_prompt_hero_card.dart';
import '../widgets/journal_entry_card.dart';
import 'journal_editor_modal.dart';

/// Layar Tab 4: Catatan & Refleksi (Journaling & Mindful Thoughts)
class CatatanScreen extends ConsumerWidget {
  const CatatanScreen({super.key});

  void _openEditor(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => JournalEditorModal(
        onSave: (newEntry) {
          ref.read(journalProvider.notifier).addEntry(newEntry);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Catatan "${newEntry.title}" berhasil disimpan! 📝'),
              backgroundColor: HabitKuColors.emeraldDark,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  void _showEntryDetail(BuildContext context, JournalEntryEntity entry) {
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
            Text(
              entry.tag.toUpperCase(),
              style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
            ),
            const SizedBox(height: 6),
            Text(
              entry.title,
              style: HabitKuTextStyles.greeting.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),
            Text(
              entry.content,
              style: HabitKuTextStyles.body.copyWith(
                fontSize: 13,
                color: HabitKuColors.textPrimary,
                height: 1.5,
              ),
            ),
            if (entry.linkedHabitTitle != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1F2E6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '✓ Terhubung dengan: ${entry.linkedHabitTitle}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: HabitKuColors.emeraldDark,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: HabitKuColors.emeraldDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journalState = ref.watch(journalProvider);
    final entries = journalState.entries;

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
                    'Catatan & Refleksi 📝',
                    style: HabitKuTextStyles.greeting.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Dokumentasikan momen kesadaran & rasa syukur',
                    style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                  ),
                ],
              ),
              InkWell(
                onTap: () => _openEditor(context, ref),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: HabitKuColors.emeraldDark,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit_note_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Daily Prompt Hero Card
          DailyPromptHeroCard(
            onWriteTap: () => _openEditor(context, ref),
          ),
          const SizedBox(height: 18),

          // Section Title: ENTRI TERBARU
          Text(
            'ENTRI TERBARU',
            style: HabitKuTextStyles.categoryTag(HabitKuColors.textSecondary),
          ),
          const SizedBox(height: 10),

          // Entries List
          if (entries.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Text(
                  'Belum ada catatan refleksi. Mulai dengan menulis satu hal sederhana!',
                  textAlign: TextAlign.center,
                  style: HabitKuTextStyles.body,
                ),
              ),
            )
          else
            ...entries.map((entry) {
              return JournalEntryCard(
                entry: entry,
                onTap: () => _showEntryDetail(context, entry),
              );
            }),

          const SizedBox(height: 80), // Extra bottom padding for Bottom Navigation Bar
        ],
      ),
    );
  }
}
