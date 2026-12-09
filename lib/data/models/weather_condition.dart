enum WeatherConditionType {
  clear,
  partlyCloudy,
  cloudy,
  rain,
  drizzle,
  thunderstorm,
  snow,
  mist,
}

class WeatherCondition {
  const WeatherCondition({
    required this.id,
    required this.main,
    required this.description,
    required this.iconCode,
  });

  final int id;
  final String main;
  final String description;
  final String iconCode;

  bool get isNight => iconCode.endsWith('n');

  WeatherConditionType get type {
    if (id >= 200 && id < 300) return WeatherConditionType.thunderstorm;
    if (id >= 300 && id < 400) return WeatherConditionType.drizzle;
    if (id >= 500 && id < 600) return WeatherConditionType.rain;
    if (id >= 600 && id < 700) return WeatherConditionType.snow;
    if (id >= 700 && id < 800) return WeatherConditionType.mist;
    if (id == 800) return WeatherConditionType.clear;
    if (id == 801 || id == 802) return WeatherConditionType.partlyCloudy;
    return WeatherConditionType.cloudy;
  }

  factory WeatherCondition.fromJson(Map<String, dynamic> json) {
    return WeatherCondition(
      id: (json['id'] as num?)?.toInt() ?? 800,
      main: (json['main'] as String?) ?? 'Clear',
      description: (json['description'] as String?) ?? 'Clear sky',
      iconCode: (json['icon'] as String?) ?? '01d',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'main': main,
        'description': description,
        'icon': iconCode,
      };

  WeatherCondition copyWith({
    int? id,
    String? main,
    String? description,
    String? iconCode,
  }) {
    return WeatherCondition(
      id: id ?? this.id,
      main: main ?? this.main,
      description: description ?? this.description,
      iconCode: iconCode ?? this.iconCode,
    );
  }
}
