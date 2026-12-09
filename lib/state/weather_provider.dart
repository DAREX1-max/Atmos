import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../core/errors/weather_exception.dart';
import '../data/models/city_location.dart';
import '../data/models/weather_bundle.dart';
import '../data/repositories/weather_repository.dart';
import '../data/services/location_service.dart';
import '../data/services/preferences_service.dart';

enum WeatherViewStatus {
  needsApiKey,
  needsCitySelection,
  loading,
  loaded,
  error,
}

class WeatherProvider extends ChangeNotifier {
  WeatherProvider({
    required this.repository,
    required this.locationService,
    required this.preferencesService,
  });

  final WeatherRepository repository;
  final LocationService locationService;
  final PreferencesService preferencesService;

  WeatherViewStatus _status = WeatherViewStatus.needsCitySelection;
  WeatherBundle? _weather;
  WeatherException? _error;
  List<CityLocation> _favorites = const [];
  List<String> _recentSearches = const [];
  CityLocation? _lastSelectedCity;
  String? _lastQueryCityName;
  bool _isRefreshing = false;
  bool _isSearching = false;
  bool _isLocating = false;
  List<CityLocation> _searchResults = const [];
  WeatherException? _searchError;
  ThemeMode _themeMode = ThemeMode.system;
  String _storedApiKey = '';
  bool _initialized = false;

  WeatherViewStatus get status => _status;
  WeatherBundle? get weather => _weather;
  WeatherException? get error => _error;
  List<CityLocation> get favorites => List.unmodifiable(_favorites);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  CityLocation? get lastSelectedCity => _lastSelectedCity;
  bool get isRefreshing => _isRefreshing;
  bool get isSearching => _isSearching;
  bool get isLocating => _isLocating;
  List<CityLocation> get searchResults => List.unmodifiable(_searchResults);
  WeatherException? get searchError => _searchError;
  ThemeMode get themeMode => _themeMode;
  String get storedApiKey => _storedApiKey;
  bool get isUsingEnvApiKey =>
      _storedApiKey.trim().isEmpty &&
      AppConfig.envOpenWeatherApiKey.trim().isNotEmpty;

  String get activeApiKey =>
      AppConfig.resolveApiKey(storedApiKey: _storedApiKey);
  bool get hasApiKey => activeApiKey.isNotEmpty;

  bool get isCurrentCityFavorite {
    final currentCity = _weather?.current.location;
    if (currentCity == null) return false;
    return isFavorite(currentCity);
  }

  bool isFavorite(CityLocation city) {
    return _favorites.any((fav) => fav.isSamePlace(city));
  }

  /// Loads persisted settings and restores the last city weather if an API key
  /// is configured. Never silently requests location or uses fake data.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    _favorites = preferencesService.loadFavorites();
    _recentSearches = preferencesService.loadRecentSearches();
    _lastSelectedCity = preferencesService.loadLastCity();
    _themeMode = preferencesService.loadThemeMode();
    _storedApiKey = preferencesService.loadStoredApiKey();

    if (!hasApiKey) {
      _status = WeatherViewStatus.needsApiKey;
      notifyListeners();
      return;
    }

    if (_lastSelectedCity != null) {
      await loadWeatherForLocation(_lastSelectedCity!);
      return;
    }

    if (_favorites.isNotEmpty) {
      await loadWeatherForLocation(_favorites.first);
      return;
    }

    // Check if location permission was ALREADY granted previously; only then
    // auto-detect on launch without prompting unexpectedly.
    final alreadyGranted = await locationService.isPermissionGranted();
    if (alreadyGranted) {
      await loadWeatherFromCurrentLocation();
      return;
    }

