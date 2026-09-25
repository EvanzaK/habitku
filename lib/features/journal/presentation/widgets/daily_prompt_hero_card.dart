import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Kartu Hero Refleksi Harian (Tab Catatan)
class DailyPromptHeroCard extends StatelessWidget {
  final VoidCallback onWriteTap;

  const DailyPromptHeroCard({
    super.key,
    required this.onWriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [HabitKuColors.heroBgStart, HabitKuColors.heroBgEnd],
        ),
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(
          color: const Color(0xFF0F3B33),
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14144D42),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subheader tag
          Row(
            children: [
              const Text('✨', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                'REFLEKSI HARI INI',
                style: HabitKuTextStyles.categoryTag(
                  HabitKuColors.mintAccent.withOpacity(0.95),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Daily Prompt text
          Text(
            '“Apa satu hal kecil sederhana hari ini yang membuat hatimu merasa hangat dan bersyukur?”',
            style: HabitKuTextStyles.heroTitle.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.95),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),

          // Action Button
          InkWell(
            onTap: onWriteTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withOpacity(0.20),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('✍️', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 6),
                  Text(
                    'Tulis Refleksi Sekarang',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(0.95),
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
}
