import 'city_location.dart';
import 'weather_condition.dart';

class CurrentWeather {
  const CurrentWeather({
    required this.location,
    required this.condition,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.cloudiness,
    required this.timestamp,
    required this.timezoneOffsetSeconds,
    this.windDirectionDeg,
    this.windGust,
    this.visibilityMeters,
    this.sunrise,
    this.sunset,
  });

  final CityLocation location;
  final WeatherCondition condition;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final int cloudiness;
  final int timestamp;
  final int timezoneOffsetSeconds;
  final int? windDirectionDeg;
  final double? windGust;
  final int? visibilityMeters;
  final int? sunrise;
  final int? sunset;

  factory CurrentWeather.fromJson(
    Map<String, dynamic> json, {
    CityLocation? overrideLocation,
  }) {
    final coord = (json['coord'] as Map<String, dynamic>?) ?? const {};
    final main = (json['main'] as Map<String, dynamic>?) ?? const {};
    final wind = (json['wind'] as Map<String, dynamic>?) ?? const {};
    final clouds = (json['clouds'] as Map<String, dynamic>?) ?? const {};
    final sys = (json['sys'] as Map<String, dynamic>?) ?? const {};
    final weatherList = (json['weather'] as List<dynamic>?) ?? const [];

    final firstWeather = weatherList.isNotEmpty
        ? WeatherCondition.fromJson(weatherList.first as Map<String, dynamic>)
        : const WeatherCondition(
            id: 800,
            main: 'Clear',
            description: 'Clear sky',
            iconCode: '01d',
          );

    final parsedLocation = overrideLocation ??
        CityLocation(
          name: (json['name'] as String?) ?? 'Unknown',
          country: (sys['country'] as String?) ?? '',
          latitude: (coord['lat'] as num?)?.toDouble() ?? 0.0,
          longitude: (coord['lon'] as num?)?.toDouble() ?? 0.0,
        );

    return CurrentWeather(
      location: parsedLocation,
      condition: firstWeather,
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      tempMin: (main['temp_min'] as num?)?.toDouble() ??
          (main['temp'] as num).toDouble(),
      tempMax: (main['temp_max'] as num?)?.toDouble() ??
          (main['temp'] as num).toDouble(),
      humidity: (main['humidity'] as num).toInt(),
      pressure: (main['pressure'] as num).toInt(),
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      windDirectionDeg: (wind['deg'] as num?)?.toInt(),
      windGust: (wind['gust'] as num?)?.toDouble(),
      cloudiness: (clouds['all'] as num?)?.toInt() ?? 0,
      visibilityMeters: (json['visibility'] as num?)?.toInt(),
      timestamp: (json['dt'] as num).toInt(),
      timezoneOffsetSeconds: (json['timezone'] as num?)?.toInt() ?? 0,
      sunrise: (sys['sunrise'] as num?)?.toInt(),
      sunset: (sys['sunset'] as num?)?.toInt(),
    );
  }
}
