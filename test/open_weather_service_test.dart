import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:atmos/core/errors/weather_exception.dart';
import 'package:atmos/data/models/weather_bundle.dart';
import 'package:atmos/data/models/weather_condition.dart';
import 'package:atmos/data/services/open_weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('OpenWeatherService & Models', () {
    test('parses current weather and 5-day/3-hour forecast in Celsius', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.queryParameters['units'], 'metric');
        expect(request.url.queryParameters['appid'], 'test-key-123');

        if (request.url.path == '/data/2.5/weather') {
          return http.Response(
            jsonEncode(_sampleCurrentWeatherJson()),
            200,
          );
        }
        if (request.url.path == '/data/2.5/forecast') {
          return http.Response(
            jsonEncode(_sampleForecastJson()),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final service = OpenWeatherService(
        client: mockClient,
        apiKeyProvider: () => 'test-key-123',
      );

      final current = await service.fetchCurrentWeatherByCity('Tokyo');
      final forecast = await service.fetchForecastByCity('Tokyo');
      final bundle = WeatherBundle.fromResponses(
        current: current,
        forecastItems: forecast,
        timezoneOffsetSeconds: current.timezoneOffsetSeconds,
        fetchedAt: DateTime.utc(2026, 12, 7, 10, 0),
      );

      expect(current.location.name, 'Tokyo');
      expect(current.location.country, 'JP');
      expect(current.temperature, 18.4);
      expect(current.feelsLike, 17.2);
      expect(current.humidity, 62);
      expect(current.pressure, 1018);
      expect(current.windSpeed, 4.5);
      expect(current.condition.type, WeatherConditionType.partlyCloudy);

      expect(bundle.hourly.length, 8);
      expect(bundle.daily.length, 5);
      expect(bundle.daily.first.tempMin, lessThanOrEqualTo(bundle.daily.first.tempMax));
    });

    test('throws missingApiKey when no API key is provided', () async {
      final service = OpenWeatherService(
        client: MockClient((_) async => http.Response('{}', 200)),
        apiKeyProvider: () => '',
      );

      expect(
        () => service.fetchCurrentWeatherByCity('London'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.missingApiKey,
          ),
        ),
      );
    });

    test('maps HTTP 404 to cityNotFound', () async {
      final service = OpenWeatherService(
        client: MockClient(
          (_) async => http.Response('{"cod":"404","message":"city not found"}', 404),
        ),
        apiKeyProvider: () => 'test-key',
      );

      expect(
        () => service.fetchCurrentWeatherByCity('AtlantisXYZ'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.cityNotFound,
          ),
        ),
      );
    });

    test('maps HTTP 401 to invalidApiKey and 429 to rateLimited', () async {
      final unauthorizedService = OpenWeatherService(
        client: MockClient(
          (_) async => http.Response('{"cod":401,"message":"Invalid API key"}', 401),
        ),
        apiKeyProvider: () => 'bad-key',
      );

      await expectLater(
        () => unauthorizedService.fetchCurrentWeatherByCity('London'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.invalidApiKey,
          ),
        ),
      );

      final rateLimitedService = OpenWeatherService(
        client: MockClient((_) async => http.Response('{}', 429)),
        apiKeyProvider: () => 'valid-key',
      );

      await expectLater(
        () => rateLimitedService.fetchCurrentWeatherByCity('London'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.rateLimited,
          ),
        ),
      );
    });

    test('maps SocketException to network error and TimeoutException to timeout', () async {
      final offlineService = OpenWeatherService(
        client: MockClient((_) async => throw const SocketException('No internet')),
        apiKeyProvider: () => 'valid-key',
      );

      await expectLater(
        () => offlineService.fetchCurrentWeatherByCity('London'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.network,
          ),
        ),
      );

      final timeoutService = OpenWeatherService(
        client: MockClient((_) async => throw TimeoutException('Slow network')),
        apiKeyProvider: () => 'valid-key',
      );

      await expectLater(
        () => timeoutService.fetchCurrentWeatherByCity('London'),
        throwsA(
          isA<WeatherException>().having(
            (e) => e.type,
            'type',
            WeatherErrorType.timeout,
          ),
        ),
      );
    });

    test('parses geocoding city search results', () async {
      final service = OpenWeatherService(
        client: MockClient((request) async {
          expect(request.url.path, '/geo/1.0/direct');
          return http.Response(
            jsonEncode([
              {
                'name': 'Paris',
                'lat': 48.8566,
                'lon': 2.3522,
                'country': 'FR',
                'state': 'Ile-de-France',
              },
              {
                'name': 'Paris',
                'lat': 33.6609,
                'lon': -95.5555,
                'country': 'US',
                'state': 'Texas',
              },
            ]),
            200,
          );
        }),
        apiKeyProvider: () => 'valid-key',
      );

      final cities = await service.searchCities('Paris');
      expect(cities.length, 2);
      expect(cities.first.displayName, 'Paris, Ile-de-France, FR');
      expect(cities.last.displayName, 'Paris, Texas, US');
    });
  });
}

Map<String, dynamic> _sampleCurrentWeatherJson() => {
      'coord': {'lon': 139.6917, 'lat': 35.6895},
      'weather': [
        {
          'id': 801,
          'main': 'Clouds',
          'description': 'few clouds',
          'icon': '02d',
        }
      ],
      'main': {
        'temp': 18.4,
        'feels_like': 17.2,
        'temp_min': 15.0,
        'temp_max': 20.1,
        'pressure': 1018,
        'humidity': 62,
      },
      'visibility': 10000,
      'wind': {'speed': 4.5, 'deg': 120, 'gust': 6.2},
      'clouds': {'all': 20},
      'dt': 1765094400,
      'sys': {
        'country': 'JP',
        'sunrise': 1765057200,
        'sunset': 1765092600,
      },
      'timezone': 32400,
      'name': 'Tokyo',
    };

Map<String, dynamic> _sampleForecastJson() {
  const baseUnix = 1765094400;
  final list = List<Map<String, dynamic>>.generate(40, (index) {
    final ts = baseUnix + index * 10800;
    return {
      'dt': ts,
      'main': {
        'temp': 14.0 + (index % 8) * 1.1,
        'feels_like': 13.5 + (index % 8) * 1.0,
        'temp_min': 12.0 + (index % 4),
        'temp_max': 19.0 + (index % 5),
        'pressure': 1016,
        'humidity': 55 + (index % 5) * 4,
      },
      'weather': [
        {
          'id': index % 3 == 0 ? 500 : 800,
          'main': index % 3 == 0 ? 'Rain' : 'Clear',
          'description': index % 3 == 0 ? 'light rain' : 'clear sky',
          'icon': index % 2 == 0 ? '01d' : '10d',
        }
      ],
      'wind': {'speed': 3.2 + (index % 4)},
      'pop': index % 3 == 0 ? 0.45 : 0.05,
    };
  });

  return {'list': list};
}
