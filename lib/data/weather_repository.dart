import '../models/city.dart';
import '../models/weather.dart';
import 'weather_api_client.dart';

class WeatherRepository {
  final WeatherApiClient api;

  WeatherRepository(this.api);

  Future<Weather?> getWeather(String query) async {
    final results = await api.searchCity(query);
    if (results.isEmpty) return null;

    try {
      final city = City.fromJson(results.first as Map<String, dynamic>);
      final json = await api.fetchForecast(city.latitude, city.longitude);
      return Weather.fromJson(json, city);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Не удалось разобрать ответ сервера');
    }
  }
}
