import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../core/errors/weather_exception.dart';
import '../models/city_location.dart';
import '../models/current_weather.dart';
import '../models/forecast_item.dart';

/// Clean HTTP client wrapper around OpenWeatherMap REST APIs.
///
/// Endpoints used (all supported on the OpenWeatherMap Free tier):
/// - `/data/2.5/weather` (Current weather, metric Celsius)
/// - `/data/2.5/forecast` (5-day / 3-hour forecast, metric Celsius)
/// - `/geo/1.0/direct` (City search & disambiguation)
/// - `/geo/1.0/reverse` (Reverse geocoding from device coordinates)
class OpenWeatherService {
  OpenWeatherService({
    http.Client? client,
    this.apiKeyProvider,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String Function()? apiKeyProvider;

  String _requireApiKey({String? explicitKey}) {
    final key = (explicitKey ?? apiKeyProvider?.call() ?? AppConfig.resolveApiKey())
        .trim();
    if (key.isEmpty) {
      throw const WeatherException(
        type: WeatherErrorType.missingApiKey,
        message:
            'No OpenWeatherMap API key is configured. Add one in API Setup or pass --dart-define=OPENWEATHER_API_KEY=your_key.',
      );
    }
    return key;
  }

  Future<CurrentWeather> fetchCurrentWeatherByCity(
    String cityName, {
    CityLocation? locationHint,
  }) async {
    final trimmed = cityName.trim();
    if (trimmed.isEmpty) {
      throw const WeatherException(
        type: WeatherErrorType.cityNotFound,
        message: 'Please enter a city name to search.',
      );
    }

    final key = _requireApiKey();
    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': trimmed,
      'units': 'metric',
      'appid': key,
    });

    final json = await _getJsonObject(uri);
    return CurrentWeather.fromJson(json, overrideLocation: locationHint);
  }

