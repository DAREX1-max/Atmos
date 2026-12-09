import 'package:flutter/material.dart';

import '../../core/errors/weather_exception.dart';
import '../../core/theme/atmos_theme.dart';
import '../../data/models/city_location.dart';
import '../../data/models/weather_condition.dart';
import 'weather_icon_painter.dart';

class WelcomeCitySelectionCard extends StatelessWidget {
  const WelcomeCitySelectionCard({
    super.key,
    required this.onSearchTap,
    required this.onUseLocationTap,
    required this.favorites,
    required this.onSelectFavorite,
    this.isLocating = false,
  });

  final VoidCallback onSearchTap;
  final VoidCallback onUseLocationTap;
  final List<CityLocation> favorites;
  final ValueChanged<CityLocation> onSelectFavorite;
  final bool isLocating;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          const AnimatedWeatherIcon(
            condition: WeatherCondition(
              id: 801,
              main: 'Clouds',
              description: 'Partly cloudy',
              iconCode: '02d',
            ),
            size: 108,
          ),
          const SizedBox(height: 16),
          Text(
            'Welcome to Atmos',
            style: textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Check real-time Celsius forecasts, hourly conditions, and 5-day outlooks for any city around the world.',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onSearchTap,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.search_rounded),
              label: const Text('Search City'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isLocating ? null : onUseLocationTap,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                side: BorderSide(color: colors.cardBorder, width: 1.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: isLocating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded),
              label: Text(
                isLocating
                    ? 'Requesting Location...'
                    : 'Use Current Location',
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Location permission is requested only when you tap "Use Current Location".',
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
            textAlign: TextAlign.center,
          ),
          if (favorites.isNotEmpty) ...[
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('SAVED FAVORITES', style: textTheme.labelMedium),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: favorites
                  .map(
                    (city) => ActionChip(
                      avatar: const Icon(Icons.favorite_rounded, size: 16),
                      label: Text(city.displayName),
                      onPressed: () => onSelectFavorite(city),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}

class ApiKeyRequiredCard extends StatelessWidget {
  const ApiKeyRequiredCard({
    super.key,
    required this.onConfigureTap,
  });

  final VoidCallback onConfigureTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.vpn_key_rounded,
              size: 32,
              color: colors.accent,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'OpenWeatherMap Key Required',
            style: textTheme.headlineMedium?.copyWith(fontSize: 22),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'Atmos fetches live weather strictly from OpenWeatherMap and never displays fabricated weather data. Add your free API key to begin.',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onConfigureTap,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.settings_suggest_rounded),
              label: const Text('Configure API Key'),
            ),
          ),
        ],
      ),
    );
  }
}

class WeatherErrorCard extends StatelessWidget {
  const WeatherErrorCard({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onSearchTap,
    required this.onOpenAppSettings,
    required this.onOpenLocationSettings,
    required this.onOpenApiSetup,
  });

  final WeatherException error;
  final VoidCallback onRetry;
  final VoidCallback onSearchTap;
  final VoidCallback onOpenAppSettings;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback onOpenApiSetup;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    final icon = switch (error.type) {
      WeatherErrorType.network || WeatherErrorType.timeout =>
        Icons.wifi_off_rounded,
      WeatherErrorType.cityNotFound => Icons.location_searching_rounded,
      WeatherErrorType.invalidApiKey || WeatherErrorType.missingApiKey =>
        Icons.key_off_rounded,
      WeatherErrorType.locationPermissionDenied ||
      WeatherErrorType.locationPermissionPermanentlyDenied ||
      WeatherErrorType.locationServicesDisabled =>
        Icons.location_disabled_rounded,
      _ => Icons.cloud_off_rounded,
    };

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 32,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            error.title,
            style: textTheme.headlineMedium?.copyWith(fontSize: 22),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            error.message,
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          if (error.type == WeatherErrorType.locationPermissionPermanentlyDenied)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onOpenAppSettings,
                icon: const Icon(Icons.settings_rounded),
                label: const Text('Open App Settings'),
              ),
            )
          else if (error.type == WeatherErrorType.locationServicesDisabled)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onOpenLocationSettings,
                icon: const Icon(Icons.gps_fixed_rounded),
                label: const Text('Enable Location Services'),
              ),
            )
          else if (error.type == WeatherErrorType.invalidApiKey ||
              error.type == WeatherErrorType.missingApiKey)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onOpenApiSetup,
                icon: const Icon(Icons.vpn_key_rounded),
                label: const Text('Open API Setup'),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onSearchTap,
              icon: const Icon(Icons.search_rounded),
              label: const Text('Search a City'),
            ),
          ),
        ],
      ),
    );
  }
}
