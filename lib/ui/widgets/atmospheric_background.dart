import 'package:flutter/material.dart';

import '../../core/theme/weather_palette.dart';
import '../../data/models/weather_condition.dart';

class AtmosphericBackground extends StatelessWidget {
  const AtmosphericBackground({
    super.key,
    required this.child,
    this.condition,
  });

  final Widget child;
  final WeatherCondition? condition;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final palette = WeatherPalette.resolve(
      condition: condition,
      brightness: brightness,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.gradientColors,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -110,
            right: -80,
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 650),
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.glowPrimary.withValues(
                        alpha: brightness == Brightness.dark ? 0.24 : 0.22,
                      ),
                      palette.glowPrimary.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -90,
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 650),
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.glowSecondary.withValues(
                        alpha: brightness == Brightness.dark ? 0.16 : 0.18,
                      ),
                      palette.glowSecondary.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
