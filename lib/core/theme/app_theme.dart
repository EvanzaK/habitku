import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'habitku_colors.dart';

/// Konfigurasi ThemeData resmi HabitKu
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: HabitKuColors.canvasBg,
      primaryColor: HabitKuColors.emeraldDark,
      cardColor: HabitKuColors.cardBg,
      colorScheme: const ColorScheme.light(
        primary: HabitKuColors.emeraldDark,
        secondary: HabitKuColors.mintAccent,
        surface: HabitKuColors.cardBg,
        onPrimary: Colors.white,
        onSurface: HabitKuColors.textPrimary,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: HabitKuColors.textPrimary,
        displayColor: HabitKuColors.textPrimary,
      ),
      dividerTheme: const DividerThemeData(
        color: HabitKuColors.borderLight,
        thickness: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: HabitKuColors.canvasBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
    );
  }
}
