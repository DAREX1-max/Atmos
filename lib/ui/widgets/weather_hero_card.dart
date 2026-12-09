import 'package:flutter/material.dart';

import '../../core/theme/atmos_theme.dart';
import '../../core/utils/weather_formatters.dart';
import '../../data/models/weather_bundle.dart';
import 'weather_icon_painter.dart';

class WeatherHeroCard extends StatelessWidget {
  const WeatherHeroCard({
    super.key,
    required this.bundle,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final WeatherBundle bundle;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final current = bundle.current;
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark ? 0.25 : 0.06,
            ),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (bundle.isFromDeviceLocation) ...[
                          Icon(
                            Icons.near_me_rounded,
                            size: 16,
                            color: colors.accent,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            current.location.name,
                            style: textTheme.headlineMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (current.location.shortSubtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        current.location.shortSubtitle,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      WeatherFormatters.formatCityClock(
                        current.timestamp,
                        current.timezoneOffsetSeconds,
                      ),
                      style: textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: onToggleFavorite,
                tooltip: isFavorite
                    ? 'Remove from favorite cities'
                    : 'Save to favorite cities',
                style: IconButton.styleFrom(
                  backgroundColor: colors.pillBackground,
                  foregroundColor:
                      isFavorite ? const Color(0xFFEF4444) : colors.textPrimary,
                ),
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TweenAnimationBuilder<double>(
                      key: ValueKey(
                        '${current.location.storageKey}-${current.temperature}',
                      ),
                      tween: Tween<double>(
                        begin: current.temperature - 3,
                        end: current.temperature,
                      ),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return Text(
                          WeatherFormatters.formatTemp(value),
                          style: textTheme.displayLarge,
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      WeatherFormatters.capitalizeWords(
                        current.condition.description,
                      ),
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Feels like ${WeatherFormatters.formatTemp(current.feelsLike)}  •  '
                      'H:${WeatherFormatters.formatTemp(current.tempMax, showUnit: false)}  '
                      'L:${WeatherFormatters.formatTemp(current.tempMin, showUnit: false)}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedWeatherIcon(
                condition: current.condition,
                size: 104,
              ),
            ],
          ),
          if (current.sunrise != null && current.sunset != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: colors.pillBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SunChip(
                    icon: Icons.wb_twilight_rounded,
                    label: 'Sunrise',
                    value: WeatherFormatters.formatTimeOfDay(
                      current.sunrise!,
                      current.timezoneOffsetSeconds,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 20,
                    color: colors.cardBorder,
                  ),
                  _SunChip(
                    icon: Icons.nights_stay_outlined,
                    label: 'Sunset',
                    value: WeatherFormatters.formatTimeOfDay(
                      current.sunset!,
                      current.timezoneOffsetSeconds,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SunChip extends StatelessWidget {
  const _SunChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: colors.accent),
        const SizedBox(width: 8),
        Text('$label ', style: textTheme.bodyMedium),
        Text(
          value,
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
