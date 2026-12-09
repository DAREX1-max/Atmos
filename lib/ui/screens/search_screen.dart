import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/atmos_theme.dart';
import '../../data/models/city_location.dart';
import '../../state/weather_provider.dart';
import '../widgets/atmospheric_background.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<WeatherProvider>().searchCities(value);
    });
  }

  Future<void> _selectCity(CityLocation city) async {
    final provider = context.read<WeatherProvider>();
    Navigator.of(context).pop();
    await provider.loadWeatherForLocation(city);
  }

  Future<void> _submitDirectCity(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final provider = context.read<WeatherProvider>();
    Navigator.of(context).pop();
    await provider.loadWeatherByCityName(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;
    final query = _controller.text.trim();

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
                      onPressed: () {
                        provider.clearSearch();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text(
                        'Search City',
                        style: textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onChanged: _onQueryChanged,
                  onSubmitted: _submitDirectCity,
                  decoration: InputDecoration(
                    hintText: 'Enter city name (e.g., Tokyo, London, Paris, FR)',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _controller.clear();
                              provider.clearSearch();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    if (query.isNotEmpty) ...[
                      if (provider.isSearching)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (provider.searchError != null)
                        _SearchMessageCard(
                          icon: Icons.error_outline_rounded,
                          message: provider.searchError!.message,
                        )
                      else ...[
                        if (provider.searchResults.isEmpty)
                          _SearchMessageCard(
                            icon: Icons.location_off_rounded,
                            message:
                                'No geocoding matches for "$query". You can still try searching it directly.',
                          )
                        else
                          ...provider.searchResults.map(
                            (city) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _CityResultTile(
                                city: city,
                                isFavorite: provider.isFavorite(city),
                                onTap: () => _selectCity(city),
                                onToggleFavorite: () =>
                                    provider.toggleFavorite(city),
                              ),
                            ),
                          ),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: () => _submitDirectCity(query),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: colors.cardBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.travel_explore_rounded),
                          label: Text('Search "$query" directly'),
                        ),
                      ],
                    ] else ...[
                      if (provider.recentSearches.isNotEmpty) ...[
                        Text('RECENT SEARCHES', style: textTheme.labelMedium),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: provider.recentSearches
                              .map(
                                (item) => ActionChip(
                                  avatar: const Icon(
                                    Icons.history_rounded,
                                    size: 16,
                                  ),
                                  label: Text(item),
                                  onPressed: () => _submitDirectCity(item),
                                ),
                              )
                              .toList(growable: false),
                        ),
                        const SizedBox(height: 22),
                      ],
                      if (provider.favorites.isNotEmpty) ...[
                        Text('SAVED FAVORITES', style: textTheme.labelMedium),
                        const SizedBox(height: 10),
                        ...provider.favorites.map(
                          (city) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _CityResultTile(
                              city: city,
                              isFavorite: true,
                              onTap: () => _selectCity(city),
                              onToggleFavorite: () =>
                                  provider.toggleFavorite(city),
                            ),
                          ),
                        ),
                      ] else if (provider.recentSearches.isEmpty)
                        const _SearchMessageCard(
                          icon: Icons.public_rounded,
                          message:
                              'Type a city name to find accurate matches with country and region disambiguation.',
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CityResultTile extends StatelessWidget {
  const _CityResultTile({
    required this.city,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final CityLocation city;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.cardSurface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.cardBorder),
          ),
          child: Row(
            children: [
              Icon(Icons.location_on_outlined, color: colors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(city.name, style: textTheme.titleMedium),
                    if (city.shortSubtitle.isNotEmpty)
                      Text(
                        city.shortSubtitle,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleFavorite,
                tooltip: isFavorite ? 'Remove favorite' : 'Save favorite',
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color:
                      isFavorite ? const Color(0xFFEF4444) : colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchMessageCard extends StatelessWidget {
  const _SearchMessageCard({
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.atmosColors;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
