import 'package:flutter/material.dart';
import '../theme/habitku_colors.dart';
import '../theme/habitku_text_styles.dart';

/// Tombol Kapsul Primer HabitKu ("+ Check-in Cepat")
class HabitKuButton extends StatelessWidget {
  final String label;
  final Widget? icon;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color textColor;
  final double height;
  final EdgeInsetsGeometry padding;

  const HabitKuButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.backgroundColor = HabitKuColors.emeraldDark,
    this.textColor = Colors.white,
    this.height = 44.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 24.0),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 2,
          shadowColor: HabitKuColors.emeraldDark.withOpacity(0.25),
          padding: padding,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: HabitKuTextStyles.meta.copyWith(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
