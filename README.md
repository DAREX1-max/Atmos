# Atmos

<p align="center">
  <img src="assets/icon/atmos_logo.png" alt="Atmos Logo" width="112" />
</p>

**Atmos** is a modern, standalone Android weather application built with **Flutter** and **Dart**, powered by live data from the **OpenWeatherMap** REST API. It delivers real-time weather in Celsius (`°C`), 3-hour hourly intervals, a 5-day forecast with expandable daily insights, favorite city management, permission-first device location weather, and adaptive Light & Dark themes.

> **Live-Data Integrity:** Atmos never displays fabricated or fallback weather numbers. When no OpenWeatherMap API key is configured or a network/API error occurs, Atmos presents clear setup or recovery guidance.

---

## Features

- **City Search & Disambiguation:** Live search via OpenWeatherMap Geocoding API (`/geo/1.0/direct`) plus direct city query support and recent search history.
- **Current Weather & Atmospheric Metrics:** Displays current temperature (`°C`), condition summary, feels-like temperature, humidity, wind speed & compass direction, barometric pressure (`hPa`), visibility, cloud cover, and local sunrise/sunset times.
- **Hourly Forecast:** Horizontal 3-hour interval forecast for the next 24 hours in the destination city's local time, including precipitation probability.
- **5-Day Forecast:** Daily min/max temperature range bars scaled across the 5-day span, with tap-to-expand daily wind, humidity, and rain probability details.
- **Favorite Cities:** Save and manage favorite cities locally with `SharedPreferences`, including swipe-to-remove and one-tap switching.
- **Permission-First Location Weather:** Requests Android location permission explicitly (`ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION`) before querying coordinates through a native Kotlin `MethodChannel` (`LocationManager`), with graceful handling for denied permissions or disabled GPS.
- **Refresh & Robust Error Handling:** Pull-to-refresh and top-bar refresh action with dedicated handling for loading skeletons, offline/network errors, timeouts, invalid cities (`404`), invalid/unactivated keys (`401`), and rate limits (`429`).
- **Light & Dark Themes:** Dynamic atmospheric sky gradients, custom-painted weather illustrations, and high-contrast frosted cards supporting System, Light, and Dark modes.

---

## Screenshots

These screenshots are rendered directly from Atmos's Flutter UI without fabricated live weather data:

| API Key Required (Light) | API Key & Setup Guide (Dark) | Welcome & Location (Light) | Welcome & Location (Dark) | Favorite Cities (Dark) |
| :---: | :---: | :---: | :---: | :---: |
| ![API Key Required Light](screenshots/01_api_key_required_light.png) | ![API Setup Dark](screenshots/02_api_setup_dark.png) | ![Welcome Light](screenshots/03_welcome_light.png) | ![Welcome Dark](screenshots/04_welcome_dark.png) | ![Favorites Dark](screenshots/05_favorites_dark.png) |

> Once you configure your own OpenWeatherMap API key (see below), Atmos populates the live dashboard (`WeatherHeroCard`, `HourlyForecastStrip`, `MetricsGrid`, and `FiveDayForecastCard`) with real-time Celsius readings.

---

## OpenWeatherMap API Setup Instructions

Atmos keeps API credentials outside source control. You can obtain a free key and supply it either **at build time** (recommended for developer builds) or **inside the standalone APK** (convenient when installing the prebuilt APK directly on a phone).

### 1. Obtain a Free OpenWeatherMap API Key

