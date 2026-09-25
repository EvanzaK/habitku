import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Top Bar HabitKu: Logo Daun Ganda, Tagline, Lonceng Notifikasi, dan Avatar Pengguna
class HabitKuHeader extends StatelessWidget {
  final String? avatarUrl;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;

  const HabitKuHeader({
    super.key,
    this.avatarUrl,
    this.onNotificationTap,
    this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasCustomAvatar = avatarUrl != null && avatarUrl!.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo & Brand Name
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: HabitKuColors.spiritualIconBg.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.eco_rounded,
                    color: HabitKuColors.emeraldDark,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HabitKu',
                    style: HabitKuTextStyles.sectionTitle.copyWith(
                      color: HabitKuColors.emeraldDark,
                      fontSize: 16,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kebiasaan kecil, perubahan besar',
                    style: HabitKuTextStyles.meta.copyWith(
                      color: HabitKuColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Notification Bell & Avatar
          Row(
            children: [
              // Notification Bell with Red Dot
              InkWell(
                onTap: onNotificationTap,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Stack(
                    children: [
                      const Icon(
                        Icons.notifications_outlined,
                        size: 22,
                        color: HabitKuColors.textPrimary,
                      ),
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF43F5E),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: HabitKuColors.canvasBg,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Avatar Pengguna Dinamis
              GestureDetector(
                onTap: onAvatarTap,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: hasCustomAvatar ? Colors.transparent : const Color(0xFFD1F2E6),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: HabitKuColors.emeraldDark.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: hasCustomAvatar
                        ? Image.network(
                            avatarUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person_rounded,
                              color: HabitKuColors.emeraldDark,
                              size: 20,
                            ),
                          )
                        : const Icon(
                            Icons.person_rounded,
                            color: HabitKuColors.emeraldDark,
                            size: 20,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
