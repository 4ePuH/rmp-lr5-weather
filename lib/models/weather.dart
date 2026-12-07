import 'city.dart';

class CurrentWeather {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final double? pressure;
  final int weatherCode;

  const CurrentWeather({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.weatherCode,
  });

  // Перевод из гПа в мм рт. ст.
  int? get pressureMmHg =>
      pressure == null ? null : (pressure! * 0.750062).round();

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      temperature: (json['temperature_2m'] as num).toDouble(),
      feelsLike: (json['apparent_temperature'] as num).toDouble(),
      humidity: (json['relative_humidity_2m'] as num).round(),
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
      pressure: (json['surface_pressure'] as num?)?.toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
    );
  }
}

class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double minTemp;
  final double maxTemp;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.minTemp,
    required this.maxTemp,
  });
}

class Weather {
  final City city;
  final CurrentWeather current;
  final List<DailyForecast> daily;

  const Weather({
    required this.city,
    required this.current,
    required this.daily,
  });

  factory Weather.fromJson(Map<String, dynamic> json, City city) {
    final daily = json['daily'] as Map<String, dynamic>;
    final times = daily['time'] as List<dynamic>;
    final codes = daily['weather_code'] as List<dynamic>;
    final maxs = daily['temperature_2m_max'] as List<dynamic>;
    final mins = daily['temperature_2m_min'] as List<dynamic>;

    final days = <DailyForecast>[];
    for (int i = 0; i < times.length; i++) {
      days.add(
        DailyForecast(
          date: DateTime.parse(times[i] as String),
          weatherCode: (codes[i] as num).toInt(),
          maxTemp: (maxs[i] as num).toDouble(),
          minTemp: (mins[i] as num).toDouble(),
        ),
      );
    }

    return Weather(
      city: city,
      current: CurrentWeather.fromJson(json['current'] as Map<String, dynamic>),
      daily: days,
    );
  }
}
