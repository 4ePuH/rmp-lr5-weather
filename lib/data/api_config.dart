class ApiConfig {
  static const String geocodingUrl =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const String forecastUrl = 'https://api.open-meteo.com/v1/forecast';

  static const Duration timeout = Duration(seconds: 10);
  static const int forecastDays = 7;
}
