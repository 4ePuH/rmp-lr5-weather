import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

class WeatherApiClient {
  final http.Client client;

  WeatherApiClient({http.Client? client}) : client = client ?? http.Client();

  Future<List<dynamic>> searchCity(String name) async {
    final uri = Uri.parse(ApiConfig.geocodingUrl).replace(
      queryParameters: {
        'name': name,
        'count': '1',
        'language': 'ru',
        'format': 'json',
      },
    );
    final json = await _get(uri);
    final results = json['results'];
    if (results == null) return [];
    if (results is List<dynamic>) return results;
    throw ApiException('Некорректный ответ сервера');
  }

  Future<Map<String, dynamic>> fetchForecast(double lat, double lon) {
    final uri = Uri.parse(ApiConfig.forecastUrl).replace(
      queryParameters: {
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'weather_code,wind_speed_10m,surface_pressure',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'timezone': 'auto',
        'wind_speed_unit': 'ms',
        'forecast_days': ApiConfig.forecastDays.toString(),
      },
    );
    return _get(uri);
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    http.Response response;
    try {
      response = await client.get(uri).timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw ApiException('Сервер не отвечает');
    } catch (_) {
      throw ApiException('Нет подключения к интернету');
    }

    final status = response.statusCode;
    if (status != 200) {
      final message = switch (status) {
        400 => 'Неверный запрос к серверу погоды',
        404 => 'Данные не найдены (404)',
        429 => 'Слишком много запросов, подождите минуту',
        >= 500 => 'Ошибка сервера ($status), попробуйте позже',
        _ => 'Ошибка $status',
      };
      throw ApiException(message);
    }

    const invalidResponse = 'Сервер прислал некорректный ответ';
    Object? data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException(invalidResponse);
    }
    if (data is Map<String, dynamic>) return data;
    throw ApiException(invalidResponse);
  }
}
