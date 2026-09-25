import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../domain/models/user_profile_entity.dart';

/// Kartu Ringkasan Informasi Profil Pengguna dengan Tombol Edit Kustomisasi
class ProfileInfoCard extends StatelessWidget {
  final UserProfileEntity profile;
  final VoidCallback? onEditTap;

  const ProfileInfoCard({
    super.key,
    required this.profile,
    this.onEditTap,
  });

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
            children: [
              // Avatar with ring border and edit tap
              GestureDetector(
                onTap: onEditTap,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: HabitKuColors.emeraldDark.withOpacity(0.35),
                          width: 2.0,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: (profile.avatarUrl != null && profile.avatarUrl!.trim().isNotEmpty)
                            ? Image.network(
                                profile.avatarUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: const Color(0xFFD1F2E6),
                                  child: Center(
                                    child: Text(
                                      profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'K',
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: HabitKuColors.emeraldDark, fontSize: 18),
                                    ),
                                  ),
                                ),
                              )
                            : Container(
                                color: const Color(0xFFD1F2E6),
                                child: Center(
                                  child: Text(
                                    profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'K',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: HabitKuColors.emeraldDark, fontSize: 18),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: HabitKuColors.emeraldDark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit, size: 11, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  profile.fullName,
                                  style: HabitKuTextStyles.greeting.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Container(
                                width: 16,
                                height: 16,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFD1F2E6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.check,
                                    size: 11,
                                    color: HabitKuColors.emeraldDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Edit Pill Button
                        if (onEditTap != null)
                          InkWell(
                            onTap: onEditTap,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: HabitKuColors.spiritualCardBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: HabitKuColors.spiritualBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.edit_rounded, size: 11, color: HabitKuColors.emeraldDark),
                                  SizedBox(width: 4),
                                  Text(
                                    'Edit',
                                    style: TextStyle(
                                      fontSize: 10,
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
                    const SizedBox(height: 2),
                    Text(
                      profile.bio,
                      style: HabitKuTextStyles.body.copyWith(
                        fontSize: 11,
                        color: HabitKuColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: HabitKuColors.pillInactive,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Level ${profile.currentLevel} • ${profile.totalXp} / 1000 XP',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: HabitKuColors.emeraldDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
