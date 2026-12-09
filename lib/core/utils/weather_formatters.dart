import 'package:intl/intl.dart';

class WeatherFormatters {
  const WeatherFormatters._();

  static String formatTemp(double celsius, {bool showUnit = true}) {
    final rounded = celsius.round();
    return showUnit ? '$rounded°C' : '$rounded°';
  }

  static String formatWindSpeed(double metersPerSecond) {
    final kmh = metersPerSecond * 3.6;
    return '${kmh.toStringAsFixed(1)} km/h';
  }

  static String formatPressure(int hPa) => '$hPa hPa';

  static String formatHumidity(int percent) => '$percent%';

  static String formatVisibility(int? meters) {
    if (meters == null) return '—';
    if (meters >= 1000) {
      final km = meters / 1000.0;
      return '${km.toStringAsFixed(km >= 10 ? 0 : 1)} km';
    }
    return '$meters m';
  }

  static String formatPrecipitationChance(double? pop) {
    if (pop == null) return '0%';
    return '${(pop * 100).round()}%';
  }

  static String formatWindDirection(int? degrees) {
    if (degrees == null) return '';
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = (((degrees % 360) + 360) % 360 / 45).round() % 8;
    return directions[index];
  }

  /// Converts a UTC timestamp + OpenWeatherMap timezone shift (in seconds)
  /// into a shifted DateTime representing wall-clock time in that city.
  static DateTime cityWallClockTime(int unixSeconds, int timezoneOffsetSeconds) {
    return DateTime.fromMillisecondsSinceEpoch(
      (unixSeconds + timezoneOffsetSeconds) * 1000,
      isUtc: true,
    );
  }

  static String formatCityClock(int unixSeconds, int timezoneOffsetSeconds) {
    final local = cityWallClockTime(unixSeconds, timezoneOffsetSeconds);
    return DateFormat('EEE, MMM d • HH:mm').format(local);
  }

  static String formatHourLabel(int unixSeconds, int timezoneOffsetSeconds) {
    final local = cityWallClockTime(unixSeconds, timezoneOffsetSeconds);
    return DateFormat('HH:mm').format(local);
  }

  static String formatTimeOfDay(int unixSeconds, int timezoneOffsetSeconds) {
    final local = cityWallClockTime(unixSeconds, timezoneOffsetSeconds);
    return DateFormat('HH:mm').format(local);
  }

  static String formatDayName(DateTime date, DateTime cityToday) {
    final target = DateTime.utc(date.year, date.month, date.day);
    final today = DateTime.utc(cityToday.year, cityToday.month, cityToday.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return DateFormat('EEEE').format(target);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('MMM d').format(date);
  }

  static String capitalizeWords(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split(RegExp(r'\s+'))
        .map((word) {
          if (word.isEmpty) return word;
          return '${word[0].toUpperCase()}${word.substring(1)}';
        })
        .join(' ');
  }
}
