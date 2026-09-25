import 'package:flutter/material.dart';

/// Model Kategori Kustom Tambahan (Dibuat Secara Manual oleh Pengguna)
class CustomCategory {
  final String name;
  final String emoji;
  final int colorValue;

  const CustomCategory({
    required this.name,
    this.emoji = '🏷️',
    this.colorValue = 0xFF144D42,
  });

  Color get accent => Color(colorValue);
  Color get cardBg => Color(colorValue).withOpacity(0.08);
  Color get iconBg => Color(colorValue).withOpacity(0.14);
  Color get border => Color(colorValue).withOpacity(0.25);

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'emoji': emoji,
      'colorValue': colorValue,
    };
  }

  factory CustomCategory.fromJson(Map<String, dynamic> json) {
    return CustomCategory(
      name: json['name'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '🏷️',
      colorValue: json['colorValue'] as int? ?? 0xFF144D42,
    );
  }
}
