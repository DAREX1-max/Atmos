import 'forecast_item.dart';
import 'weather_condition.dart';

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.condition,
    required this.precipitationProbability,
    required this.avgHumidity,
    required this.maxWindSpeed,
    required this.slots,
  });

  final DateTime date;
  final double tempMin;
  final double tempMax;
  final WeatherCondition condition;
  final double precipitationProbability;
  final int avgHumidity;
  final double maxWindSpeed;
  final List<ForecastItem> slots;
}
