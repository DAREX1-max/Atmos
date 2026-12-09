/// Environment configuration for Atmos.
///
/// Build-time API keys are injected via `--dart-define=OPENWEATHER_API_KEY=...`
/// or `--dart-define-from-file=.env.json` so credentials stay outside source control.
class AppConfig {
  const AppConfig._();

  static const String openWeatherBaseUrl = 'https://api.openweathermap.org';

  /// OpenWeatherMap API key supplied at compile time via `--dart-define`.
  static const String envOpenWeatherApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: '',
  );

  static const Duration apiTimeout = Duration(seconds: 15);

  /// Resolves the active API key, preferring a runtime user-configured key if
  /// present, and otherwise falling back to the compile-time environment key.
  static String resolveApiKey({String? storedApiKey}) {
    final stored = storedApiKey?.trim() ?? '';
    if (stored.isNotEmpty) {
      return stored;
    }
    return envOpenWeatherApiKey.trim();
  }

  static bool hasApiKey({String? storedApiKey}) {
    return resolveApiKey(storedApiKey: storedApiKey).isNotEmpty;
  }
}
