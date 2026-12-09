/// Typed error categories for weather fetching, location, and configuration.
enum WeatherErrorType {
  missingApiKey,
  invalidApiKey,
  cityNotFound,
  rateLimited,
  network,
  timeout,
  server,
  parsing,
  locationPermissionDenied,
  locationPermissionPermanentlyDenied,
  locationServicesDisabled,
  unknown,
}

class WeatherException implements Exception {
  const WeatherException({
    required this.type,
    required this.message,
    this.statusCode,
    this.details,
  });

  final WeatherErrorType type;
  final String message;
  final int? statusCode;
  final String? details;

  String get title => switch (type) {
        WeatherErrorType.missingApiKey => 'API Key Required',
        WeatherErrorType.invalidApiKey => 'Invalid or Inactive API Key',
        WeatherErrorType.cityNotFound => 'City Not Found',
        WeatherErrorType.rateLimited => 'Rate Limit Reached',
        WeatherErrorType.network => 'No Internet Connection',
        WeatherErrorType.timeout => 'Request Timed Out',
        WeatherErrorType.server => 'Weather Service Unavailable',
        WeatherErrorType.parsing => 'Unexpected Response',
        WeatherErrorType.locationPermissionDenied => 'Location Permission Needed',
        WeatherErrorType.locationPermissionPermanentlyDenied =>
          'Location Permission Disabled',
        WeatherErrorType.locationServicesDisabled => 'Location Services Off',
        WeatherErrorType.unknown => 'Something Went Wrong',
      };

  @override
  String toString() => 'WeatherException($type, $statusCode): $message';
}
