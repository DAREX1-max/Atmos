import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Custom vector Atmos brand logo (atmospheric badge + sun + sculpted cloud + wind arc).
class AtmosLogo extends StatelessWidget {
  const AtmosLogo({
    super.key,
    this.size = 48,
    this.showBadge = true,
  });

  final double size;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: AtmosLogoPainter(showBadge: showBadge),
    );
  }
}

class AtmosLogoPainter extends CustomPainter {
  const AtmosLogoPainter({
    this.showBadge = true,
    this.foregroundScale = 1.0,
  });

  final bool showBadge;
  final double foregroundScale;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s * 0.5, s * 0.5);

    if (showBadge) {
      final badgeRect = Rect.fromLTWH(0, 0, s, s);
      final rrect = RRect.fromRectAndRadius(
        badgeRect,
        Radius.circular(s * 0.24),
      );
      final bgPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A1931),
            Color(0xFF0F4C81),
            Color(0xFF1E88E5),
          ],
        ).createShader(badgeRect);
      canvas.drawRRect(rrect, bgPaint);

      // Subtle atmospheric rim highlight
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.015
        ..color = Colors.white.withValues(alpha: 0.16);
      canvas.drawRRect(rrect.deflate(s * 0.008), rimPaint);
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(foregroundScale);
    canvas.translate(-center.dx, -center.dy);

    // Subtle orbital atmosphere ring
    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.026
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [
          const Color(0xFF38BDF8).withValues(alpha: 0.05),
          const Color(0xFF38BDF8).withValues(alpha: 0.55),
          const Color(0xFF7DD3FC).withValues(alpha: 0.15),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: s * 0.36));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: s * 0.36),
      math.pi * 0.12,
      math.pi * 0.85,
      false,
      orbitPaint,
    );

    // Sun glow
    final sunCenter = Offset(s * 0.62, s * 0.38);
    final sunRadius = s * 0.155;
    final sunGlow = Paint()
      ..color = const Color(0xFFFBBF24).withValues(alpha: 0.36)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.075);
    canvas.drawCircle(sunCenter, sunRadius * 1.45, sunGlow);

    // Sun orb
    final sunPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.35),
        colors: [
          Color(0xFFFEF08A),
          Color(0xFFFBBF24),
          Color(0xFFF59E0B),
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius));
    canvas.drawCircle(sunCenter, sunRadius, sunPaint);

    // Sculpted cloud
    final cloudWidth = s * 0.54;
    final cloudHeight = cloudWidth * 0.54;
    final left = s * 0.45 - cloudWidth * 0.5;
    final bottom = s * 0.66;

    final cloudPath = Path()
      ..moveTo(left + cloudWidth * 0.22, bottom)
      ..lineTo(left + cloudWidth * 0.80, bottom)
      ..arcToPoint(
        Offset(left + cloudWidth * 0.82, bottom - cloudHeight * 0.48),
        radius: Radius.circular(cloudHeight * 0.25),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + cloudWidth * 0.45, bottom - cloudHeight * 0.86),
        radius: Radius.circular(cloudHeight * 0.32),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + cloudWidth * 0.16, bottom - cloudHeight * 0.46),
        radius: Radius.circular(cloudHeight * 0.28),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + cloudWidth * 0.22, bottom),
        radius: Radius.circular(cloudHeight * 0.23),
        clockwise: false,
      )
      ..close();

    final cloudShadow = Paint()
      ..color = const Color(0xFF061224).withValues(alpha: 0.30)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.032);
    canvas.drawPath(cloudPath.shift(Offset(0, s * 0.025)), cloudShadow);

    final cloudPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFE0F2FE),
        ],
      ).createShader(
        Rect.fromLTWH(left, bottom - cloudHeight, cloudWidth, cloudHeight),
      );
    canvas.drawPath(cloudPath, cloudPaint);

    // Sleek breeze highlight line under cloud
    final breezePaint = Paint()
      ..color = const Color(0xFF7DD3FC).withValues(alpha: 0.85)
      ..strokeWidth = s * 0.028
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(s * 0.31, s * 0.74),
      Offset(s * 0.63, s * 0.74),
      breezePaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant AtmosLogoPainter oldDelegate) {
    return oldDelegate.showBadge != showBadge ||
        oldDelegate.foregroundScale != foregroundScale;
  }
}
