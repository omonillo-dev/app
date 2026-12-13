import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Cholpon mark: the morning star rising over the pages of an open book.
/// Same drawing as the website logo (resources/views/components/logo-mark).
class CholponMark extends StatelessWidget {
  const CholponMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _MarkPainter()),
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);

    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 48, 48), const Radius.circular(13)),
      Paint()..color = AppColors.night,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0.75, 0.75, 46.5, 46.5), const Radius.circular(12.25)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.brass.withValues(alpha: 0.35),
    );
    canvas.drawCircle(const Offset(24, 18), 9, Paint()..color = AppColors.brass.withValues(alpha: 0.14));

    final star = Path()
      ..moveTo(24, 6.5)
      ..cubicTo(24.9, 12.9, 26.6, 15.1, 33.5, 17)
      ..cubicTo(26.6, 18.9, 24.9, 21.1, 24, 27.5)
      ..cubicTo(23.1, 21.1, 21.4, 18.9, 14.5, 17)
      ..cubicTo(21.4, 15.1, 23.1, 12.9, 24, 6.5)
      ..close();
    canvas.drawPath(star, Paint()..color = AppColors.brassBright);
    canvas.drawCircle(const Offset(34.5, 9.5), 1.4, Paint()..color = AppColors.brassBright.withValues(alpha: 0.8));

    Paint pagePaint(double alpha, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFFF4F6FA).withValues(alpha: alpha);

    Path page(double y) => Path()
      ..moveTo(9.5, y)
      ..cubicTo(14.3, y - 3, 19.1, y - 3, 24, y)
      ..cubicTo(28.9, y - 3, 33.7, y - 3, 38.5, y);

    canvas.drawPath(page(33.5), pagePaint(1, 2.4));
    canvas.drawPath(page(39), pagePaint(0.45, 2.4));
    canvas.drawLine(const Offset(24, 33.5), const Offset(24, 39), pagePaint(0.7, 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Mark plus "Cholpon / ACADEMY" wordmark.
class CholponLogo extends StatelessWidget {
  const CholponLogo({super.key, this.size = 44, this.light = false});

  final double size;

  /// White wordmark for dark backgrounds.
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cholpon Academy',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CholponMark(size: size),
            SizedBox(width: size * 0.26),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Cholpon',
                  style: TextStyle(
                    fontSize: size * 0.5,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    color: light ? Colors.white : AppColors.ink,
                  ),
                ),
                SizedBox(height: size * 0.08),
                Text(
                  'ACADEMY',
                  style: TextStyle(
                    fontSize: size * 0.2,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: size * 0.075,
                    color: light ? const Color(0xFFD6B45F) : const Color(0xFFA8862F),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
