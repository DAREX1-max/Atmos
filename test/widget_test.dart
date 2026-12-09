import 'dart:convert';

import 'package:atmos/app.dart';
import 'package:atmos/data/repositories/weather_repository.dart';
import 'package:atmos/data/services/location_service.dart';
import 'package:atmos/data/services/open_weather_service.dart';
import 'package:atmos/data/services/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestLocationService extends LocationService {
  @override
  Future<bool> isPermissionGranted() async => false;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows API Key Required screen when no API key is configured',
      (WidgetTester tester) async {
    final prefs = await PreferencesService.create();
    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => '',
    );

    await tester.pumpWidget(
      AtmosApp(
        preferencesService: prefs,
        weatherRepository: WeatherRepository(service: service),
        locationService: _TestLocationService(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Atmos'), findsOneWidget);
    expect(find.text('OpenWeatherMap Key Required'), findsOneWidget);
    expect(find.text('Configure API Key'), findsOneWidget);
  });

  testWidgets('shows Welcome screen when API key is configured and no city is saved',
      (WidgetTester tester) async {
    final prefs = await PreferencesService.create();
    await prefs.saveStoredApiKey('test-key');

    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => 'test-key',
    );

    await tester.pumpWidget(
      AtmosApp(
        preferencesService: prefs,
        weatherRepository: WeatherRepository(service: service),
        locationService: _TestLocationService(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Welcome to Atmos'), findsOneWidget);
    expect(find.text('Search City'), findsOneWidget);
    expect(find.text('Use Current Location'), findsOneWidget);
  });

  testWidgets('renders weather dashboard metrics, hourly strip, and 5-day forecast',
      (WidgetTester tester) async {
    final prefs = await PreferencesService.create();
    await prefs.saveStoredApiKey('test-key');
    await prefs.saveFavorites([]);
    await prefs.saveRecentSearches([]);

    final mockClient = MockClient((request) async {
      if (request.url.path == '/data/2.5/weather') {
        return http.Response(
          jsonEncode({
            'coord': {'lon': 2.3522, 'lat': 48.8566},
            'weather': [
              {
                'id': 801,
                'main': 'Clouds',
                'description': 'few clouds',
                'icon': '02d',
              }
            ],
            'main': {
              'temp': 22.0,
              'feels_like': 21.0,
              'temp_min': 16.0,
              'temp_max': 24.0,
              'pressure': 1016,
              'humidity': 58,
            },
            'visibility': 10000,
            'wind': {'speed': 4.0, 'deg': 90},
            'clouds': {'all': 24},
            'dt': 1765094400,
            'sys': {'country': 'FR', 'sunrise': 1765089600, 'sunset': 1765122000},
            'timezone': 3600,
            'name': 'Paris',
          }),
          200,
        );
      }
      if (request.url.path == '/data/2.5/forecast') {
        return http.Response(
          jsonEncode({
            'list': List<Map<String, dynamic>>.generate(
              40,
              (i) => {
                'dt': 1765094400 + i * 10800,
                'main': {
                  'temp': 19.0 + (i % 6),
                  'feels_like': 18.5,
                  'temp_min': 15.0,
                  'temp_max': 24.0,
                  'pressure': 1016,
                  'humidity': 60,
                },
                'weather': [
                  {
                    'id': 800,
                    'main': 'Clear',
                    'description': 'clear sky',
                    'icon': '01d',
                  }
                ],
                'wind': {'speed': 3.5},
                'pop': 0.1,
              },
            ),
          }),
          200,
        );
      }
      if (request.url.path == '/geo/1.0/direct') {
        return http.Response(
          jsonEncode([
            {
              'name': 'Paris',
              'lat': 48.8566,
              'lon': 2.3522,
              'country': 'FR',
              'state': 'Ile-de-France',
            }
          ]),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final service = OpenWeatherService(
      client: mockClient,
      apiKeyProvider: () => 'test-key',
    );

    await tester.pumpWidget(
      AtmosApp(
        preferencesService: prefs,
        weatherRepository: WeatherRepository(service: service),
        locationService: _TestLocationService(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    await tester.tap(find.text('Search City'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.enterText(find.byType(TextField), 'Paris');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Paris'), findsOneWidget);
    expect(find.text('22°C'), findsAtLeastNWidgets(1));
    expect(find.text('FEELS LIKE'), findsOneWidget);
    expect(find.text('HUMIDITY'), findsOneWidget);
    expect(find.text('WIND'), findsOneWidget);
    expect(find.text('PRESSURE'), findsOneWidget);
    expect(find.text('HOURLY FORECAST (3H INTERVALS)'), findsOneWidget);
    expect(find.text('5-DAY FORECAST'), findsOneWidget);
  });
}