1. Sign up for a free account at [https://openweathermap.org/](https://openweathermap.org/) and verify your email address.
2. Open **My API keys** in your OpenWeatherMap account dashboard.
3. Copy your existing default key or generate a new key.
4. **Activation note:** Newly created OpenWeatherMap keys typically take **10–15 minutes** to activate. Until active, API requests return HTTP `401`.

Atmos uses only endpoints included in the OpenWeatherMap **Free** tier:
- `/data/2.5/weather` (Current weather, `units=metric`)
- `/data/2.5/forecast` (5-day / 3-hour forecast, `units=metric`)
- `/geo/1.0/direct` & `/geo/1.0/reverse` (City search & reverse geocoding)

### 2. Configure the API Key

#### Option A: Standalone APK In-App Setup (No Rebuild Needed)
1. Install `build/app/outputs/flutter-apk/app-release.apk` on your Android device.
2. Launch **Atmos** and tap **Configure API Key**.
3. Paste your OpenWeatherMap key and tap **Verify & Save**. Atmos verifies the key against OpenWeatherMap and stores it locally on your device via `SharedPreferences`.

#### Option B: Build-Time Environment Configuration (Outside Source Control)
1. Copy `.env.json.example` to `.env.json` (`.env.json` is ignored by `.gitignore`):
   ```json
   {
     "OPENWEATHER_API_KEY": "your_actual_openweathermap_api_key"
   }
   ```
2. Run or build with `--dart-define-from-file=.env.json`:
   ```bash
   flutter run --dart-define-from-file=.env.json
   ```
   Or pass the key inline with `--dart-define`:
   ```bash
   flutter run --dart-define=OPENWEATHER_API_KEY=your_actual_key
   ```

---

## Building & Installing the Standalone Android APK

### Prebuilt Standalone APK
The release APK is generated at:
```text
build/app/outputs/flutter-apk/app-release.apk
```
To install it on a connected Android device over USB debugging:
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
Or copy `app-release.apk` to your Android phone and open it to install.

### Build From Source
```bash
# 1. Install dependencies
flutter pub get

# 2. Build standalone universal release APK (without baking a secret key)
flutter build apk --release

# Or build with your local .env.json key injected at compile time
flutter build apk --release --dart-define-from-file=.env.json
```

---

## Project Architecture

```text
lib/
├── main.dart                                # App bootstrap & edge-to-edge system UI
├── app.dart                                 # Provider wiring & MaterialApp theme config
├── core/
│   ├── config/app_config.dart               # Environment & runtime API key resolution
│   ├── errors/weather_exception.dart        # Typed network, API, city, & permission errors
│   ├── theme/
│   │   ├── atmos_theme.dart                 # Light/Dark Material 3 themes & AtmosColors
│   │   └── weather_palette.dart             # Condition-aware sky gradients & glow accents
│   └── utils/weather_formatters.dart        # °C, km/h, hPa, visibility, & city-clock formatters
├── data/
│   ├── models/                              # Structured immutable Dart JSON models
│   │   ├── city_location.dart
│   │   ├── current_weather.dart
│   │   ├── daily_forecast.dart
│   │   ├── forecast_item.dart
│   │   ├── weather_bundle.dart
│   │   └── weather_condition.dart
│   ├── repositories/
│   │   └── weather_repository.dart          # Parallel weather + forecast orchestration
│   └── services/
│       ├── location_service.dart            # Permission-gated GPS wrapper
│       ├── open_weather_service.dart        # OpenWeatherMap HTTP client & error mapping
│       └── preferences_service.dart         # Favorites, theme, recents, & device API key
├── state/
│   └── weather_provider.dart                # ChangeNotifier state management
└── ui/
    ├── screens/
    │   ├── home_screen.dart
    │   ├── search_screen.dart
    │   ├── favorites_screen.dart
    │   └── api_setup_screen.dart
    └── widgets/
        ├── atmospheric_background.dart
        ├── five_day_forecast_card.dart
        ├── hourly_forecast_strip.dart
        ├── metrics_grid.dart
        ├── shimmer_loading_view.dart
        ├── state_feedback_card.dart
        ├── weather_hero_card.dart
        └── weather_icon_painter.dart
android/
└── app/src/main/
    ├── AndroidManifest.xml                  # INTERNET & location permissions
    └── kotlin/com/atmos/weather/atmos/
        └── MainActivity.kt                  # Native Android LocationManager channel
```

---

## Testing & Static Analysis

```bash
flutter analyze
flutter test
```

- `test/open_weather_service_test.dart`: Verifies OpenWeatherMap JSON parsing, Celsius metrics, 5-day aggregation, geocoding, and error mapping (`401`, `404`, `429`, network, timeout, missing key) using `MockClient`.
- `test/weather_provider_test.dart`: Verifies state transitions, favorite persistence, theme cycling, and permission-denied/granted location flows.
- `test/widget_test.dart`: Verifies API setup gate, welcome state, city search flow, and live-shaped dashboard rendering.
- `test/screenshots_test.dart`: Verifies pixel-accurate Light & Dark screenshots in `screenshots/`.
