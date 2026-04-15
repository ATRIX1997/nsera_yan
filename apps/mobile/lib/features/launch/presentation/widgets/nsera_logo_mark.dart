import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/brand_colors.dart';

/// Emblème N'Sera : bouclier + repère (protection & trajet), avec halo animé.
class NseraLogoMark extends StatelessWidget {
  const NseraLogoMark({
    super.key,
    required this.pulse,
    this.size = 120,
  });

  final Animation<double> pulse;
  final double size;

  @override
  Widget build(BuildContext context) {
    final box = size * 1.35;
    return SizedBox(
      width: box,
      height: box,
      child: AnimatedBuilder(
        animation: pulse,
        builder: (context, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(box, box),
                painter: _NseraMarkPainter(pulse: pulse.value),
              ),
              Icon(
                Icons.near_me_rounded,
                size: size * 0.28,
                color: Colors.white.withValues(alpha: 0.95),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NseraMarkPainter extends CustomPainter {
  _NseraMarkPainter({required this.pulse});

  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.38;

    final haloR = r + 8 + pulse * 14;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          BrandColors.accentBright.withValues(alpha: 0.35 * (1 - pulse * 0.4)),
          BrandColors.primaryLight.withValues(alpha: 0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: haloR));
    canvas.drawCircle(c, haloR, haloPaint);

    final shieldPath = _shieldPath(c, r);
    final shieldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          BrandColors.primaryLight,
          BrandColors.primary,
          BrandColors.primaryDeep,
        ],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawPath(shieldPath, shieldPaint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: 0.35);
    canvas.drawPath(shieldPath, strokePaint);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = BrandColors.accentBright.withValues(alpha: 0.9);
    canvas.drawArc(
      Rect.fromCircle(center: c.translate(0, r * 0.08), radius: r * 0.55),
      -math.pi * 0.85,
      math.pi * 0.75,
      false,
      arcPaint,
    );
  }

  Path _shieldPath(Offset center, double radius) {
    final w = radius * 0.95;
    final h = radius * 1.15;
    final top = center.dy - h * 0.85;
    final path = Path()
      ..moveTo(center.dx, top)
      ..quadraticBezierTo(center.dx + w, top + h * 0.15, center.dx + w * 0.88, top + h * 0.45)
      ..quadraticBezierTo(center.dx + w * 0.55, top + h * 1.05, center.dx, top + h)
      ..quadraticBezierTo(center.dx - w * 0.55, top + h * 1.05, center.dx - w * 0.88, top + h * 0.45)
      ..quadraticBezierTo(center.dx - w, top + h * 0.15, center.dx, top)
      ..close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _NseraMarkPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}
