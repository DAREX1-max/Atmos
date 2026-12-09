import 'dart:convert';

import 'package:atmos/core/errors/weather_exception.dart';
import 'package:atmos/data/models/city_location.dart';
import 'package:atmos/data/repositories/weather_repository.dart';
import 'package:atmos/data/services/location_service.dart';
import 'package:atmos/data/services/open_weather_service.dart';
import 'package:atmos/data/services/preferences_service.dart';
import 'package:atmos/state/weather_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocationService extends LocationService {
  _FakeLocationService({
    this.granted = false,
    this.coords = const DeviceCoordinates(latitude: 51.5074, longitude: -0.1278),
    this.errorToThrow,
  });

  final bool granted;
  final DeviceCoordinates coords;
  final WeatherException? errorToThrow;

  @override
  Future<bool> isPermissionGranted() async => granted;

  @override
  Future<DeviceCoordinates> requestPermissionAndGetCoordinates() async {
    if (errorToThrow != null) throw errorToThrow!;
    return coords;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('starts in needsApiKey state when no key is configured', () async {
    final prefs = await PreferencesService.create();
    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => '',
    );
    final provider = WeatherProvider(
      repository: WeatherRepository(service: service),
      locationService: _FakeLocationService(),
      preferencesService: prefs,
    );

    await provider.initialize();
    expect(provider.status, WeatherViewStatus.needsApiKey);
    expect(provider.weather, isNull);
  });

  test('loads weather, saves favorites, and cycles theme mode cleanly', () async {
    final prefs = await PreferencesService.create();
    await prefs.saveStoredApiKey('valid-test-key');

    final client = MockClient((request) async {
      if (request.url.path == '/data/2.5/weather') {
        return http.Response(
          jsonEncode({
            'coord': {'lon': -0.1276, 'lat': 51.5072},
            'weather': [
              {
                'id': 800,
                'main': 'Clear',
                'description': 'clear sky',
                'icon': '01d',
              }
            ],
            'main': {
              'temp': 21.0,
              'feels_like': 20.5,
              'temp_min': 17.0,
              'temp_max': 23.0,
              'pressure': 1020,
              'humidity': 54,
            },
            'wind': {'speed': 3.5, 'deg': 200},
            'clouds': {'all': 5},
            'dt': 1765094400,
            'sys': {'country': 'GB'},
            'timezone': 0,
            'name': 'London',
          }),
          200,
        );
      }
      if (request.url.path == '/data/2.5/forecast') {
        return http.Response(
          jsonEncode({
            'list': List<Map<String, dynamic>>.generate(
              16,
              (i) => {
                'dt': 1765094400 + i * 10800,
                'main': {
                  'temp': 18.0 + (i % 4),
                  'feels_like': 17.5,
                  'temp_min': 16.0,
                  'temp_max': 22.0,
                  'pressure': 1020,
                  'humidity': 55,
                },
                'weather': [
                  {
                    'id': 800,
                    'main': 'Clear',
                    'description': 'clear sky',
                    'icon': '01d',
                  }
                ],
                'wind': {'speed': 3.1},
                'pop': 0.0,
              },
            ),
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final service = OpenWeatherService(
      client: client,
      apiKeyProvider: () => prefs.loadStoredApiKey(),
    );
    final provider = WeatherProvider(
      repository: WeatherRepository(service: service),
      locationService: _FakeLocationService(),
      preferencesService: prefs,
    );

    await provider.initialize();
    expect(provider.status, WeatherViewStatus.needsCitySelection);

    await provider.loadWeatherByCityName('London');
    expect(provider.status, WeatherViewStatus.loaded);
    expect(provider.weather?.current.location.name, 'London');
    expect(provider.isCurrentCityFavorite, isFalse);

    await provider.toggleFavoriteCurrentCity();
    expect(provider.isCurrentCityFavorite, isTrue);
    expect(prefs.loadFavorites().length, 1);

    await provider.cycleThemeMode();
    expect(provider.themeMode, ThemeMode.light);
    await provider.cycleThemeMode();
    expect(provider.themeMode, ThemeMode.dark);

    await provider.removeFavorite(
      const CityLocation(
        name: 'London',
        country: 'GB',
        latitude: 51.5072,
        longitude: -0.1276,
      ),
    );
    expect(provider.favorites, isEmpty);
  });

  test('handles location permission denial gracefully without fake weather', () async {
    final prefs = await PreferencesService.create();
    await prefs.saveStoredApiKey('valid-test-key');

    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => prefs.loadStoredApiKey(),
    );
    final provider = WeatherProvider(
      repository: WeatherRepository(service: service),
      locationService: _FakeLocationService(
        errorToThrow: const WeatherException(
          type: WeatherErrorType.locationPermissionDenied,
          message: 'Location permission was denied.',
        ),
      ),
      preferencesService: prefs,
    );

    await provider.initialize();
    await provider.loadWeatherFromCurrentLocation();

    expect(provider.status, WeatherViewStatus.error);
    expect(provider.error?.type, WeatherErrorType.locationPermissionDenied);
    expect(provider.weather, isNull);
  });

  test('loads weather from device coordinates when permission is granted', () async {
    final prefs = await PreferencesService.create();
    await prefs.saveStoredApiKey('valid-test-key');

    final service = OpenWeatherService(
      client: MockClient((request) async {
        if (request.url.path == '/geo/1.0/reverse') {
          return http.Response(
            jsonEncode([
              {
                'name': 'London',
                'lat': 51.5074,
                'lon': -0.1278,
                'country': 'GB',
              }
            ]),
            200,
          );
        }
        if (request.url.path == '/data/2.5/weather') {
          return http.Response(
            jsonEncode({
              'coord': {'lon': -0.1278, 'lat': 51.5074},
              'weather': [
                {
                  'id': 500,
                  'main': 'Rain',
                  'description': 'light rain',
                  'icon': '10d',
                }
              ],
              'main': {
                'temp': 13.0,
                'feels_like': 11.5,
                'temp_min': 11.0,
                'temp_max': 15.0,
                'pressure': 1009,
                'humidity': 82,
              },
              'wind': {'speed': 5.2, 'deg': 240},
              'clouds': {'all': 90},
              'dt': 1765094400,
              'sys': {'country': 'GB'},
              'timezone': 0,
              'name': 'London',
            }),
            200,
          );
        }
        if (request.url.path == '/data/2.5/forecast') {
          return http.Response(jsonEncode({'list': []}), 200);
        }
        return http.Response('{}', 404);
      }),
      apiKeyProvider: () => prefs.loadStoredApiKey(),
    );

    final provider = WeatherProvider(
      repository: WeatherRepository(service: service),
      locationService: _FakeLocationService(
        granted: true,
        coords: const DeviceCoordinates(latitude: 51.5074, longitude: -0.1278),
      ),
      preferencesService: prefs,
    );

    await provider.initialize();
    expect(provider.status, WeatherViewStatus.loaded);
    expect(provider.weather?.isFromDeviceLocation, isTrue);
    expect(provider.weather?.current.location.name, 'London');
  });
}
