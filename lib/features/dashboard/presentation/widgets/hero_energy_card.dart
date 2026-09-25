import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Kartu Hero Utama: "Energi Kamu Hari Ini" dengan Donut Gauge 92x92dp bebas tabrakan
class HeroEnergyCard extends StatelessWidget {
  final double percentage; // e.g. 68.0
  final int completedCount;
  final int totalCount;
  final int streakDays;

  const HeroEnergyCard({
    super.key,
    this.percentage = 68.0,
    this.completedCount = 4,
    this.totalCount = 6,
    this.streakDays = 3,
  });

  @override
  Widget build(BuildContext context) {
    final remainingCount = (totalCount - completedCount).clamp(0, totalCount);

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
            color: HabitKuColors.heroBgEnd.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Watermark Daun di Sudut Kanan Bawah
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(
              Icons.eco_rounded,
              size: 110,
              color: Colors.white.withOpacity(0.04),
            ),
          ),

          // Konten Utama
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Badge & Label
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SEMANGAT HARI INI',
                        style: HabitKuTextStyles.categoryTag(
                          HabitKuColors.mintAccent.withOpacity(0.9),
                        ).copyWith(
                          fontSize: 9.0,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Energi Kamu Hari Ini',
                        style: HabitKuTextStyles.heroTitle,
                      ),
                    ],
                  ),
                  // Streak Freeze Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.15),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('⚡', style: TextStyle(fontSize: 10)),
                        const SizedBox(width: 4),
                        Text(
                          'Maksimal 5 Hari Lagi',
                          style: HabitKuTextStyles.meta.copyWith(
                            fontSize: 9.5,
                            color: HabitKuColors.mintAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Donut Gauge & Stats Row
              Row(
                children: [
                  // Donut Gauge 92x92dp (Custom Paint)
                  SizedBox(
                    width: 92,
                    height: 92,
                    child: CustomPaint(
                      painter: _DonutGaugePainter(
                        percentage: percentage,
                        trackColor: Colors.white.withOpacity(0.15),
                        progressColor: HabitKuColors.mintAccent,
                        strokeWidth: 2.8,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${percentage.toInt()}%',
                              style: HabitKuTextStyles.gaugeBigNumber,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tingkat Energi',
                              style: HabitKuTextStyles.gaugeSublabel,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Status di Kanan
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                totalCount == 0
                                    ? 'Belum ada ritual aktif'
                                    : '$completedCount dari $totalCount tercapai',
                                style: HabitKuTextStyles.meta.copyWith(
                                  color: Colors.white.withOpacity(0.95),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: totalCount == 0
                                    ? Colors.white.withOpacity(0.15)
                                    : HabitKuColors.mintAccent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                totalCount == 0 ? 'Mulai' : '$remainingCount tersisa',
                                style: HabitKuTextStyles.meta.copyWith(
                                  color: totalCount == 0 ? Colors.white : HabitKuColors.mintAccent,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),

                        // Linear Progress Bar
                        Container(
                          height: 8,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (percentage / 100).clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF86EFAC),
                                    HabitKuColors.mintAccent,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Micro Stats (Streak & Kondisi)
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(streakDays > 0 ? '⭐' : '🌱', style: const TextStyle(fontSize: 10)),
                                const SizedBox(width: 4),
                                Text(
                                  streakDays > 0
                                      ? '$streakDays hari berturut-turut'
                                      : 'Langkah Pertama',
                                  style: HabitKuTextStyles.meta.copyWith(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 9.5,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('✨', style: TextStyle(fontSize: 10)),
                                const SizedBox(width: 4),
                                Text(
                                  totalCount == 0 ? 'Siap dimulai' : 'Kondisi membaik',
                                  style: HabitKuTextStyles.meta.copyWith(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 9.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Divider Halus
              Divider(
                color: Colors.white.withOpacity(0.12),
                height: 1,
              ),
              const SizedBox(height: 8),

              // Kutipan Motivasi di Bawah
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '“ Konsistensi yang tenang hari ini, akan menghasilkan hasil besar nanti. ”',
                      style: HabitKuTextStyles.body.copyWith(
                        color: HabitKuColors.mintAccent.withOpacity(0.85),
                        fontSize: 10.0,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const Text('🍃', style: TextStyle(fontSize: 14)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// CustomPainter untuk Donut Gauge
class _DonutGaugePainter extends CustomPainter {
  final double percentage;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  _DonutGaugePainter({
    required this.percentage,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track Lingkaran Belakang
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress Arc Depan
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    const startAngle = -math.pi / 2; // Mulai dari atas (jam 12)
    final sweepAngle = 2 * math.pi * (percentage / 100).clamp(0.0, 1.0);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DonutGaugePainter oldDelegate) {
    return oldDelegate.percentage != percentage;
  }
}
