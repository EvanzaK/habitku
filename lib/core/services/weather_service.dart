import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// State cuaca & lokasi real-time di HabitKu
class WeatherState {
  final String city;
  final String temperature;
  final String weatherStatus;
  final String emoji;
  final bool isLoading;
  final String? errorMessage;
  final DateTime lastUpdated;

  const WeatherState({
    this.city = 'Semarang',
    this.temperature = '28°C',
    this.weatherStatus = 'Cerah berawan',
    this.emoji = '☀️',
    this.isLoading = false,
    this.errorMessage,
    required this.lastUpdated,
  });

  WeatherState copyWith({
    String? city,
    String? temperature,
    String? weatherStatus,
    String? emoji,
    bool? isLoading,
    String? errorMessage,
    DateTime? lastUpdated,
  }) {
    return WeatherState(
      city: city ?? this.city,
      temperature: temperature ?? this.temperature,
      weatherStatus: weatherStatus ?? this.weatherStatus,
      emoji: emoji ?? this.emoji,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class WeatherNotifier extends StateNotifier<WeatherState> {
  WeatherNotifier() : super(WeatherState(lastUpdated: DateTime.now())) {
    fetchRealtimeWeather();
  }

  /// Ambil lokasi otomatis via IP dan cuaca langsung dari Open-Meteo API
  Future<void> fetchRealtimeWeather() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      // 1. Deteksi Kota & Koordinat Real-Time via IP Geolocation (Bebas izin pop-up browser)
      String detectedCity = state.city;
      double latitude = -6.9931; // Default Semarang
      double longitude = 110.4208;

      try {
        final geoResponse = await http.get(
          Uri.parse('https://ipwho.is/'),
        ).timeout(const Duration(seconds: 4));

        if (geoResponse.statusCode == 200) {
          final geoJson = jsonDecode(geoResponse.body);
          if (geoJson['success'] == true || geoJson['city'] != null) {
            detectedCity = geoJson['city'] ?? detectedCity;
            latitude = (geoJson['latitude'] as num?)?.toDouble() ?? latitude;
            longitude = (geoJson['longitude'] as num?)?.toDouble() ?? longitude;
          }
        }
      } catch (_) {
        // Fallback jika IP lookup terhambat
      }

      // 2. Ambil Cuaca Real-Time dari Open-Meteo API (100% Gratis & Open-Access)
      final weatherUrl = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current=temperature_2m,weather_code',
      );

      final weatherResponse = await http.get(weatherUrl).timeout(const Duration(seconds: 4));

      if (weatherResponse.statusCode == 200) {
        final weatherJson = jsonDecode(weatherResponse.body);
        final current = weatherJson['current'];
        if (current != null) {
          final tempNum = (current['temperature_2m'] as num?)?.round() ?? 28;
          final weatherCode = (current['weather_code'] as num?)?.toInt() ?? 1;

          final weatherInfo = _mapWeatherCode(weatherCode);

          state = state.copyWith(
            city: detectedCity,
            temperature: '$tempNum°C',
            weatherStatus: weatherInfo.$1,
            emoji: weatherInfo.$2,
            isLoading: false,
            lastUpdated: DateTime.now(),
          );
          return;
        }
      }

      // Jika gagal dari server, tetap gunakan data aman
      state = state.copyWith(
        city: detectedCity,
        isLoading: false,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        lastUpdated: DateTime.now(),
      );
    }
  }

  /// Pilihan manual kota jika pengguna ingin mengganti lokasi cuaca
  Future<void> setCustomCity({
    required String cityName,
    required double latitude,
    required double longitude,
  }) async {
    state = state.copyWith(city: cityName, isLoading: true);
    try {
      final weatherUrl = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current=temperature_2m,weather_code',
      );
      final weatherResponse = await http.get(weatherUrl).timeout(const Duration(seconds: 4));

      if (weatherResponse.statusCode == 200) {
        final weatherJson = jsonDecode(weatherResponse.body);
        final current = weatherJson['current'];
        if (current != null) {
          final tempNum = (current['temperature_2m'] as num?)?.round() ?? 28;
          final weatherCode = (current['weather_code'] as num?)?.toInt() ?? 1;
          final weatherInfo = _mapWeatherCode(weatherCode);

          state = state.copyWith(
            temperature: '$tempNum°C',
            weatherStatus: weatherInfo.$1,
            emoji: weatherInfo.$2,
            isLoading: false,
            lastUpdated: DateTime.now(),
          );
          return;
        }
      }
      state = state.copyWith(isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Pemetaan WMO Weather Code ke Bahasa Indonesia dan Emoji
  (String, String) _mapWeatherCode(int code) {
    switch (code) {
      case 0:
        return ('Cerah', '☀️');
      case 1:
      case 2:
        return ('Cerah berawan', '🌤️');
      case 3:
        return ('Berawan', '☁️');
      case 45:
      case 48:
        return ('Berkabut', '🌫️');
      case 51:
      case 53:
      case 55:
        return ('Gerimis', '🌦️');
      case 61:
      case 63:
      case 65:
        return ('Hujan', '🌧️');
      case 80:
      case 81:
      case 82:
        return ('Hujan deras', '🌧️');
      case 95:
      case 96:
      case 99:
        return ('Hujan petir', '⛈️');
      default:
        return ('Cerah berawan', '🌤️');
    }
  }
}

final weatherProvider =
    StateNotifierProvider<WeatherNotifier, WeatherState>((ref) {
  return WeatherNotifier();
});
