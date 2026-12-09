class CityLocation {
  const CityLocation({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.state,
  });

  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final String? state;

  /// Canonical storage key for deduplicating favorite cities.
  String get storageKey =>
      '${name.trim().toLowerCase()}|${country.trim().toLowerCase()}|${latitude.toStringAsFixed(2)},${longitude.toStringAsFixed(2)}';

  String get displayName {
    final parts = <String>[name];
    if (state != null && state!.trim().isNotEmpty && state != name) {
      parts.add(state!.trim());
    }
    if (country.trim().isNotEmpty) {
      parts.add(country.trim());
    }
    return parts.join(', ');
  }

  String get shortSubtitle {
    final parts = <String>[];
    if (state != null && state!.trim().isNotEmpty && state != name) {
      parts.add(state!.trim());
    }
    if (country.trim().isNotEmpty) {
      parts.add(country.trim());
    }
    return parts.join(', ');
  }

  bool isSamePlace(CityLocation other) {
    final sameName = name.trim().toLowerCase() == other.name.trim().toLowerCase();
    final sameCountry =
        country.trim().toLowerCase() == other.country.trim().toLowerCase();
    if (sameName && sameCountry) {
      final latDiff = (latitude - other.latitude).abs();
      final lonDiff = (longitude - other.longitude).abs();
      if (latDiff < 0.25 && lonDiff < 0.25) {
        return true;
      }
    }
    return storageKey == other.storageKey;
  }

  factory CityLocation.fromGeocodingJson(Map<String, dynamic> json) {
    return CityLocation(
      name: (json['name'] as String?) ?? '',
      country: (json['country'] as String?) ?? '',
      state: json['state'] as String?,
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lon'] as num).toDouble(),
    );
  }

  factory CityLocation.fromJson(Map<String, dynamic> json) {
    return CityLocation(
      name: (json['name'] as String?) ?? '',
      country: (json['country'] as String?) ?? '',
      state: json['state'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'country': country,
        'state': state,
        'latitude': latitude,
        'longitude': longitude,
      };
}
