import 'dart:io';

import 'package:atmos/app.dart';
import 'package:atmos/data/repositories/weather_repository.dart';
import 'package:atmos/data/services/location_service.dart';
import 'package:atmos/data/services/open_weather_service.dart';
import 'package:atmos/data/services/preferences_service.dart';
import 'package:atmos/ui/screens/api_setup_screen.dart';
import 'package:atmos/ui/screens/favorites_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopLocationService extends LocationService {
  @override
  Future<bool> isPermissionGranted() async => false;
}

Future<void> _loadFlutterSdkFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ??
      Directory(Platform.resolvedExecutable).parent.parent.parent.parent.path;
  final fontsDir = Directory(
    '$flutterRoot${Platform.pathSeparator}bin${Platform.pathSeparator}cache${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts',
  );
  if (!fontsDir.existsSync()) return;

  final robotoLoader = FontLoader('Roboto');
  for (final name in [
    'roboto-light.ttf',
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
  ]) {
    final file = File('${fontsDir.path}${Platform.pathSeparator}$name');
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      robotoLoader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
  }
  await robotoLoader.load();

  final iconsFile =
      File('${fontsDir.path}${Platform.pathSeparator}materialicons-regular.otf');
  if (iconsFile.existsSync()) {
    final iconsLoader = FontLoader('MaterialIcons');
    final bytes = await iconsFile.readAsBytes();
    iconsLoader.addFont(Future.value(ByteData.sublistView(bytes)));
    await iconsLoader.load();
  }
}

Future<void> _setPhoneViewport(WidgetTester tester) async {
  tester.view.physicalSize = const Size(824, 1830);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFlutterSdkFonts();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('capture api key required light screenshot', (tester) async {
    await _setPhoneViewport(tester);
    final prefs = await PreferencesService.create();
    await prefs.saveThemeMode(ThemeMode.light);

    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => '',
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: AtmosApp(
          preferencesService: prefs,
          weatherRepository: WeatherRepository(service: service),
          locationService: _NoopLocationService(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/01_api_key_required_light.png'),
    );
  });

  testWidgets('capture api setup dark screenshot', (tester) async {
    await _setPhoneViewport(tester);
    final prefs = await PreferencesService.create();
    await prefs.saveThemeMode(ThemeMode.dark);

    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => '',
    );

    await tester.pumpWidget(
      AtmosApp(
        preferencesService: prefs,
        weatherRepository: WeatherRepository(service: service),
        locationService: _NoopLocationService(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Configure API Key'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ApiSetupScreen), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/02_api_setup_dark.png'),
    );
  });

  testWidgets('capture welcome light screenshot', (tester) async {
    await _setPhoneViewport(tester);
    final prefs = await PreferencesService.create();
    await prefs.saveThemeMode(ThemeMode.light);
    await prefs.saveStoredApiKey('configured-placeholder-for-ui-state');

    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => prefs.loadStoredApiKey(),
    );

    await tester.pumpWidget(
      AtmosApp(
        preferencesService: prefs,
        weatherRepository: WeatherRepository(service: service),
        locationService: _NoopLocationService(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/03_welcome_light.png'),
    );
  });

  testWidgets('capture welcome dark screenshot', (tester) async {
    await _setPhoneViewport(tester);
    final prefs = await PreferencesService.create();
    await prefs.saveThemeMode(ThemeMode.dark);
    await prefs.saveStoredApiKey('configured-placeholder-for-ui-state');

    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => prefs.loadStoredApiKey(),
    );

    await tester.pumpWidget(
      AtmosApp(
        preferencesService: prefs,
        weatherRepository: WeatherRepository(service: service),
        locationService: _NoopLocationService(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/04_welcome_dark.png'),
    );
  });

  testWidgets('capture favorites screen dark screenshot', (tester) async {
    await _setPhoneViewport(tester);
    final prefs = await PreferencesService.create();
    await prefs.saveThemeMode(ThemeMode.dark);
    await prefs.saveStoredApiKey('configured-placeholder-for-ui-state');

    final service = OpenWeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
      apiKeyProvider: () => prefs.loadStoredApiKey(),
    );

    await tester.pumpWidget(
      AtmosApp(
        preferencesService: prefs,
        weatherRepository: WeatherRepository(service: service),
        locationService: _NoopLocationService(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byIcon(Icons.bookmarks_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(FavoritesScreen), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/05_favorites_dark.png'),
    );
  });
}