  Future<CurrentWeather> fetchCurrentWeatherByCoords({
    required double latitude,
    required double longitude,
    CityLocation? locationHint,
  }) async {
    final key = _requireApiKey();
    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'units': 'metric',
      'appid': key,
    });

    final json = await _getJsonObject(uri);
    return CurrentWeather.fromJson(json, overrideLocation: locationHint);
  }

  Future<List<ForecastItem>> fetchForecastByCity(String cityName) async {
    final key = _requireApiKey();
    final uri = Uri.https('api.openweathermap.org', '/data/2.5/forecast', {
      'q': cityName.trim(),
      'units': 'metric',
      'appid': key,
    });

    final json = await _getJsonObject(uri);
    return _parseForecastList(json);
  }

  Future<List<ForecastItem>> fetchForecastByCoords({
    required double latitude,
    required double longitude,
  }) async {
    final key = _requireApiKey();
    final uri = Uri.https('api.openweathermap.org', '/data/2.5/forecast', {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'units': 'metric',
      'appid': key,
    });

    final json = await _getJsonObject(uri);
    return _parseForecastList(json);
  }

  Future<List<CityLocation>> searchCities(String query, {int limit = 5}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final key = _requireApiKey();
    final uri = Uri.https('api.openweathermap.org', '/geo/1.0/direct', {
      'q': trimmed,
      'limit': limit.toString(),
      'appid': key,
    });

    final decoded = await _getJson(uri);
    if (decoded is! List) {
      throw const WeatherException(
        type: WeatherErrorType.parsing,
        message: 'Unexpected response format from city search service.',
      );
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(CityLocation.fromGeocodingJson)
        .where((city) => city.name.trim().isNotEmpty)
        .toList(growable: false);
  }

  Future<CityLocation?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    final key = _requireApiKey();
    final uri = Uri.https('api.openweathermap.org', '/geo/1.0/reverse', {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'limit': '1',
      'appid': key,
    });

    final decoded = await _getJson(uri);
    if (decoded is List && decoded.isNotEmpty) {
      final first = decoded.first;
      if (first is Map<String, dynamic>) {
        return CityLocation.fromGeocodingJson(first);
      }
    }
    return null;
  }

  /// Validates an API key directly against OpenWeatherMap before saving.
  Future<void> validateApiKey(String candidateKey) async {
    final key = _requireApiKey(explicitKey: candidateKey);
    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': 'London',
      'units': 'metric',
      'appid': key,
    });
    await _getJsonObject(uri);
  }

  List<ForecastItem> _parseForecastList(Map<String, dynamic> json) {
    final list = json['list'];
    if (list is! List) {
      throw const WeatherException(
        type: WeatherErrorType.parsing,
        message: 'Forecast response did not include hourly intervals.',
      );
    }

    return list
        .whereType<Map<String, dynamic>>()
        .map(ForecastItem.fromJson)
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> _getJsonObject(Uri uri) async {
    final decoded = await _getJson(uri);
    if (decoded is! Map<String, dynamic>) {
      throw const WeatherException(
        type: WeatherErrorType.parsing,
        message: 'Received an unexpected payload from OpenWeatherMap.',
      );
    }
    return decoded;
  }

  Future<dynamic> _getJson(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(AppConfig.apiTimeout);
      return _decodeAndCheck(response);
    } on WeatherException {
      rethrow;
    } on TimeoutException {
      throw const WeatherException(
        type: WeatherErrorType.timeout,
        message:
            'OpenWeatherMap took too long to respond. Please check your connection and try again.',
      );
    } on SocketException {
      throw const WeatherException(
        type: WeatherErrorType.network,
        message:
            'Unable to reach OpenWeatherMap. Check your mobile data or Wi-Fi connection.',
      );
    } on http.ClientException catch (e) {
      throw WeatherException(
        type: WeatherErrorType.network,
        message:
            'Network request failed. Please verify your internet connection.',
        details: e.message,
      );
    } on FormatException catch (e) {
      throw WeatherException(
        type: WeatherErrorType.parsing,
        message: 'Could not parse weather data from server.',
        details: e.message,
      );
    } catch (e) {
      throw WeatherException(
        type: WeatherErrorType.unknown,
        message: 'An unexpected error occurred while loading weather data.',
        details: e.toString(),
      );
    }
  }

  dynamic _decodeAndCheck(http.Response response) {
    dynamic decoded;
    if (response.body.isNotEmpty) {
      decoded = jsonDecode(response.body);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final apiMessage = decoded is Map<String, dynamic>
        ? (decoded['message'] as String?)
        : null;

    switch (response.statusCode) {
      case 401:
        throw WeatherException(
          type: WeatherErrorType.invalidApiKey,
          statusCode: 401,
          message:
              'Your OpenWeatherMap API key was rejected (401). Newly created keys can take up to 15 minutes to activate.',
          details: apiMessage,
        );
      case 404:
        throw WeatherException(
          type: WeatherErrorType.cityNotFound,
          statusCode: 404,
          message:
              'City not found. Check the spelling or include a country code (e.g., "Paris, FR").',
          details: apiMessage,
        );
      case 429:
        throw WeatherException(
          type: WeatherErrorType.rateLimited,
          statusCode: 429,
          message:
              'API rate limit reached. Please wait a moment before refreshing.',
          details: apiMessage,
        );
      default:
        if (response.statusCode >= 500) {
          throw WeatherException(
            type: WeatherErrorType.server,
            statusCode: response.statusCode,
            message:
                'OpenWeatherMap is temporarily experiencing issues (${response.statusCode}). Try again shortly.',
            details: apiMessage,
          );
        }
        throw WeatherException(
          type: WeatherErrorType.unknown,
          statusCode: response.statusCode,
          message: apiMessage != null && apiMessage.isNotEmpty
              ? 'Weather request failed: $apiMessage'
              : 'Weather request failed with status ${response.statusCode}.',
          details: apiMessage,
        );
    }
  }

  void dispose() {
    _client.close();
  }
}
