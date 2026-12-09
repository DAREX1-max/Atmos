import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/errors/weather_exception.dart';
import '../../core/theme/atmos_theme.dart';
import '../../state/weather_provider.dart';
import '../widgets/atmos_logo.dart';
import '../widgets/atmospheric_background.dart';
import '../widgets/five_day_forecast_card.dart';
import '../widgets/hourly_forecast_strip.dart';
import '../widgets/metrics_grid.dart';
import '../widgets/shimmer_loading_view.dart';
import '../widgets/state_feedback_card.dart';
import '../widgets/weather_hero_card.dart';
import 'api_setup_screen.dart';
import 'favorites_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final condition = provider.weather?.current.condition;
    final colors = context.atmosColors;

    return Scaffold(
      body: AtmosphericBackground(
        condition: condition,
        child: SafeArea(
          child: Column(
            children: [
              _TopActionBar(
                provider: provider,
                onOpenSearch: () => _openSearch(context),
                onOpenFavorites: () => _openFavorites(context),
                onOpenSetup: () => _openSetup(context),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: provider.refreshWeather,
                  color: colors.accent,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: _buildBody(context, provider),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WeatherProvider provider) {
    switch (provider.status) {
      case WeatherViewStatus.needsApiKey:
        return ApiKeyRequiredCard(
          key: const ValueKey('needs-api-key'),
          onConfigureTap: () => _openSetup(context),
        );
      case WeatherViewStatus.needsCitySelection:
        return WelcomeCitySelectionCard(
          key: const ValueKey('needs-city'),
          onSearchTap: () => _openSearch(context),
          onUseLocationTap: provider.loadWeatherFromCurrentLocation,
          favorites: provider.favorites,
          onSelectFavorite: provider.loadWeatherForLocation,
          isLocating: provider.isLocating,
        );
      case WeatherViewStatus.loading:
        return const ShimmerLoadingView(key: ValueKey('loading'));
      case WeatherViewStatus.error:
        return WeatherErrorCard(
          key: ValueKey('error-${provider.error?.type}'),
          error: provider.error ??
              const WeatherException(
                type: WeatherErrorType.unknown,
                message: 'Could not load weather.',
              ),
          onRetry: provider.refreshWeather,
          onSearchTap: () => _openSearch(context),
          onOpenAppSettings: provider.openAppSettings,
          onOpenLocationSettings: provider.openLocationSettings,
          onOpenApiSetup: () => _openSetup(context),
        );
      case WeatherViewStatus.loaded:
        final bundle = provider.weather!;
        return Column(
          key: ValueKey('loaded-${bundle.current.location.storageKey}'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (provider.error != null) ...[
              _InlineErrorBanner(
                error: provider.error!,
                onDismiss: provider.dismissBannerError,
                onRetry: provider.refreshWeather,
              ),
              const SizedBox(height: 12),
            ],
            WeatherHeroCard(
              bundle: bundle,
              isFavorite: provider.isCurrentCityFavorite,
              onToggleFavorite: provider.toggleFavoriteCurrentCity,
            ),
            const SizedBox(height: 16),
            HourlyForecastStrip(
              items: bundle.hourly,
              timezoneOffsetSeconds: bundle.current.timezoneOffsetSeconds,
            ),
            const SizedBox(height: 16),
            MetricsGrid(weather: bundle.current),
            const SizedBox(height: 16),
            FiveDayForecastCard(
              days: bundle.daily,
              cityNowUnix: bundle.current.timestamp,
              timezoneOffsetSeconds: bundle.current.timezoneOffsetSeconds,
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                'Updated ${DateFormat('HH:mm').format(bundle.fetchedAt)} • OpenWeatherMap • °C',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ],
        );
    }
  }

  Future<void> _openSearch(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  Future<void> _openFavorites(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FavoritesScreen()),
    );
  }

  Future<void> _openSetup(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ApiSetupScreen()),
    );
  }
}

class _TopActionBar extends StatelessWidget {
  const _TopActionBar({
    required this.provider,
    required this.onOpenSearch,
    required this.onOpenFavorites,
    required this.onOpenSetup,
  });

  final WeatherProvider provider;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenSetup;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    final themeIcon = switch (provider.themeMode) {
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
      ThemeMode.system => Icons.brightness_auto_rounded,
    };

    final themeTooltip = switch (provider.themeMode) {
      ThemeMode.light => 'Theme: Light (tap to switch)',
      ThemeMode.dark => 'Theme: Dark (tap to switch)',
      ThemeMode.system => 'Theme: System (tap to switch)',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 14, 8),
      child: Row(
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: colors.cardSurface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AtmosLogo(size: 20),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      'Atmos',
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _ActionPillButton(
            icon: Icons.search_rounded,
            tooltip: 'Search city',
            onPressed: onOpenSearch,
          ),
          const SizedBox(width: 5),
          _ActionPillButton(
            icon: provider.isLocating
                ? Icons.gps_not_fixed_rounded
                : Icons.my_location_rounded,
            tooltip: 'Use current location',
            onPressed: provider.isLocating
                ? null
                : provider.loadWeatherFromCurrentLocation,
          ),
          const SizedBox(width: 5),
          _ActionPillButton(
            icon: Icons.bookmarks_outlined,
            tooltip: 'Favorite cities (${provider.favorites.length})',
            badgeCount: provider.favorites.length,
            onPressed: onOpenFavorites,
          ),
          const SizedBox(width: 5),
          _ActionPillButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Refresh weather',
            spinning: provider.isRefreshing,
            onPressed: provider.isRefreshing ? null : provider.refreshWeather,
          ),
          const SizedBox(width: 5),
          PopupMenuButton<String>(
            tooltip: 'Appearance & API Settings',
            padding: EdgeInsets.zero,
            onSelected: (value) {
              if (value == 'theme') {
                provider.cycleThemeMode();
              } else if (value == 'api') {
                onOpenSetup();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'theme',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(themeIcon),
                  title: Text(themeTooltip),
                ),
              ),
              const PopupMenuItem(
                value: 'api',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.vpn_key_outlined),
                  title: Text('API Key & Setup'),
                ),
              ),
            ],
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.cardSurface,
                shape: BoxShape.circle,
                border: Border.all(color: colors.cardBorder),
              ),
              child: Icon(themeIcon, size: 18, color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  const _ActionPillButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badgeCount = 0,
    this.spinning = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int badgeCount;
  final bool spinning;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;

    Widget iconWidget = Icon(icon, size: 18, color: colors.textPrimary);
    if (spinning) {
      iconWidget = const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          style: IconButton.styleFrom(
            backgroundColor: colors.cardSurface,
            side: BorderSide(color: colors.cardBorder),
            minimumSize: const Size(36, 36),
            fixedSize: const Size(36, 36),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: iconWidget,
        ),
        if (badgeCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badgeCount > 9 ? '9+' : '$badgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({
    required this.error,
    required this.onDismiss,
    required this.onRetry,
  });

  final WeatherException error;
  final VoidCallback onDismiss;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.atmosColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.cardSurfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.error.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: colorScheme.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error.message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 18),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
