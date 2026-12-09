import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models/weather_condition.dart';

class AnimatedWeatherIcon extends StatefulWidget {
  const AnimatedWeatherIcon({
    super.key,
    required this.condition,
    this.size = 96,
    this.animate = true,
  });

  final WeatherCondition condition;
  final double size;
  final bool animate;

  @override
  State<AnimatedWeatherIcon> createState() => _AnimatedWeatherIconState();
}

class _AnimatedWeatherIconState extends State<AnimatedWeatherIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AnimatedWeatherIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final shouldAnimate =
        widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final offset = widget.animate
            ? math.sin(_controller.value * math.pi) * (widget.size * 0.03)
            : 0.0;
        return Transform.translate(
          offset: Offset(0, -offset),
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: WeatherIconPainter(
              condition: widget.condition,
              pulse: _controller.value,
              isDark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        );
      },
    );
  }
}

class WeatherIconPainter extends CustomPainter {
  const WeatherIconPainter({
    required this.condition,
    this.pulse = 0.5,
    this.isDark = false,
  });

  final WeatherCondition condition;
  final double pulse;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    switch (condition.type) {
      case WeatherConditionType.clear:
        if (condition.isNight) {
          _drawMoonAndStars(canvas, s, Offset(s * 0.5, s * 0.5), s * 0.34);
        } else {
          _drawSun(canvas, Offset(s * 0.5, s * 0.5), s * 0.25);
        }
      case WeatherConditionType.partlyCloudy:
        if (condition.isNight) {
          _drawMoonAndStars(canvas, s, Offset(s * 0.62, s * 0.34), s * 0.20);
        } else {
          _drawSun(canvas, Offset(s * 0.64, s * 0.34), s * 0.17);
        }
        _drawCloud(canvas, Offset(s * 0.45, s * 0.56), s * 0.70, bright: true);
      case WeatherConditionType.cloudy:
        _drawCloud(
          canvas,
          Offset(s * 0.56, s * 0.42),
          s * 0.58,
          bright: false,
        );
        _drawCloud(canvas, Offset(s * 0.42, s * 0.58), s * 0.72, bright: true);
      case WeatherConditionType.drizzle:
        _drawCloud(canvas, Offset(s * 0.50, s * 0.44), s * 0.72, bright: false);
        _drawRainDrops(canvas, s, count: 3, heavy: false);
      case WeatherConditionType.rain:
        _drawCloud(canvas, Offset(s * 0.50, s * 0.42), s * 0.74, bright: false);
        _drawRainDrops(canvas, s, count: 4, heavy: true);
      case WeatherConditionType.thunderstorm:
        _drawCloud(canvas, Offset(s * 0.50, s * 0.40), s * 0.74, storm: true);
        _drawLightning(canvas, s);
      case WeatherConditionType.snow:
        _drawCloud(canvas, Offset(s * 0.50, s * 0.42), s * 0.72, bright: true);
        _drawSnowflakes(canvas, s);
      case WeatherConditionType.mist:
        _drawCloud(canvas, Offset(s * 0.50, s * 0.42), s * 0.66, bright: false);
        _drawMistLines(canvas, s);
    }
  }

  void _drawSun(Canvas canvas, Offset center, double radius) {
    final glowPaint = Paint()
      ..color = const Color(0xFFF59E0B).withValues(alpha: 0.22 + pulse * 0.1)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.65);
    canvas.drawCircle(center, radius * 1.45, glowPaint);

    final rayPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..strokeWidth = radius * 0.14
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) + (pulse * 0.08);
      final inner = Offset(
        center.dx + math.cos(angle) * radius * 1.28,
        center.dy + math.sin(angle) * radius * 1.28,
      );
      final outer = Offset(
        center.dx + math.cos(angle) * radius * 1.62,
        center.dy + math.sin(angle) * radius * 1.62,
      );
      canvas.drawLine(inner, outer, rayPaint);
    }

    final sunPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: const [Color(0xFFFEF08A), Color(0xFFF59E0B)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, sunPaint);
  }

  void _drawMoonAndStars(
    Canvas canvas,
    double size,
    Offset center,
    double radius,
  ) {
    final glowPaint = Paint()
      ..color = const Color(0xFFA5B4FC).withValues(alpha: 0.25)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.6);
    canvas.drawCircle(center, radius * 1.15, glowPaint);

    final moonPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final cutoutPath = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(radius * 0.42, -radius * 0.24),
          radius: radius * 0.85,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, moonPath, cutoutPath);

    final moonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE0E7FF), Color(0xFF818CF8)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(crescent, moonPaint);

    final starPaint = Paint()
      ..color = const Color(0xFFE0E7FF).withValues(alpha: 0.85);
    canvas.drawCircle(
      center + Offset(radius * 0.95, -radius * 0.72),
      size * 0.022,
      starPaint,
    );
    canvas.drawCircle(
      center + Offset(-radius * 1.05, radius * 0.55),
      size * 0.016,
      starPaint,
    );
  }

  void _drawCloud(
    Canvas canvas,
    Offset center,
    double width, {
    bool bright = true,
    bool storm = false,
  }) {
    final h = width * 0.54;
    final left = center.dx - width / 2;
    final bottom = center.dy + h * 0.35;

    final path = Path()
      ..moveTo(left + width * 0.22, bottom)
      ..lineTo(left + width * 0.80, bottom)
      ..arcToPoint(
        Offset(left + width * 0.82, bottom - h * 0.48),
        radius: Radius.circular(h * 0.25),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + width * 0.45, bottom - h * 0.85),
        radius: Radius.circular(h * 0.32),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + width * 0.16, bottom - h * 0.46),
        radius: Radius.circular(h * 0.28),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + width * 0.22, bottom),
        radius: Radius.circular(h * 0.23),
        clockwise: false,
      )
      ..close();

    final colors = storm
        ? [const Color(0xFF64748B), const Color(0xFF334155)]
        : bright
            ? (isDark
                ? [const Color(0xFFF1F5F9), const Color(0xFFCBD5E1)]
                : [const Color(0xFFFFFFFF), const Color(0xFFE2E8F0)])
            : (isDark
                ? [const Color(0xFF94A3B8), const Color(0xFF64748B)]
                : [const Color(0xFFE2E8F0), const Color(0xFF94A3B8)]);

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: isDark ? 0.24 : 0.08)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 0.06);
    canvas.drawPath(path.shift(Offset(0, width * 0.03)), shadowPaint);

    final cloudPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(Rect.fromLTWH(left, bottom - h, width, h));
    canvas.drawPath(path, cloudPaint);
  }

  void _drawRainDrops(
    Canvas canvas,
    double size, {
    required int count,
    required bool heavy,
  }) {
    final paint = Paint()
      ..color = heavy ? const Color(0xFF38BDF8) : const Color(0xFF7DD3FC)
      ..strokeWidth = size * (heavy ? 0.045 : 0.035)
      ..strokeCap = StrokeCap.round;

    final startX = size * 0.30;
    final spacing = (size * 0.42) / math.max(1, count - 1);
    for (var i = 0; i < count; i++) {
      final x = startX + i * spacing;
      final yOffset = (i.isEven ? 0.0 : 0.06) * size;
      final topY = size * 0.66 + yOffset;
      final len = size * (heavy ? 0.16 : 0.11);
      canvas.drawLine(
        Offset(x, topY),
        Offset(x - size * 0.04, topY + len),
        paint,
      );
    }
  }

  void _drawLightning(Canvas canvas, double size) {
    final bolt = Path()
      ..moveTo(size * 0.54, size * 0.56)
      ..lineTo(size * 0.43, size * 0.73)
      ..lineTo(size * 0.52, size * 0.73)
      ..lineTo(size * 0.45, size * 0.90)
      ..lineTo(size * 0.62, size * 0.68)
      ..lineTo(size * 0.52, size * 0.68)
      ..close();

    final glow = Paint()
      ..color = const Color(0xFFFACC15).withValues(alpha: 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size * 0.05);
    canvas.drawPath(bolt, glow);

    final fill = Paint()..color = const Color(0xFFFDE047);
    canvas.drawPath(bolt, fill);
  }

  void _drawSnowflakes(Canvas canvas, double size) {
    final paint = Paint()
      ..color = isDark ? const Color(0xFFE0F2FE) : const Color(0xFF38BDF8);
    final positions = [
      Offset(size * 0.33, size * 0.72),
      Offset(size * 0.50, size * 0.79),
      Offset(size * 0.67, size * 0.71),
      Offset(size * 0.42, size * 0.87),
      Offset(size * 0.60, size * 0.86),
    ];
    for (final p in positions) {
      canvas.drawCircle(p, size * 0.032, paint);
    }
  }

  void _drawMistLines(Canvas canvas, double size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white : const Color(0xFF64748B))
          .withValues(alpha: 0.55)
      ..strokeWidth = size * 0.045
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size * 0.22, size * 0.68),
      Offset(size * 0.78, size * 0.68),
      paint,
    );
    canvas.drawLine(
      Offset(size * 0.28, size * 0.79),
      Offset(size * 0.72, size * 0.79),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant WeatherIconPainter oldDelegate) {
    return oldDelegate.condition.id != condition.id ||
        oldDelegate.condition.iconCode != condition.iconCode ||
        oldDelegate.pulse != pulse ||
        oldDelegate.isDark != isDark;
  }
}

