import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/theme/atmos_theme.dart';
import 'data/repositories/weather_repository.dart';
import 'data/services/location_service.dart';
import 'data/services/open_weather_service.dart';
import 'data/services/preferences_service.dart';
import 'state/weather_provider.dart';
import 'ui/screens/home_screen.dart';

class AtmosApp extends StatelessWidget {
  const AtmosApp({
    super.key,
    required this.preferencesService,
    this.weatherRepository,
    this.locationService,
    this.weatherProvider,
  });

  final PreferencesService preferencesService;
  final WeatherRepository? weatherRepository;
  final LocationService? locationService;
  final WeatherProvider? weatherProvider;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WeatherProvider>(
      create: (_) {
        if (weatherProvider != null) {
          return weatherProvider!..initialize();
        }
        final service = OpenWeatherService(
          apiKeyProvider: () => AppConfig.resolveApiKey(
            storedApiKey: preferencesService.loadStoredApiKey(),
          ),
        );
        final repo = weatherRepository ?? WeatherRepository(service: service);
        final loc = locationService ?? LocationService();
        return WeatherProvider(
          repository: repo,
          locationService: loc,
          preferencesService: preferencesService,
        )..initialize();
      },
      child: Consumer<WeatherProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'Atmos',
            debugShowCheckedModeBanner: false,
            themeMode: provider.themeMode,
            theme: AtmosTheme.light(),
            darkTheme: AtmosTheme.dark(),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
