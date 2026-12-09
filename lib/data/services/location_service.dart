import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../../core/errors/weather_exception.dart';

class DeviceCoordinates {
  const DeviceCoordinates({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

/// Handles runtime location permission checks and Android native location lookup.
///
/// Never queries device coordinates unless location permission is granted.
class LocationService {
  LocationService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('com.atmos.weather/location');

  final MethodChannel _channel;

  Future<bool> isPermissionGranted() async {
    try {
      final status = await ph.Permission.locationWhenInUse.status;
      return status.isGranted || status.isLimited;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> isLocationServiceEnabled() async {
    try {
      final enabled =
          await _channel.invokeMethod<bool>('isLocationServiceEnabled');
      return enabled ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Requests permission if needed and retrieves the device coordinates.
  Future<DeviceCoordinates> requestPermissionAndGetCoordinates() async {
    ph.PermissionStatus status;
    try {
      status = await ph.Permission.locationWhenInUse.status;
      if (!status.isGranted && !status.isLimited) {
        if (status.isPermanentlyDenied) {
          throw const WeatherException(
            type: WeatherErrorType.locationPermissionPermanentlyDenied,
            message:
                'Location access is permanently denied. Enable it in App Settings to fetch local weather.',
          );
        }
        status = await ph.Permission.locationWhenInUse.request();
      }
    } on WeatherException {
      rethrow;
    } on MissingPluginException {
      throw const WeatherException(
        type: WeatherErrorType.unknown,
        message: 'Location permissions are only supported on mobile builds.',
      );
    }

    if (status.isPermanentlyDenied) {
      throw const WeatherException(
        type: WeatherErrorType.locationPermissionPermanentlyDenied,
        message:
            'Location access is permanently denied. Enable it in App Settings to fetch local weather.',
      );
    }

    if (!status.isGranted && !status.isLimited) {
      throw const WeatherException(
        type: WeatherErrorType.locationPermissionDenied,
        message:
            'Location permission was denied. You can still search for any city manually.',
      );
    }

    try {
      final map =
          await _channel.invokeMapMethod<String, dynamic>('getCurrentPosition');
      if (map == null ||
          map['latitude'] == null ||
          map['longitude'] == null) {
        throw const WeatherException(
          type: WeatherErrorType.unknown,
          message: 'Unable to read GPS coordinates from this device.',
        );
      }
      return DeviceCoordinates(
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
      );
    } on PlatformException catch (e) {
      switch (e.code) {
        case 'PERMISSION_DENIED':
          throw const WeatherException(
            type: WeatherErrorType.locationPermissionDenied,
            message: 'Location permission is required to detect your city.',
          );
        case 'LOCATION_SERVICES_DISABLED':
          throw const WeatherException(
            type: WeatherErrorType.locationServicesDisabled,
            message:
                'Device location (GPS) is turned off. Enable Location Services or search a city manually.',
          );
        case 'TIMEOUT':
          throw const WeatherException(
            type: WeatherErrorType.timeout,
            message:
                'Timed out waiting for a GPS fix. Try again outdoors or search by city name.',
          );
        default:
          throw WeatherException(
            type: WeatherErrorType.unknown,
            message: e.message ?? 'Could not obtain device location.',
          );
      }
    } on MissingPluginException {
      throw const WeatherException(
        type: WeatherErrorType.unknown,
        message: 'Native location service is unavailable on this platform.',
      );
    }
  }

  Future<bool> openAppPermissionSettings() async {
    try {
      return await ph.openAppSettings();
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> openLocationSettings() async {
    try {
      await _channel.invokeMethod('openLocationSettings');
    } on MissingPluginException {
      // No-op on unsupported platforms.
    }
  }
}
