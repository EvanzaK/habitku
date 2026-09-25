import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';

/// Kategori Kebiasaan di HabitKu dengan Trio Warna Pastel Resmi
enum HabitCategory {
  spiritual,
  hydration,
  fitness,
  reflection,
  literacy,
  relaxation;

  String get displayName {
    switch (this) {
      case HabitCategory.spiritual:
        return 'KESEGARAN SPIRITUAL';
      case HabitCategory.hydration:
        return 'HIDRASI';
      case HabitCategory.fitness:
        return 'GERAK AKTIF';
      case HabitCategory.reflection:
        return 'REFLEKSI';
      case HabitCategory.literacy:
        return 'LITERASI';
      case HabitCategory.relaxation:
        return 'JEDA SANTAI';
    }
  }

  String get emoji {
    switch (this) {
      case HabitCategory.spiritual:
        return '🕌';
      case HabitCategory.hydration:
        return '💧';
      case HabitCategory.fitness:
        return '🏃';
      case HabitCategory.reflection:
        return '📖';
      case HabitCategory.literacy:
        return '📚';
      case HabitCategory.relaxation:
        return '🎭';
    }
  }

  Color get cardBg {
    switch (this) {
      case HabitCategory.spiritual:
        return HabitKuColors.spiritualCardBg;
      case HabitCategory.hydration:
        return HabitKuColors.hydrationCardBg;
      case HabitCategory.fitness:
        return HabitKuColors.fitnessCardBg;
      case HabitCategory.reflection:
        return HabitKuColors.reflectionCardBg;
      case HabitCategory.literacy:
        return HabitKuColors.literacyCardBg;
      case HabitCategory.relaxation:
        return HabitKuColors.relaxationCardBg;
    }
  }

  Color get border {
    switch (this) {
      case HabitCategory.spiritual:
        return HabitKuColors.spiritualBorder;
      case HabitCategory.hydration:
        return HabitKuColors.hydrationBorder;
      case HabitCategory.fitness:
        return HabitKuColors.fitnessBorder;
      case HabitCategory.reflection:
        return HabitKuColors.reflectionBorder;
      case HabitCategory.literacy:
        return HabitKuColors.literacyBorder;
      case HabitCategory.relaxation:
        return HabitKuColors.relaxationBorder;
    }
  }

  Color get iconBg {
    switch (this) {
      case HabitCategory.spiritual:
        return HabitKuColors.spiritualIconBg;
      case HabitCategory.hydration:
        return HabitKuColors.hydrationIconBg;
      case HabitCategory.fitness:
        return HabitKuColors.fitnessIconBg;
      case HabitCategory.reflection:
        return HabitKuColors.reflectionIconBg;
      case HabitCategory.literacy:
        return HabitKuColors.literacyIconBg;
      case HabitCategory.relaxation:
        return HabitKuColors.relaxationIconBg;
    }
  }

  Color get accent {
    switch (this) {
      case HabitCategory.spiritual:
        return HabitKuColors.spiritualAccent;
      case HabitCategory.hydration:
        return HabitKuColors.hydrationAccent;
      case HabitCategory.fitness:
        return HabitKuColors.fitnessAccent;
      case HabitCategory.reflection:
        return HabitKuColors.reflectionAccent;
      case HabitCategory.literacy:
        return HabitKuColors.literacyAccent;
      case HabitCategory.relaxation:
        return HabitKuColors.relaxationAccent;
    }
  }
}
