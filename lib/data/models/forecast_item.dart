import 'weather_condition.dart';

class ForecastItem {
  const ForecastItem({
    required this.timestamp,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.precipitationProbability,
    required this.condition,
  });

  final int timestamp;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final double precipitationProbability;
  final WeatherCondition condition;

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    final main = (json['main'] as Map<String, dynamic>?) ?? const {};
    final wind = (json['wind'] as Map<String, dynamic>?) ?? const {};
    final weatherList = (json['weather'] as List<dynamic>?) ?? const [];

    final firstWeather = weatherList.isNotEmpty
        ? WeatherCondition.fromJson(weatherList.first as Map<String, dynamic>)
        : const WeatherCondition(
            id: 800,
            main: 'Clear',
            description: 'Clear sky',
            iconCode: '01d',
          );

    return ForecastItem(
      timestamp: (json['dt'] as num).toInt(),
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num?)?.toDouble() ??
          (main['temp'] as num).toDouble(),
      tempMin: (main['temp_min'] as num?)?.toDouble() ??
          (main['temp'] as num).toDouble(),
      tempMax: (main['temp_max'] as num?)?.toDouble() ??
          (main['temp'] as num).toDouble(),
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      pressure: (main['pressure'] as num?)?.toInt() ?? 1013,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      precipitationProbability: (json['pop'] as num?)?.toDouble() ?? 0.0,
      condition: firstWeather,
    );
  }
}
