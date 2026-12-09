import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/atmos_theme.dart';
import '../../state/weather_provider.dart';
import '../widgets/atmospheric_background.dart';
import 'search_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;
    final favorites = provider.favorites;

    return Scaffold(
      body: AtmosphericBackground(
        condition: provider.weather?.current.condition,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text(
                        'Favorite Cities',
                        style: textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SearchScreen(),
                          ),
                        );
                      },
                      tooltip: 'Add city',
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: favorites.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: colors.cardSurface,
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(color: colors.cardBorder),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.favorite_border_rounded,
                                  size: 46,
                                  color: colors.accent,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'No Saved Cities Yet',
                                  style: textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Search for a city and tap the heart icon to pin it here for one-tap weather updates.',
                                  style: textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 18),
                                FilledButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const SearchScreen(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.search_rounded),
                                  label: const Text('Find a City'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: favorites.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final city = favorites[index];
                          final isActive = provider.weather?.current.location
                                  .isSamePlace(city) ??
                              false;

                          return Dismissible(
                            key: ValueKey(city.storageKey),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.error,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) => provider.removeFavorite(city),
                            child: Material(
                              color: colors.cardSurface,
                              borderRadius: BorderRadius.circular(20),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () async {
                                  Navigator.of(context).pop();
                                  await provider.loadWeatherForLocation(city);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isActive
                                          ? colors.accent
                                          : colors.cardBorder,
                                      width: isActive ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.location_city_rounded,
                                        color: isActive
                                            ? colors.accent
                                            : colors.textMuted,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              city.name,
                                              style: textTheme.titleMedium,
                                            ),
                                            if (city.shortSubtitle.isNotEmpty)
                                              Text(
                                                city.shortSubtitle,
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                  color: colors.textMuted,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (isActive)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.accent
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            'Active',
                                            style: textTheme.labelMedium
                                                ?.copyWith(color: colors.accent),
                                          ),
                                        ),
                                      const SizedBox(width: 6),
                                      IconButton(
                                        onPressed: () =>
                                            provider.removeFavorite(city),
                                        tooltip: 'Remove from favorites',
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
