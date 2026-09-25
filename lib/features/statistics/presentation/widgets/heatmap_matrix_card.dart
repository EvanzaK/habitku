import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Matriks Aktivitas Konsistensi 30 Hari (Heatmap Calendar Grid)
class HeatmapMatrixCard extends StatelessWidget {
  final List<int> daysPattern;
  final int activeDaysCount;

  const HeatmapMatrixCard({
    super.key,
    this.daysPattern = const [],
    this.activeDaysCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    // 30 hari pola intensitas (0 s/d 4)
    final pattern = daysPattern.isEmpty ? List.filled(30, 0) : daysPattern;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: HabitKuColors.borderLight, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: HabitKuColors.emeraldDark.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KONSISTENSI HARIAN',
                    style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Matriks Aktivitas 30 Hari',
                    style: HabitKuTextStyles.habitTitle,
                  ),
                ],
              ),
              Text(
                '$activeDaysCount / 30 Hari Aktif',
                style: HabitKuTextStyles.meta.copyWith(
                  color: activeDaysCount > 0 ? HabitKuColors.checkGreen : HabitKuColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Grid 7 Kolom
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 1.1,
            ),
            itemCount: 35, // 5 x 7
            itemBuilder: (context, index) {
              if (index >= 30) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                );
              }

              final intensity = pattern[index];
              final color = _getIntensityColor(intensity);
              final isHigh = intensity >= 3;

              return Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: isHigh ? Colors.white : HabitKuColors.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sedikit',
                style: HabitKuTextStyles.meta.copyWith(fontSize: 9.5),
              ),
              Row(
                children: [
                  _buildLegendBox(HabitKuColors.borderLight),
                  const SizedBox(width: 4),
                  _buildLegendBox(const Color(0xFFA7F3D0)),
                  const SizedBox(width: 4),
                  _buildLegendBox(const Color(0xFF6EE7B7)),
                  const SizedBox(width: 4),
                  _buildLegendBox(HabitKuColors.checkGreen),
                  const SizedBox(width: 4),
                  _buildLegendBox(HabitKuColors.emeraldDark),
                ],
              ),
              Text(
                'Banyak Ritual',
                style: HabitKuTextStyles.meta.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Color _getIntensityColor(int intensity) {
    switch (intensity) {
      case 0:
        return HabitKuColors.borderLight;
      case 1:
        return const Color(0xFFA7F3D0);
      case 2:
        return const Color(0xFF6EE7B7);
      case 3:
        return HabitKuColors.checkGreen;
      case 4:
      default:
        return HabitKuColors.emeraldDark;
    }
  }

  Widget _buildLegendBox(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
