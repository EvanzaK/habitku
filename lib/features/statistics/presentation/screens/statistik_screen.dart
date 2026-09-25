import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../../habits/presentation/controllers/habit_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../widgets/performance_summary_card.dart';
import '../widgets/heatmap_matrix_card.dart';
import '../widgets/category_breakdown_card.dart';
import '../widgets/badge_showcase_card.dart';
import '../widgets/daily_history_table_card.dart';

/// Layar Tab 2: Statistik & Analitik Konsistensi (Terkoneksi Penuh Data Pengguna Asli & Tabel Dataset)
class StatistikScreen extends ConsumerStatefulWidget {
  const StatistikScreen({super.key});

  @override
  ConsumerState<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends ConsumerState<StatistikScreen> {
  String _activeViewMode = 'grafik'; // 'grafik' | 'tabel'
  String _selectedPeriod = 'Bulan Ini'; // 'Bulan Ini', 'Minggu Ini', 'Sepanjang Masa'

  String _getPeriodLabel() {
    final now = DateTime.now();
    if (_selectedPeriod == 'Minggu Ini') {
      final monday = now.subtract(Duration(days: now.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      return '${monday.day}-${sunday.day} Sep ${now.year}';
    } else if (_selectedPeriod == 'Sepanjang Masa') {
      return 'Semua Riwayat';
    } else {
      return 'September ${now.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final habitState = ref.watch(habitControllerProvider);

    final totalHabits = habitState.habits.length;
    final completedHabits = habitState.completedCount;
    final completionRate = totalHabits == 0
        ? 0.0
        : (completedHabits / totalHabits) * 100;

    final maxStreak = habitState.habits.isEmpty
        ? 0
        : habitState.habits
            .map((h) => h.bestStreak > h.currentStreak ? h.bestStreak : h.currentStreak)
            .fold(0, (max, s) => s > max ? s : max);

    // Kalkulasi Matriks Heatmap 30 Hari berdasarkan data kebiasaan nyata
    final heatmapPattern = List<int>.filled(30, 0);
    int activeDaysCount = 0;

    if (habitState.habits.isNotEmpty) {
      // Hari ini (index 29)
      final todayCompleted = habitState.completedCount;
      final todayRatio = totalHabits == 0 ? 0.0 : todayCompleted / totalHabits;
      final todayIntensity = todayRatio == 0
          ? 0
          : (todayRatio < 0.35 ? 1 : (todayRatio < 0.7 ? 2 : (todayRatio < 1.0 ? 3 : 4)));
      heatmapPattern[29] = todayIntensity;
      if (todayIntensity > 0) activeDaysCount++;

      // Hari-hari sebelumnya berdasarkan streak aktif
      for (int i = 1; i <= maxStreak && i < 30; i++) {
        final idx = 29 - i;
        heatmapPattern[idx] = 4;
        activeDaysCount++;
      }
    }

    return Scaffold(
      backgroundColor: HabitKuColors.canvasBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analitik & Riwayat 📊',
                        style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pantau konsistensi & rekap log setiap hari',
                        style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: HabitKuColors.pillInactive,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Level ${profile.currentLevel} • ${profile.totalXp} XP',
                      style: HabitKuTextStyles.meta.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: HabitKuColors.emeraldDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Segmented Switch: Grafik Konsistensi vs Tabel Rekap Dataset
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBEFEB),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _activeViewMode = 'grafik'),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _activeViewMode == 'grafik' ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _activeViewMode == 'grafik'
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    )
                                  ]
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.insert_chart_rounded,
                                size: 15,
                                color: _activeViewMode == 'grafik'
                                    ? HabitKuColors.emeraldDark
                                    : HabitKuColors.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Grafik Konsistensi',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: _activeViewMode == 'grafik' ? FontWeight.w800 : FontWeight.w600,
                                  color: _activeViewMode == 'grafik'
                                      ? HabitKuColors.emeraldDark
                                      : HabitKuColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _activeViewMode = 'tabel'),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _activeViewMode == 'tabel' ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _activeViewMode == 'tabel'
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    )
                                  ]
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.table_chart_rounded,
                                size: 15,
                                color: _activeViewMode == 'tabel'
                                    ? HabitKuColors.emeraldDark
                                    : HabitKuColors.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Tabel Rekap Dataset',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: _activeViewMode == 'tabel' ? FontWeight.w800 : FontWeight.w600,
                                  color: _activeViewMode == 'tabel'
                                      ? HabitKuColors.emeraldDark
                                      : HabitKuColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              if (_activeViewMode == 'tabel') ...[
                // Mode 2: Tabel Rekap Riwayat Harian & Dataset
                DailyHistoryTableCard(logs: habitState.logsSorted),
                const SizedBox(height: 20),
              ] else ...[
                // Mode 1: Grafik Konsistensi
                // Filter Periode Pills Interaktif (Bulan Ini, Minggu Ini, Sepanjang Masa)
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildPeriodPill('Bulan Ini'),
                      const SizedBox(width: 8),
                      _buildPeriodPill('Minggu Ini'),
                      const SizedBox(width: 8),
                      _buildPeriodPill('Sepanjang Masa'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 1. Hero Ringkasan Performa (0% dan 0 streak jika belum ada ritual)
                PerformanceSummaryCard(
                  completionRate: completionRate,
                  bestStreak: maxStreak,
                  totalRituals: completedHabits,
                  periodLabel: _getPeriodLabel(),
                ),
                const SizedBox(height: 14),

              // Notifikasi Akun Bersih jika belum ada kebiasaan
              if (habitState.habits.isEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: HabitKuColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      const Text('🌱', style: TextStyle(fontSize: 26)),
                      const SizedBox(height: 8),
                      Text(
                        'Belum Ada Data Kebiasaan',
                        style: HabitKuTextStyles.habitTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Halaman statistik ini terhubung langsung dengan kebiasaanmu di Beranda. Karena belum ada kebiasaan yang ditambahkan, grafik dan rasio konsistensi masih bersih.',
                        textAlign: TextAlign.center,
                        style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // 2. Matriks Konsistensi 30 Hari (Heatmap Dinamis)
              RepaintBoundary(
                child: HeatmapMatrixCard(
                  daysPattern: heatmapPattern,
                  activeDaysCount: activeDaysCount,
                ),
              ),
              const SizedBox(height: 14),

              // 3. Konsistensi Per Kategori (Dinamis Sesuai Habit Nyata)
              CategoryBreakdownCard(
                habits: habitState.habits,
              ),
              const SizedBox(height: 14),

              // 4. Medali Pencapaian (Dinamis Terbuka/Terkunci)
              BadgeShowcaseCard(
                totalHabits: totalHabits,
                maxStreak: maxStreak,
                unlockedBadgeIds: profile.unlockedBadgeIds,
              ),
              const SizedBox(height: 20),
            ],
            const SizedBox(height: 20),
          ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodPill(String label) {
    final isActive = _selectedPeriod == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
        decoration: BoxDecoration(
          color: isActive ? HabitKuColors.emeraldDark : Colors.white,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: isActive ? HabitKuColors.emeraldDark : HabitKuColors.borderLight,
            width: 1.0,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: HabitKuColors.emeraldDark.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: HabitKuTextStyles.meta.copyWith(
            color: isActive ? Colors.white : HabitKuColors.textSecondary,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
