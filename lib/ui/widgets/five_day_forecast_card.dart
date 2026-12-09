import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/atmos_theme.dart';
import '../../core/utils/weather_formatters.dart';
import '../../data/models/daily_forecast.dart';
import 'weather_icon_painter.dart';

class FiveDayForecastCard extends StatefulWidget {
  const FiveDayForecastCard({
    super.key,
    required this.days,
    required this.cityNowUnix,
    required this.timezoneOffsetSeconds,
  });

  final List<DailyForecast> days;
  final int cityNowUnix;
  final int timezoneOffsetSeconds;

  @override
  State<FiveDayForecastCard> createState() => _FiveDayForecastCardState();
}

class _FiveDayForecastCardState extends State<FiveDayForecastCard> {
  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    if (widget.days.isEmpty) {
      return const SizedBox.shrink();
    }

    var globalMin = widget.days.first.tempMin;
    var globalMax = widget.days.first.tempMax;
    for (final d in widget.days) {
      globalMin = math.min(globalMin, d.tempMin);
      globalMax = math.max(globalMax, d.tempMax);
    }
    final span = math.max(1.0, globalMax - globalMin);
    final cityToday = WeatherFormatters.cityWallClockTime(
      widget.cityNowUnix,
      widget.timezoneOffsetSeconds,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 16, color: colors.accent),
              const SizedBox(width: 6),
              Text('5-DAY FORECAST', style: textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.days.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: colors.cardBorder,
            ),
            itemBuilder: (context, index) {
              final day = widget.days[index];
              final isExpanded = _expandedIndex == index;
              final startFraction = ((day.tempMin - globalMin) / span).clamp(0.0, 1.0);
              final endFraction = ((day.tempMax - globalMin) / span).clamp(0.0, 1.0);
              final rainPct = (day.precipitationProbability * 100).round();

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  setState(() {
                    _expandedIndex = isExpanded ? null : index;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 92,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  WeatherFormatters.formatDayName(
                                    day.date,
                                    cityToday,
                                  ),
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 14.5,
                                  ),
                                ),
                                Text(
                                  WeatherFormatters.formatShortDate(day.date),
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 12,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 56,
                            child: Row(
                              children: [
                                AnimatedWeatherIcon(
                                  condition: day.condition,
                                  size: 30,
                                  animate: false,
                                ),
                                if (rainPct >= 15) ...[
                                  const SizedBox(width: 2),
                                  Text(
                                    '$rainPct%',
                                    style: textTheme.labelMedium?.copyWith(
                                      fontSize: 10.5,
                                      color: colors.accent,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 36,
                            child: Text(
                              WeatherFormatters.formatTemp(
                                day.tempMin,
                                showUnit: false,
                              ),
                              textAlign: TextAlign.right,
                              style: textTheme.bodyLarge?.copyWith(
                                color: colors.textMuted,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _TemperatureRangeBar(
                              start: startFraction,
                              end: endFraction,
                              trackColor: colors.pillBackground,
                              startColor: colors.warmBarStart,
                              endColor: colors.warmBarEnd,
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 38,
                            child: Text(
                              WeatherFormatters.formatTemp(
                                day.tempMax,
                                showUnit: false,
                              ),
                              textAlign: TextAlign.right,
                              style: textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: colors.pillBackground,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 6,
                              children: [
                                Text(
                                  WeatherFormatters.capitalizeWords(
                                    day.condition.description,
                                  ),
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Humidity ${day.avgHumidity}%',
                                  style: textTheme.bodyMedium,
                                ),
                                Text(
                                  'Peak wind ${WeatherFormatters.formatWindSpeed(day.maxWindSpeed)}',
                                  style: textTheme.bodyMedium,
                                ),
                                Text(
                                  'Rain chance $rainPct%',
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                        crossFadeState: isExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 220),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TemperatureRangeBar extends StatelessWidget {
  const _TemperatureRangeBar({
    required this.start,
    required this.end,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
  });

  final double start;
  final double end;
  final Color trackColor;
  final Color startColor;
  final Color endColor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final left = width * start;
        final barWidth = math.max(10.0, width * (end - start));
        final clampedLeft =
            left.clamp(0.0, math.max(0.0, width - barWidth)).toDouble();

        return Container(
          height: 7,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Stack(
            children: [
              Positioned(
                left: clampedLeft,
                width: barWidth,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      colors: [startColor, endColor],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
