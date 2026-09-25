import 'package:flutter/material.dart';
import '../../../../core/theme/habitku_colors.dart';
import '../../../../core/theme/habitku_text_styles.dart';

/// Kartu Mutiara Kata Refleksi di Bagian Bawah Dashboard
class FooterQuoteCard extends StatelessWidget {
  final String quote;

  const FooterQuoteCard({
    super.key,
    this.quote = '“Bukan tentang seberapa cepat, tapi seberapa konsisten kamu melangkah.”',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7F5).withOpacity(0.9),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: HabitKuColors.borderLight,
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          const Text(
            '🍃',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              quote,
              style: HabitKuTextStyles.body.copyWith(
                color: HabitKuColors.emeraldDark.withOpacity(0.9),
                fontSize: 10.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Wave Vector
          CustomPaint(
            size: const Size(32, 14),
            painter: _WaveLinePainter(
              color: HabitKuColors.emeraldDark.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveLinePainter extends CustomPainter {
  final Color color;

  _WaveLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height / 2)
      ..quadraticBezierTo(
          size.width * 0.25, 0, size.width * 0.5, size.height / 2)
      ..quadraticBezierTo(
          size.width * 0.75, size.height, size.width, size.height / 2);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
