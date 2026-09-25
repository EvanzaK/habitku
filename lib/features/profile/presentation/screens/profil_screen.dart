import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../domain/models/user_profile_entity.dart';
import '../controllers/backup_restore_controller.dart';
import '../controllers/profile_controller.dart';
import '../widgets/offline_backup_card.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/reminder_schedule_card.dart';
import 'edit_profile_modal.dart';

/// Layar Tab 5: Profil & Pengaturan (User Profile, Offline Backup, Reminders)
class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  void _openEditProfileModal(
    BuildContext context,
    WidgetRef ref,
    UserProfileEntity profile,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EditProfileModal(
        currentProfile: profile,
        onSave: ({
          required String name,
          required String fullName,
          required String bio,
          required String avatarUrl,
        }) {
          ref.read(profileProvider.notifier).updateProfile(
                name: name,
                fullName: fullName,
                bio: bio,
                avatarUrl: avatarUrl,
              );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Profil $name berhasil diperbarui! 🌿'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: HabitKuColors.emeraldDark,
            ),
          );
        },
      ),
    );
  }

  void _handleExport(BuildContext context, WidgetRef ref) {
    final backupJson = ref.read(backupRestoreProvider).generateBackupJson();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.check_circle_rounded, color: HabitKuColors.checkGreen),
            SizedBox(width: 8),
            Text('Cadangan Siap!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'File cadangan JSON berhasil di-generate secara lokal di memori perangkat.',
              style: TextStyle(fontSize: 12, color: HabitKuColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: HabitKuColors.canvasBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: HabitKuColors.borderLight),
              ),
              child: Text(
                'Ukuran data: ${backupJson.length} bytes\nStatus: Lengkap (Profil, Habits, Catatan)',
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(color: HabitKuColors.emeraldDark, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _handleImport(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Impor Cadangan JSON', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: const Text(
          'Fitur pemulihan akan membaca file habitku_backup.json dan menyelaraskan kebiasaan serta jurnal secara offline.',
          style: TextStyle(fontSize: 12, color: HabitKuColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pilih file cadangan JSON dari penyimpanan lokal'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: HabitKuColors.emeraldDark,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: HabitKuColors.emeraldDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Pilih File'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final profileNotifier = ref.read(profileProvider.notifier);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Text(
            'Profil & Pengaturan 👤',
            style: HabitKuTextStyles.greeting.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 2),
          Text(
            'Kelola akun lokal dan cadangan data pribadimu',
            style: HabitKuTextStyles.body.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 16),

          // 1. Profile Info Card with Edit Option
          ProfileInfoCard(
            profile: profile,
            onEditTap: () => _openEditProfileModal(context, ref, profile),
          ),
          const SizedBox(height: 14),

          // 2. Reminder Schedule Card
          ReminderScheduleCard(
            profile: profile,
            onToggleMorning: () => profileNotifier.toggleMorningBriefing(),
            onToggleEvening: () => profileNotifier.toggleEveningReview(),
            onUpdateTimeMorning: (newTime) =>
                profileNotifier.updateMorningBriefingTime(newTime),
            onUpdateTimeEvening: (newTime) =>
                profileNotifier.updateEveningReviewTime(newTime),
          ),
          const SizedBox(height: 14),

          // 3. Offline Backup Card
          OfflineBackupCard(
            onExport: () => _handleExport(context, ref),
            onImport: () => _handleImport(context, ref),
          ),
          const SizedBox(height: 24),

          // App Footer Info
          Center(
            child: Column(
              children: [
                Text(
                  'HabitKu v1.0.0 (Flutter Mobile)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: HabitKuColors.emeraldDark.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dibuat dengan cinta & prinsip Atomic Habits 🌿',
                  style: HabitKuTextStyles.meta.copyWith(
                    fontSize: 10,
                    color: HabitKuColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 80), // Extra bottom padding for Bottom Navigation Bar
        ],
      ),
    );
  }
}
