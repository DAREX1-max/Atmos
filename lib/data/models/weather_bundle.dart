import 'dart:math' as math;

import '../../core/utils/weather_formatters.dart';
import 'current_weather.dart';
import 'daily_forecast.dart';
import 'forecast_item.dart';

class WeatherBundle {
  const WeatherBundle({
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
    required this.isFromDeviceLocation,
  });

  final CurrentWeather current;

  /// Next 24 hours (up to 8 three-hour slots from OpenWeatherMap /forecast).
  final List<ForecastItem> hourly;

  /// 5-day forecast summaries aggregated from the 3-hour forecast slots.
  final List<DailyForecast> daily;

  final DateTime fetchedAt;
  final bool isFromDeviceLocation;

  factory WeatherBundle.fromResponses({
    required CurrentWeather current,
    required List<ForecastItem> forecastItems,
    required int timezoneOffsetSeconds,
    required DateTime fetchedAt,
    bool isFromDeviceLocation = false,
  }) {
    final sorted = List<ForecastItem>.from(forecastItems)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final hourly = sorted.take(8).toList(growable: false);
    final daily = _buildDailyForecasts(sorted, timezoneOffsetSeconds);

    return WeatherBundle(
      current: current,
      hourly: hourly,
      daily: daily,
      fetchedAt: fetchedAt,
      isFromDeviceLocation: isFromDeviceLocation,
    );
  }

  static List<DailyForecast> _buildDailyForecasts(
    List<ForecastItem> items,
    int timezoneOffsetSeconds,
  ) {
    if (items.isEmpty) return const [];

    final grouped = <DateTime, List<ForecastItem>>{};
    for (final item in items) {
      final local = WeatherFormatters.cityWallClockTime(
        item.timestamp,
        timezoneOffsetSeconds,
      );
      final dayKey = DateTime.utc(local.year, local.month, local.day);
      grouped.putIfAbsent(dayKey, () => []).add(item);
    }

    final sortedDays = grouped.keys.toList()..sort();
    final selectedDays = sortedDays.take(5);

    return selectedDays.map((day) {
      final slots = grouped[day]!;
      var minTemp = slots.first.tempMin;
      var maxTemp = slots.first.tempMax;
      var maxPop = 0.0;
      var humiditySum = 0;
      var maxWind = 0.0;

      // Pick the slot closest to midday (12:00 local) for the representative day icon.
      ForecastItem representative = slots.first;
      var bestHourDistance = 99;

      for (final slot in slots) {
        minTemp = math.min(minTemp, math.min(slot.tempMin, slot.temperature));
        maxTemp = math.max(maxTemp, math.max(slot.tempMax, slot.temperature));
        maxPop = math.max(maxPop, slot.precipitationProbability);
        humiditySum += slot.humidity;
        maxWind = math.max(maxWind, slot.windSpeed);

        final local = WeatherFormatters.cityWallClockTime(
          slot.timestamp,
          timezoneOffsetSeconds,
        );
        final dist = (local.hour - 12).abs();
        if (dist < bestHourDistance) {
          bestHourDistance = dist;
          representative = slot;
        }
      }

      // Normalize daytime icon for daily overview if midday slot wasn't available.
      final repIcon = representative.condition.iconCode.endsWith('n')
          ? '${representative.condition.iconCode.substring(0, 2)}d'
          : representative.condition.iconCode;

      final repCondition = representative.condition;

      return DailyForecast(
        date: day,
        tempMin: minTemp,
        tempMax: maxTemp,
        condition: repIcon == repCondition.iconCode
            ? repCondition
            : repCondition.copyWith(iconCode: repIcon),
        precipitationProbability: maxPop,
        avgHumidity: (humiditySum / slots.length).round(),
        maxWindSpeed: maxWind,
        slots: List<ForecastItem>.unmodifiable(slots),
      );
    }).toList(growable: false);
  }
}
