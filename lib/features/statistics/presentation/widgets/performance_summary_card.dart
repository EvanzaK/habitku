import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Kartu Ringkasan Performa Statistik (88%, 18 Hari Streak, 142 Total)
class PerformanceSummaryCard extends StatelessWidget {
  final double completionRate;
  final int bestStreak;
  final int totalRituals;
  final String? periodLabel;

  const PerformanceSummaryCard({
    super.key,
    this.completionRate = 88.0,
    this.bestStreak = 18,
    this.totalRituals = 142,
    this.periodLabel,
  });

  static const _monthNames = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  String _getCurrentMonthYear() {
    final now = DateTime.now();
    final monthName = _monthNames[(now.month - 1).clamp(0, 11)];
    return '$monthName ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HabitKuColors.heroBgStart,
            HabitKuColors.heroBgEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: HabitKuColors.heroBgEnd.withOpacity(0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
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
                'RINGKASAN PERFORMA',
                style: HabitKuTextStyles.categoryTag(
                  HabitKuColors.mintAccent.withOpacity(0.9),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  periodLabel ?? _getCurrentMonthYear(),
                  style: HabitKuTextStyles.meta.copyWith(
                    fontSize: 9.5,
                    color: HabitKuColors.mintAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3 Kolom Metrik
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  value: '${completionRate.toInt()}%',
                  label: 'Tingkat Selesai',
                  isAccent: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  value: '$bestStreak Hari',
                  label: 'Rekor Streak 🔥',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  value: '$totalRituals',
                  label: 'Total Ritual',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String value,
    required String label,
    bool isAccent = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: HabitKuTextStyles.sectionTitle.copyWith(
              color: isAccent ? HabitKuColors.mintAccent : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: HabitKuTextStyles.meta.copyWith(
              fontSize: 8.5,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
