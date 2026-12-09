import 'package:flutter/material.dart';

import '../../core/theme/atmos_theme.dart';
import '../../core/utils/weather_formatters.dart';
import '../../data/models/forecast_item.dart';
import 'weather_icon_painter.dart';

class HourlyForecastStrip extends StatelessWidget {
  const HourlyForecastStrip({
    super.key,
    required this.items,
    required this.timezoneOffsetSeconds,
  });

  final List<ForecastItem> items;
  final int timezoneOffsetSeconds;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Icon(Icons.schedule_rounded, size: 16, color: colors.accent),
                const SizedBox(width: 6),
                Text('HOURLY FORECAST (3H INTERVALS)', style: textTheme.labelMedium),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Text(
                'Hourly intervals are currently unavailable.',
                style: textTheme.bodyMedium,
              ),
            )
          else
            SizedBox(
              height: 164,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isNext = index == 0;
                  final rainPct = (item.precipitationProbability * 100).round();

                  return Container(
                    width: 82,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isNext
                          ? colors.accent.withValues(alpha: 0.14)
                          : colors.pillBackground,
                      borderRadius: BorderRadius.circular(18),
                      border: isNext
                          ? Border.all(
                              color: colors.accent.withValues(alpha: 0.45),
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          WeatherFormatters.formatHourLabel(
                            item.timestamp,
                            timezoneOffsetSeconds,
                          ),
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        AnimatedWeatherIcon(
                          condition: item.condition,
                          size: 34,
                          animate: false,
                        ),
                        if (rainPct >= 10)
                          Text(
                            '$rainPct%',
                            style: textTheme.labelMedium?.copyWith(
                              fontSize: 11,
                              color: colors.accent,
                            ),
                          )
                        else
                          const SizedBox(height: 14),
                        Text(
                          WeatherFormatters.formatTemp(item.temperature),
                          style: textTheme.titleMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