    _status = WeatherViewStatus.needsCitySelection;
    notifyListeners();
  }

  Future<void> cycleThemeMode() async {
    final next = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await preferencesService.saveThemeMode(mode);
  }

  Future<void> saveAndVerifyApiKey(String key) async {
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      throw const WeatherException(
        type: WeatherErrorType.missingApiKey,
        message: 'Please paste your OpenWeatherMap API key.',
      );
    }
    await repository.validateApiKey(trimmed);
    _storedApiKey = trimmed;
    await preferencesService.saveStoredApiKey(trimmed);
    _error = null;

    if (_lastSelectedCity != null) {
      await loadWeatherForLocation(_lastSelectedCity!);
    } else if (_favorites.isNotEmpty) {
      await loadWeatherForLocation(_favorites.first);
    } else {
      _status = WeatherViewStatus.needsCitySelection;
      notifyListeners();
    }
  }

  Future<void> clearStoredApiKey() async {
    _storedApiKey = '';
    await preferencesService.saveStoredApiKey('');
    if (!hasApiKey) {
      _weather = null;
      _status = WeatherViewStatus.needsApiKey;
    }
    notifyListeners();
  }

  Future<void> loadWeatherByCityName(String cityName) async {
    final trimmed = cityName.trim();
    if (trimmed.isEmpty) return;

    if (!hasApiKey) {
      _status = WeatherViewStatus.needsApiKey;
      notifyListeners();
      return;
    }

    _lastQueryCityName = trimmed;
    _error = null;
    if (_weather == null) {
      _status = WeatherViewStatus.loading;
    } else {
      _isRefreshing = true;
    }
    notifyListeners();

    try {
      final bundle = await repository.getWeatherForCityName(trimmed);
      _weather = bundle;
      _lastSelectedCity = bundle.current.location;
      _status = WeatherViewStatus.loaded;
      _error = null;
      await preferencesService.saveLastCity(bundle.current.location);
      await _recordRecentSearch(bundle.current.location.displayName);
    } on WeatherException catch (e) {
      _error = e;
      if (e.type == WeatherErrorType.missingApiKey) {
        _status = WeatherViewStatus.needsApiKey;
      } else if (_weather == null) {
        _status = WeatherViewStatus.error;
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> loadWeatherForLocation(
    CityLocation location, {
    bool isFromDeviceLocation = false,
  }) async {
    if (!hasApiKey) {
      _status = WeatherViewStatus.needsApiKey;
      notifyListeners();
      return;
    }

    _lastQueryCityName = null;
    _error = null;
    if (_weather == null) {
      _status = WeatherViewStatus.loading;
    } else {
      _isRefreshing = true;
    }
    notifyListeners();

    try {
      final bundle = await repository.getWeatherForLocation(
        location,
        isFromDeviceLocation: isFromDeviceLocation,
      );
      _weather = bundle;
      _lastSelectedCity = bundle.current.location;
      _status = WeatherViewStatus.loaded;
      _error = null;
      await preferencesService.saveLastCity(bundle.current.location);
      await _recordRecentSearch(bundle.current.location.displayName);
    } on WeatherException catch (e) {
      _error = e;
      if (e.type == WeatherErrorType.missingApiKey) {
        _status = WeatherViewStatus.needsApiKey;
      } else if (_weather == null) {
        _status = WeatherViewStatus.error;
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> loadWeatherFromCurrentLocation() async {
    if (!hasApiKey) {
      _status = WeatherViewStatus.needsApiKey;
      notifyListeners();
      return;
    }

    _isLocating = true;
    _error = null;
    if (_weather == null) {
      _status = WeatherViewStatus.loading;
    } else {
      _isRefreshing = true;
    }
    notifyListeners();

    try {
      final coords = await locationService.requestPermissionAndGetCoordinates();
      final bundle = await repository.getWeatherForCoordinates(
        latitude: coords.latitude,
        longitude: coords.longitude,
        isFromDeviceLocation: true,
      );
      _weather = bundle;
      _lastSelectedCity = bundle.current.location;
      _lastQueryCityName = null;
      _status = WeatherViewStatus.loaded;
      _error = null;
      await preferencesService.saveLastCity(bundle.current.location);
    } on WeatherException catch (e) {
      _error = e;
      if (e.type == WeatherErrorType.missingApiKey) {
        _status = WeatherViewStatus.needsApiKey;
      } else if (_weather == null) {
        _status = WeatherViewStatus.error;
      }
    } finally {
      _isLocating = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> refreshWeather() async {
    if (!hasApiKey) {
      _status = WeatherViewStatus.needsApiKey;
      notifyListeners();
      return;
    }

    if (_weather != null) {
      if (_weather!.isFromDeviceLocation) {
        await loadWeatherFromCurrentLocation();
      } else {
        await loadWeatherForLocation(_weather!.current.location);
      }
      return;
    }

    if (_lastSelectedCity != null) {
      await loadWeatherForLocation(_lastSelectedCity!);
    } else if (_lastQueryCityName != null) {
      await loadWeatherByCityName(_lastQueryCityName!);
    } else {
      _status = WeatherViewStatus.needsCitySelection;
      notifyListeners();
    }
  }

  Future<void> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _searchResults = const [];
      _searchError = null;
      _isSearching = false;
      notifyListeners();
      return;
    }

    if (!hasApiKey) {
      _searchResults = const [];
      _searchError = const WeatherException(
        type: WeatherErrorType.missingApiKey,
        message: 'Configure your OpenWeatherMap API key first to search cities.',
      );
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      final results = await repository.searchCities(trimmed);
      _searchResults = results;
    } on WeatherException catch (e) {
      _searchError = e;
      _searchResults = const [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = const [];
    _searchError = null;
    _isSearching = false;
    notifyListeners();
  }

  Future<void> toggleFavoriteCurrentCity() async {
    final currentCity = _weather?.current.location;
    if (currentCity == null) return;
    await toggleFavorite(currentCity);
  }

  Future<void> toggleFavorite(CityLocation city) async {
    final existingIndex =
        _favorites.indexWhere((fav) => fav.isSamePlace(city));
    final updated = List<CityLocation>.from(_favorites);
    if (existingIndex >= 0) {
      updated.removeAt(existingIndex);
    } else {
      updated.insert(0, city);
    }
    _favorites = updated;
    notifyListeners();
    await preferencesService.saveFavorites(updated);
  }

  Future<void> removeFavorite(CityLocation city) async {
    final updated =
        _favorites.where((fav) => !fav.isSamePlace(city)).toList(growable: false);
    _favorites = updated;
    notifyListeners();
    await preferencesService.saveFavorites(updated);
  }

  Future<void> _recordRecentSearch(String label) async {
    final normalized = label.trim();
    if (normalized.isEmpty) return;
    final updated = [
      normalized,
      ..._recentSearches.where(
        (item) => item.toLowerCase() != normalized.toLowerCase(),
      ),
    ].take(6).toList(growable: false);
    _recentSearches = updated;
    await preferencesService.saveRecentSearches(updated);
  }

  Future<void> openAppSettings() => locationService.openAppPermissionSettings();

  Future<void> openLocationSettings() => locationService.openLocationSettings();

  void dismissBannerError() {
    if (_error != null && _weather != null) {
      _error = null;
      notifyListeners();
    }
  }
}
