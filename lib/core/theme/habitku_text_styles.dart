import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'habitku_colors.dart';

/// Skala Tipografi resmi HabitKu menggunakan Google Fonts Plus Jakarta Sans.
class HabitKuTextStyles {
  // Sapaan Utama: "Selamat Pagi, Elena ☀️"
  static TextStyle greeting = GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: HabitKuColors.textPrimary,
    letterSpacing: -0.3,
    height: 1.25,
  );

  // Judul Seksi: "Ritual Hari Ini", "Kelola Kebiasaan"
  static TextStyle sectionTitle = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    color: HabitKuColors.textPrimary,
    letterSpacing: -0.2,
  );

  // Judul Kartu Hero: "Energi Kamu Hari Ini"
  static TextStyle heroTitle = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: -0.1,
  );

  // Angka Besar Donut Gauge: "68%"
  static TextStyle gaugeBigNumber = GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: Colors.white,
    letterSpacing: -0.5,
  );

  // Sub-label Donut Gauge: "Tingkat Energi" (Bebas Tabrakan)
  static TextStyle gaugeSublabel = GoogleFonts.plusJakartaSans(
    fontSize: 8.5,
    fontWeight: FontWeight.w500,
    color: HabitKuColors.mintAccent,
    letterSpacing: -0.1,
  );

  // Judul Habit: "Ketenangan Pagi", "Minum Infus Kammil"
  static TextStyle habitTitle = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: HabitKuColors.textPrimary,
  );

  // Tag Kategori Kapital: "KESEGARAN SPIRITUAL", "HIDRASI"
  static TextStyle categoryTag(Color color) => GoogleFonts.plusJakartaSans(
    fontSize: 9,
    fontWeight: FontWeight.w800,
    color: color,
    letterSpacing: 0.8,
  );

  // Metadata Waktu & Jumlah: "15 menit • ☀️ Pagi"
  static TextStyle meta = GoogleFonts.plusJakartaSans(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: HabitKuColors.textSecondary,
  );

  // Deskripsi Body / Subtitle: "Salat dhuha • Dzikir • Doa"
  static TextStyle body = GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: HabitKuColors.textSecondary,
    height: 1.35,
  );

  // Teks Tanggal Kalender (SEN, SEL, etc.)
  static TextStyle calendarDayLabel = GoogleFonts.plusJakartaSans(
    fontSize: 9,
    fontWeight: FontWeight.w600,
    color: HabitKuColors.textSecondary,
  );

  static TextStyle calendarDayNumber = GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: HabitKuColors.textPrimary,
  );

  // Bilah Navigasi Bawah
  static TextStyle navActive = GoogleFonts.plusJakartaSans(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: HabitKuColors.emeraldDark,
  );

  static TextStyle navInactive = GoogleFonts.plusJakartaSans(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: HabitKuColors.textSecondary,
  );
}
