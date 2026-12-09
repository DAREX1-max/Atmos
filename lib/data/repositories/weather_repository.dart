import '../models/city_location.dart';
import '../models/current_weather.dart';
import '../models/forecast_item.dart';
import '../models/weather_bundle.dart';
import '../services/open_weather_service.dart';

/// Repository coordinating current weather, 3-hour forecast, and city geocoding.
class WeatherRepository {
  WeatherRepository({required this.service});

  final OpenWeatherService service;

  Future<WeatherBundle> getWeatherForCityName(String cityName) async {
    final results = await Future.wait<Object>([
      service.fetchCurrentWeatherByCity(cityName),
      service.fetchForecastByCity(cityName),
    ]);

    final current = results[0] as CurrentWeather;
    final forecast = results[1] as List<ForecastItem>;

    return WeatherBundle.fromResponses(
      current: current,
      forecastItems: forecast,
      timezoneOffsetSeconds: current.timezoneOffsetSeconds,
      fetchedAt: DateTime.now(),
      isFromDeviceLocation: false,
    );
  }

  Future<WeatherBundle> getWeatherForLocation(
    CityLocation location, {
    bool isFromDeviceLocation = false,
  }) async {
    final results = await Future.wait<Object>([
      service.fetchCurrentWeatherByCoords(
        latitude: location.latitude,
        longitude: location.longitude,
        locationHint: location.name.trim().isNotEmpty ? location : null,
      ),
      service.fetchForecastByCoords(
        latitude: location.latitude,
        longitude: location.longitude,
      ),
    ]);

    final current = results[0] as CurrentWeather;
    final forecast = results[1] as List<ForecastItem>;

    return WeatherBundle.fromResponses(
      current: current,
      forecastItems: forecast,
      timezoneOffsetSeconds: current.timezoneOffsetSeconds,
      fetchedAt: DateTime.now(),
      isFromDeviceLocation: isFromDeviceLocation,
    );
  }

  Future<WeatherBundle> getWeatherForCoordinates({
    required double latitude,
    required double longitude,
    bool isFromDeviceLocation = true,
  }) async {
    CityLocation? resolvedCity;
    try {
      resolvedCity = await service.reverseGeocode(
        latitude: latitude,
        longitude: longitude,
      );
    } catch (_) {
      // Fall back to the city name returned by /data/2.5/weather if reverse
      // geocoding fails or returns empty.
    }

    return getWeatherForLocation(
      resolvedCity ??
          CityLocation(
            name: '',
            country: '',
            latitude: latitude,
            longitude: longitude,
          ),
      isFromDeviceLocation: isFromDeviceLocation,
    );
  }

  Future<List<CityLocation>> searchCities(String query) {
    return service.searchCities(query);
  }

  Future<void> validateApiKey(String apiKey) {
    return service.validateApiKey(apiKey);
  }
}
