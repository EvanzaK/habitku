import 'package:flutter/material.dart';

/// Single Source of Truth (SSOT) untuk seluruh warna aplikasi HabitKu.
/// Terkunci persis 1:1 sesuai STYLEGUIDE.md & prototipe preview.html.
class HabitKuColors {
  // Brand & Kanvas Utama
  static const Color canvasBg = Color(0xFFFAFBF9);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color emeraldDark = Color(0xFF144D42);
  static const Color heroBgStart = Color(0xFF12483E);
  static const Color heroBgEnd = Color(0xFF0D372F);
  static const Color mintAccent = Color(0xFF6EE7B7);
  static const Color checkGreen = Color(0xFF2D9F6F);
  static const Color borderLight = Color(0xFFE5ECE8);
  static const Color pillInactive = Color(0xFFE9EFEB);

  // Tipografi & Teks
  static const Color textPrimary = Color(0xFF132238);
  static const Color textSecondary = Color(0xFF5C7184);
  static const Color textMuted = Color(0xFF8C9BA8);

  // Kategori 1: Kesegaran Spiritual (Masjid/Dhuha)
  static const Color spiritualCardBg = Color(0xFFF4FAF7);
  static const Color spiritualBorder = Color(0xFFDCEEE7);
  static const Color spiritualIconBg = Color(0xFFD1F2E6);
  static const Color spiritualAccent = Color(0xFF1B6A56);

  // Kategori 2: Hidrasi (Air/Minum)
  static const Color hydrationCardBg = Color(0xFFF0F9FF);
  static const Color hydrationBorder = Color(0xFFE0F2FE);
  static const Color hydrationIconBg = Color(0xFFE0F2FE);
  static const Color hydrationAccent = Color(0xFF0284C7);

  // Kategori 3: Gerak Aktif (Jalan/Olahraga)
  static const Color fitnessCardBg = Color(0xFFFFF8F5);
  static const Color fitnessBorder = Color(0xFFFED7AA);
  static const Color fitnessIconBg = Color(0xFFFFEDD5);
  static const Color fitnessAccent = Color(0xFFEA580C);

  // Kategori 4: Refleksi (Jurnal Syukur)
  static const Color reflectionCardBg = Color(0xFFFBF9FE);
  static const Color reflectionBorder = Color(0xFFDDD6FE);
  static const Color reflectionIconBg = Color(0xFFEDE9FE);
  static const Color reflectionAccent = Color(0xFF7C3AED);

  // Kategori 5: Literasi (Buku Inspirasi)
  static const Color literacyCardBg = Color(0xFFFFF8F8);
  static const Color literacyBorder = Color(0xFFFECDD3);
  static const Color literacyIconBg = Color(0xFFFFE4E6);
  static const Color literacyAccent = Color(0xFFE11D48);

  // Kategori 6: Jeda / Relaksasi (Timer Jeda Santai)
  static const Color relaxationCardBg = Color(0xFFF2FAF6);
  static const Color relaxationBorder = Color(0xFFD1FAE5);
  static const Color relaxationIconBg = Color(0xFFD1FAE5);
  static const Color relaxationAccent = Color(0xFF059669);

  // Kategori 7: Break Bad Habit (Bebas Scrolling)
  static const Color breakHabitCardBg = Color(0xFFF2FAF6);
  static const Color breakHabitBorder = Color(0xFFA7F3D0);
  static const Color breakHabitIconBg = Color(0xFFD1FAE5);
  static const Color breakHabitAccent = Color(0xFF059669);
}
