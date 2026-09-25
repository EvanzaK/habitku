import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../domain/models/user_profile_entity.dart';

/// Kartu Jadwal Pengingat Harian (Morning Briefing & Evening Review dengan Ringtone & Getar)
class ReminderScheduleCard extends StatelessWidget {
  final UserProfileEntity profile;
  final VoidCallback onToggleMorning;
  final VoidCallback onToggleEvening;
  final ValueChanged<String>? onUpdateTimeMorning;
  final ValueChanged<String>? onUpdateTimeEvening;

  const ReminderScheduleCard({
    super.key,
    required this.profile,
    required this.onToggleMorning,
    required this.onToggleEvening,
    this.onUpdateTimeMorning,
    this.onUpdateTimeEvening,
  });

  Future<void> _pickTime(
    BuildContext context,
    String currentTimeStr,
    ValueChanged<String>? onSelected,
  ) async {
    if (onSelected == null) return;
    final initialTod = ReminderScheduler.parseTime(currentTimeStr);
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTod,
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
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      onSelected(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: HabitKuColors.borderLight, width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08144D42),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'JADWAL PENGINGAT HARIAN',
                style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: HabitKuColors.spiritualIconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.volume_up, size: 12, color: HabitKuColors.emeraldDark),
                    SizedBox(width: 4),
                    Text(
                      'Ringtone & Getar',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: HabitKuColors.emeraldDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Morning Briefing
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickTime(
                    context,
                    profile.morningBriefingTime,
                    onUpdateTimeMorning,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Morning Briefing (Pagi)',
                          style: HabitKuTextStyles.habitTitle.copyWith(fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              'Jam ${profile.morningBriefingTime}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: HabitKuColors.emeraldDark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '• Tekan untuk ubah 🕒',
                              style: HabitKuTextStyles.body.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _buildSwitch(profile.isMorningBriefingActive, onToggleMorning),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: Divider(color: HabitKuColors.borderLight, height: 1),
          ),

          // Evening Review
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickTime(
                    context,
                    profile.eveningReviewTime,
                    onUpdateTimeEvening,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Evening Review (Malam)',
                          style: HabitKuTextStyles.habitTitle.copyWith(fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              'Jam ${profile.eveningReviewTime}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: HabitKuColors.emeraldDark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '• Tekan untuk ubah 🕒',
                              style: HabitKuTextStyles.body.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _buildSwitch(profile.isEveningReviewActive, onToggleEvening),
            ],
          ),

          const SizedBox(height: 14),

          // Tombol Uji Suara & Getar
          InkWell(
            onTap: () async {
              await ReminderScheduler.showInstantNotification(
                title: '🔔 Uji Coba Suara & Getar HabitKu',
                body: 'Notifikasi sistem berhasil dipicu dengan Ringtone dan Getar aktif!',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🔔 Uji coba notifikasi ringtone & getar berhasil dijalankan!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: HabitKuColors.spiritualCardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HabitKuColors.spiritualBorder),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_active, size: 16, color: HabitKuColors.emeraldDark),
                  SizedBox(width: 8),
                  Text(
                    'Uji Suara & Getar Sekarang 🔊📳',
                    style: TextStyle(
                      fontSize: 11.5,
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
    );
  }

  Widget _buildSwitch(bool isActive, VoidCallback onToggle) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 24,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: isActive ? HabitKuColors.emeraldDark : const Color(0xFFD1D5DB),
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: isActive ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 19,
          height: 19,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x20000000),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
