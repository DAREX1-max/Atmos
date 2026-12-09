import 'package:flutter/material.dart';

import '../../core/theme/atmos_theme.dart';
import '../../core/utils/weather_formatters.dart';
import '../../data/models/current_weather.dart';

class MetricsGrid extends StatelessWidget {
  const MetricsGrid({super.key, required this.weather});

  final CurrentWeather weather;

  @override
  Widget build(BuildContext context) {
    final windDir = WeatherFormatters.formatWindDirection(weather.windDirectionDeg);
    final windSubtitle = windDir.isNotEmpty
        ? 'From $windDir${weather.windGust != null ? ' • Gusts ${WeatherFormatters.formatWindSpeed(weather.windGust!)}' : ''}'
        : 'Surface wind';

    final pressureHint = weather.pressure > 1020
        ? 'High pressure'
        : weather.pressure < 1005
            ? 'Low pressure'
            : 'Steady normal';

    final humidityHint = weather.humidity >= 75
        ? 'Humid air'
        : weather.humidity <= 30
            ? 'Dry air'
            : 'Comfortable';

    final feelsDiff = (weather.feelsLike - weather.temperature).round();
    final feelsHint = feelsDiff >= 2
        ? 'Feels warmer'
        : feelsDiff <= -2
            ? 'Feels cooler'
            : 'Matches actual';

    final cards = [
      _MetricTileData(
        icon: Icons.thermostat_rounded,
        label: 'FEELS LIKE',
        value: WeatherFormatters.formatTemp(weather.feelsLike),
        subtitle: feelsHint,
      ),
      _MetricTileData(
        icon: Icons.water_drop_outlined,
        label: 'HUMIDITY',
        value: WeatherFormatters.formatHumidity(weather.humidity),
        subtitle: humidityHint,
      ),
      _MetricTileData(
        icon: Icons.air_rounded,
        label: 'WIND',
        value: WeatherFormatters.formatWindSpeed(weather.windSpeed),
        subtitle: windSubtitle,
      ),
      _MetricTileData(
        icon: Icons.speed_rounded,
        label: 'PRESSURE',
        value: WeatherFormatters.formatPressure(weather.pressure),
        subtitle: pressureHint,
      ),
      _MetricTileData(
        icon: Icons.visibility_outlined,
        label: 'VISIBILITY',
        value: WeatherFormatters.formatVisibility(weather.visibilityMeters),
        subtitle: 'Horizontal sight',
      ),
      _MetricTileData(
        icon: Icons.cloud_queue_rounded,
        label: 'CLOUD COVER',
        value: '${weather.cloudiness}%',
        subtitle: weather.cloudiness > 70 ? 'Mostly overcast' : 'Sky coverage',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.52,
      ),
      itemBuilder: (context, index) => _MetricCard(data: cards[index]),
    );
  }
}

class _MetricTileData {
  const _MetricTileData({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});

  final _MetricTileData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(data.icon, size: 16, color: colors.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  data.label,
                  style: textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            data.value,
            style: textTheme.titleLarge?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            data.subtitle,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              color: colors.textMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
