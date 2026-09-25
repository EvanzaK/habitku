import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/weather_service.dart';
import '../../../../core/database/initial_seed_data.dart';
import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';
import '../../../../core/widgets/habitku_button.dart';
import '../../../habits/domain/models/habit_entity.dart';
import '../../../habits/presentation/controllers/habit_controller.dart';
import '../../../habits/presentation/screens/habit_form_modal.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../profile/presentation/screens/edit_profile_modal.dart';
import '../controllers/weekly_calendar_controller.dart';
import '../widgets/footer_quote_card.dart';
import '../widgets/greeting_weather_banner.dart';
import '../widgets/habit_card.dart';
import '../widgets/habitku_header.dart';
import '../widgets/hero_energy_card.dart';
import '../widgets/weekly_calendar_strip.dart';

/// Layar Utama: Beranda (Dashboard HabitKu)
class BerandaScreen extends ConsumerWidget {
  final VoidCallback? onNavigateToHabits;

  const BerandaScreen({
    super.key,
    this.onNavigateToHabits,
  });

  void _openAddHabitModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HabitFormModal(
        onSave: (newHabit) {
          ref.read(habitControllerProvider.notifier).addHabit(newHabit);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Kebiasaan "${newHabit.title}" berhasil ditambahkan! 🌿'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: HabitKuColors.emeraldDark,
            ),
          );
        },
      ),
    );
  }

  void _openEditHabitModal(BuildContext context, WidgetRef ref, HabitEntity habit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HabitFormModal(
        habitToEdit: habit,
        onSave: (updatedHabit) {
          ref.read(habitControllerProvider.notifier).updateHabit(updatedHabit);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Kebiasaan "${updatedHabit.title}" berhasil diperbarui! ✨'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: HabitKuColors.emeraldDark,
            ),
          );
        },
      ),
    );
  }

  void _confirmDeleteHabit(BuildContext context, WidgetRef ref, HabitEntity habit) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 24),
            SizedBox(width: 8),
            Text('Hapus Kebiasaan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus kebiasaan "${habit.title}"?\nSemua progres dan riwayat log terkait kebiasaan ini akan dihapus.',
          style: const TextStyle(fontSize: 13, height: 1.4, color: HabitKuColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: HabitKuColors.textSecondary, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(habitControllerProvider.notifier).deleteHabit(habit.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Kebiasaan "${habit.title}" telah dihapus 🗑️'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _openEditProfileModal(BuildContext context, WidgetRef ref) {
    final profile = ref.read(profileProvider);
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

  void _openNotificationCenterModal(BuildContext context, WidgetRef ref) {
    final profile = ref.read(profileProvider);
    final habitState = ref.read(habitControllerProvider);
    final habitAlarms = habitState.habits
        .where((h) => h.reminderAlarms.isNotEmpty)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pusat Notifikasi & Alarm 🔔',
                      style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Status jadwal nada dering (ringtone) & getaran',
                      style: HabitKuTextStyles.body.copyWith(fontSize: 11),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: HabitKuColors.spiritualIconBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Aktif 🔊📳',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: HabitKuColors.emeraldDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Daftar Jadwal Aktif
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAF9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HabitKuColors.borderLight),
              ),
              child: Column(
                children: [
                  _buildAlarmRow(
                    icon: '☀️',
                    title: 'Morning Briefing',
                    time: profile.morningBriefingTime,
                    isActive: profile.isMorningBriefingActive,
                  ),
                  const Divider(height: 16, color: HabitKuColors.borderLight),
                  _buildAlarmRow(
                    icon: '🌙',
                    title: 'Evening Review',
                    time: profile.eveningReviewTime,
                    isActive: profile.isEveningReviewActive,
                  ),
                  if (habitAlarms.isNotEmpty) ...[
                    const Divider(height: 16, color: HabitKuColors.borderLight),
                    ...habitAlarms.map((h) => Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 4),
                          child: _buildAlarmRow(
                            icon: '⏰',
                            title: h.title,
                            time: h.reminderAlarms.join(', '),
                            isActive: true,
                          ),
                        )),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tombol Uji Langsung
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await ReminderScheduler.showInstantNotification(
                    title: '🔔 Uji Coba Suara & Getar HabitKu',
                    body: 'Notifikasi sistem berhasil dipicu dengan Ringtone dan Getar aktif!',
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🔔 Suara ringtone dan getar sedang diputar!'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: HabitKuColors.emeraldDark,
                    ),
                  );
                },
                icon: const Icon(Icons.volume_up, size: 18),
                label: const Text(
                  'Uji Coba Notifikasi (Suara & Getar) 🔊',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: HabitKuColors.emeraldDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlarmRow({
    required String icon,
    required String title,
    required String time,
    required bool isActive,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
            ),
          ],
        ),
        Row(
          children: [
            Text(
              'Jam $time',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: isActive ? HabitKuColors.emeraldDark : Colors.grey,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? HabitKuColors.emeraldDark : Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _openWeatherDetailModal(BuildContext context, WidgetRef ref) {
    final weather = ref.read(weatherProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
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
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cuaca & Lokasi Real-Time 🌦️',
                  style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 16),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: HabitKuColors.spiritualCardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HabitKuColors.spiritualBorder),
              ),
              child: Row(
                children: [
                  Text(weather.emoji, style: const TextStyle(fontSize: 38)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${weather.city} • ${weather.temperature}',
                          style: HabitKuTextStyles.habitTitle.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          weather.weatherStatus,
                          style: HabitKuTextStyles.body.copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sumber: Open-Meteo & Lokasi Real-Time',
                          style: HabitKuTextStyles.meta.copyWith(fontSize: 9.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'PILIH KOTA SECARA MANUAL',
              style: HabitKuTextStyles.categoryTag(HabitKuColors.emeraldDark),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildCityChip(ctx, ref, '📍 Semarang', 'Semarang', -6.9931, 110.4208),
                _buildCityChip(ctx, ref, '📍 Jakarta', 'Jakarta', -6.2088, 106.8456),
                _buildCityChip(ctx, ref, '📍 Bandung', 'Bandung', -6.9175, 107.6191),
                _buildCityChip(ctx, ref, '📍 Surabaya', 'Surabaya', -7.2575, 112.7521),
                _buildCityChip(ctx, ref, '📍 Yogyakarta', 'Yogyakarta', -7.7956, 110.3695),
                _buildCityChip(ctx, ref, '📍 Bali', 'Denpasar', -8.6705, 115.2126),
                _buildCityChip(ctx, ref, '📍 Medan', 'Medan', 3.5952, 98.6722),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.read(weatherProvider.notifier).fetchRealtimeWeather();
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Memperbarui cuaca & lokasi real-time... 🔄'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Deteksi Lokasi Otomatis (IP)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: HabitKuColors.emeraldDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCityChip(
    BuildContext context,
    WidgetRef ref,
    String label,
    String cityName,
    double lat,
    double lon,
  ) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      backgroundColor: HabitKuColors.canvasBg,
      side: const BorderSide(color: HabitKuColors.borderLight),
      onPressed: () {
        ref.read(weatherProvider.notifier).setCustomCity(
          cityName: cityName,
          latitude: lat,
          longitude: lon,
        );
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lokasi cuaca diubah ke $cityName ☀️'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitState = ref.watch(habitControllerProvider);
    final calendarState = ref.watch(weeklyCalendarProvider);
    final profileState = ref.watch(profileProvider);
    final weatherState = ref.watch(weatherProvider);

    // Sinkronkan titik hijau hari ini dengan status selesai kebiasaan
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(weeklyCalendarProvider.notifier).updateTodayCompletion(
            totalHabits: habitState.totalCount,
            completedHabits: habitState.completedCount,
          );
    });

    final maxStreak = habitState.habits.isEmpty
        ? 0
        : habitState.habits
            .map((h) => h.currentStreak)
            .fold(0, (max, s) => s > max ? s : max);

    final morningCount =
        habitState.habits.where((h) => h.timeOfDay == 'morning').length;
    final afternoonCount =
        habitState.habits.where((h) => h.timeOfDay == 'afternoon').length;
    final eveningCount =
        habitState.habits.where((h) => h.timeOfDay == 'evening').length;

    return Scaffold(
      backgroundColor: HabitKuColors.canvasBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Bar (Brand Logo, Lonceng, Avatar)
              HabitKuHeader(
                avatarUrl: profileState.avatarUrl,
                onAvatarTap: () => _openEditProfileModal(context, ref),
                onNotificationTap: () =>
                    _openNotificationCenterModal(context, ref),
              ),
              const SizedBox(height: 6),

              // Banner Selamat Datang jika masih nama default
              if (profileState.name == 'Kamu' || profileState.name == 'Sobat') ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: HabitKuColors.spiritualCardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: HabitKuColors.spiritualBorder),
                  ),
                  child: Row(
                    children: [
                      const Text('👋', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Selamat Datang di HabitKu!',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: HabitKuColors.emeraldDark,
                              ),
                            ),
                            Text(
                              'Sentuh di sini untuk mengatur nama & avatar profilmu.',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: HabitKuColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openEditProfileModal(context, ref),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          backgroundColor: HabitKuColors.emeraldDark,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        ),
                        child: const Text('Atur Profil', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ],

              // 2. Sapaan Personal & Widget Cuaca Real-Time
              GreetingWeatherBanner(
                userName: profileState.name,
                city: weatherState.city,
                temperature: weatherState.temperature,
                weatherStatus: weatherState.weatherStatus,
                emoji: weatherState.emoji,
                onWeatherTap: () => _openWeatherDetailModal(context, ref),
              ),
              const SizedBox(height: 10),

              // 3. Kalender Mingguan Horizontal (7 Kapsul Hari)
              WeeklyCalendarStrip(
                calendarState: calendarState,
                onDaySelected: (index) {
                  ref.read(weeklyCalendarProvider.notifier).selectDay(index);
                },
              ),
              const SizedBox(height: 16),

              // 4. Hero Card: "Energi Kamu Hari Ini" (Donut Gauge)
              RepaintBoundary(
                child: HeroEnergyCard(
                  percentage: habitState.energyPercentage,
                  completedCount: habitState.completedCount,
                  totalCount: habitState.totalCount,
                  streakDays: maxStreak,
                ),
              ),
              const SizedBox(height: 18),

              // 5. Seksi "Ritual Hari Ini"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Ritual Hari Ini',
                        style: HabitKuTextStyles.sectionTitle,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 2.0,
                        ),
                        decoration: BoxDecoration(
                          color: HabitKuColors.pillInactive,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          '${habitState.completedCount} / ${habitState.totalCount} Selesai',
                          style: HabitKuTextStyles.meta.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: HabitKuColors.emeraldDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (habitState.habits.isNotEmpty)
                    InkWell(
                      onTap: onNavigateToHabits,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Lihat Semua',
                            style: HabitKuTextStyles.meta.copyWith(
                              color: HabitKuColors.emeraldDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: HabitKuColors.emeraldDark,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),

              // Filter Tabs (Semua, Pagi, Siang, Malam)
              if (habitState.habits.isNotEmpty) ...[
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterPill(
                        ref,
                        label: 'Semua (${habitState.totalCount})',
                        filterKey: 'semua',
                        activeFilter: habitState.activeFilter,
                      ),
                      _buildFilterPill(
                        ref,
                        label: 'Pagi ($morningCount)',
                        filterKey: 'pagi',
                        activeFilter: habitState.activeFilter,
                      ),
                      _buildFilterPill(
                        ref,
                        label: 'Siang ($afternoonCount)',
                        filterKey: 'siang',
                        activeFilter: habitState.activeFilter,
                      ),
                      _buildFilterPill(
                        ref,
                        label: 'Malam ($eveningCount)',
                        filterKey: 'malam',
                        activeFilter: habitState.activeFilter,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Daftar Habit Cards ATAU Empty State yang Memikat
              if (habitState.habits.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: HabitKuColors.borderLight),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x06144D42),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          color: Color(0xFFD1F2E6),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text('🌿', style: TextStyle(fontSize: 26)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Mulai Kebiasaan Pertamamu',
                        style: HabitKuTextStyles.sectionTitle.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Aplikasi ini siap diisi sesuai kebutuhan rutinitasmu sendiri.\nMulailah dari satu kebiasaan kecil hari ini!',
                        textAlign: TextAlign.center,
                        style: HabitKuTextStyles.body.copyWith(
                          fontSize: 11.5,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tombol Tambah Habit Baru
                      ElevatedButton.icon(
                        onPressed: () => _openAddHabitModal(context, ref),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: HabitKuColors.emeraldDark,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        ),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text(
                          'Tambah Kebiasaan Baru',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Quick Suggestion Chips
                      Text(
                        'ATAU PILIH REKOMENDASI CEPAT:',
                        style: HabitKuTextStyles.categoryTag(HabitKuColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: InitialSeedData.quickSuggestionTemplates.map((template) {
                          return ActionChip(
                            avatar: Text(template.category.emoji, style: const TextStyle(fontSize: 13)),
                            label: Text(
                              template.title,
                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: HabitKuColors.emeraldDark),
                            ),
                            backgroundColor: template.category.cardBg,
                            side: BorderSide(color: template.category.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            onPressed: () {
                              ref.read(habitControllerProvider.notifier).addHabit(template);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Kebiasaan "${template.title}" ditambahkan! 🌿'),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: HabitKuColors.emeraldDark,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                )
              else
                ...habitState.filteredHabits.map((h) {
                  return HabitCard(
                    habit: h,
                    onEdit: () => _openEditHabitModal(context, ref, h),
                    onDelete: () => _confirmDeleteHabit(context, ref, h),
                    onToggle: () {
                      ref
                          .read(habitControllerProvider.notifier)
                          .toggleCompletion(h.id);
                      if (!h.isCompletedToday) {
                        ref.read(profileProvider.notifier).addXp(25);
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${h.title} Selesai! (+25 XP) 🎉'),
                            duration: const Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    onStepperChanged: (delta) {
                      ref
                          .read(habitControllerProvider.notifier)
                          .updateNumeric(h.id, delta);
                      if (delta > 0) {
                        ref.read(profileProvider.notifier).addXp(10);
                      }
                    },
                    onSubItemToggle: (subItem) {
                      final willComplete = !h.completedSubItems.contains(subItem);
                      ref
                          .read(habitControllerProvider.notifier)
                          .toggleSubItem(h.id, subItem);
                      if (willComplete) {
                        ref.read(profileProvider.notifier).addXp(15);
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$subItem tercatat! (+15 XP) ✨'),
                            duration: const Duration(milliseconds: 1200),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  );
                }),
              const SizedBox(height: 14),

              // 6. Tombol Aksi Kapsul: "+ Check-in Cepat"
              if (habitState.habits.isNotEmpty)
                Center(
                  child: HabitKuButton(
                    label: 'Check-in Cepat',
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    onPressed: () => _openAddHabitModal(context, ref),
                  ),
                ),
              const SizedBox(height: 20),

              // 7. Footer Quote Card
              const FooterQuoteCard(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(
    WidgetRef ref, {
    required String label,
    required String filterKey,
    required String activeFilter,
  }) {
    final isActive = filterKey == activeFilter;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: GestureDetector(
        onTap: () {
          ref.read(habitControllerProvider.notifier).setFilter(filterKey);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
          decoration: BoxDecoration(
            color: isActive ? HabitKuColors.emeraldDark : Colors.white,
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(
              color: isActive
                  ? HabitKuColors.emeraldDark
                  : HabitKuColors.borderLight,
              width: 1.0,
            ),
          ),
          child: Text(
            label,
            style: HabitKuTextStyles.meta.copyWith(
              color: isActive ? Colors.white : HabitKuColors.textSecondary,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
