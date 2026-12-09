import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city_location.dart';

/// Persists favorite cities, last selected city, theme mode, and optional
/// user-entered API key locally on the device.
class PreferencesService {
  PreferencesService(this._prefs);

  static const _favoritesKey = 'atmos_favorite_cities_v1';
  static const _lastCityKey = 'atmos_last_city_v1';
  static const _themeModeKey = 'atmos_theme_mode_v1';
  static const _apiKeyStorageKey = 'atmos_openweather_api_key_v1';
  static const _recentSearchesKey = 'atmos_recent_searches_v1';

  final SharedPreferences _prefs;

  static Future<PreferencesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  List<CityLocation> loadFavorites() {
    final raw = _prefs.getString(_favoritesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CityLocation.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveFavorites(List<CityLocation> favorites) async {
    final encoded = jsonEncode(favorites.map((c) => c.toJson()).toList());
    await _prefs.setString(_favoritesKey, encoded);
  }

  CityLocation? loadLastCity() {
    final raw = _prefs.getString(_lastCityKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return CityLocation.fromJson(decoded);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastCity(CityLocation? city) async {
    if (city == null) {
      await _prefs.remove(_lastCityKey);
      return;
    }
    await _prefs.setString(_lastCityKey, jsonEncode(city.toJson()));
  }

  List<String> loadRecentSearches() {
    return _prefs.getStringList(_recentSearchesKey) ?? const [];
  }

  Future<void> saveRecentSearches(List<String> searches) async {
    await _prefs.setStringList(_recentSearchesKey, searches);
  }

  ThemeMode loadThemeMode() {
    final value = _prefs.getString(_themeModeKey);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_themeModeKey, value);
  }

  String loadStoredApiKey() {
    return _prefs.getString(_apiKeyStorageKey)?.trim() ?? '';
  }

  Future<void> saveStoredApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await _prefs.remove(_apiKeyStorageKey);
    } else {
      await _prefs.setString(_apiKeyStorageKey, trimmed);
    }
  }
}
