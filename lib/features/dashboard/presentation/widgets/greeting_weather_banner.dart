import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Sapaan Waktu Adaptif ("Selamat Pagi / Siang / Malam, [Nama] ☀️") dan Kapsul Cuaca Dinamis
class GreetingWeatherBanner extends StatelessWidget {
  final String userName;
  final String city;
  final String temperature;
  final String weatherStatus;
  final String emoji;
  final VoidCallback? onWeatherTap;

  const GreetingWeatherBanner({
    super.key,
    this.userName = 'Kamu',
    this.city = 'Semarang',
    this.temperature = '28°C',
    this.weatherStatus = 'Cerah berawan',
    this.emoji = '☀️',
    this.onWeatherTap,
  });

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) {
      return 'Selamat Pagi,\n$userName ☀️';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang,\n$userName 🌤️';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore,\n$userName 🌇';
    } else {
      return 'Selamat Malam,\n$userName 🌙';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Greeting Text Berdasarkan Waktu Nyata
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getTimeGreeting(),
                  style: HabitKuTextStyles.greeting,
                ),
                const SizedBox(height: 4),
                Text(
                  'Hari baru, kesempatan baru untuk jadi versi terbaik dirimu!',
                  style: HabitKuTextStyles.body.copyWith(
                    fontSize: 11,
                    color: HabitKuColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Weather Floating Pill Widget (Dapat Diketuk untuk Segarkan Lokasi / Cuaca)
          GestureDetector(
            onTap: onWeatherTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: HabitKuColors.borderLight, width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: HabitKuColors.emeraldDark.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$city, $temperature',
                        style: HabitKuTextStyles.meta.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: HabitKuColors.textPrimary,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        weatherStatus,
                        style: HabitKuTextStyles.meta.copyWith(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w400,
                          color: HabitKuColors.textSecondary,
                        ),
                      ),
                    ],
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
