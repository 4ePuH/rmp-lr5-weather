import 'package:flutter/foundation.dart';

import '../data/weather_api_client.dart';
import '../data/weather_repository.dart';
import '../models/weather.dart';

enum WeatherStatus { initial, loading, success, notFound, error }

class WeatherState extends ChangeNotifier {
  final WeatherRepository repository;

  WeatherState(this.repository);

  WeatherStatus status = WeatherStatus.initial;
  Weather? weather;
  String? errorMessage;
  String? inputError;
  String lastQuery = '';

  final favorites = <String>{};

  void toggleFavorite(String city) {
    if (favorites.contains(city)) {
      favorites.remove(city);
    } else {
      favorites.add(city);
    }
    notifyListeners();
  }

  // Показываем только результат последнего поиска.
  int _requestId = 0;

  Future<void> search(String query) async {
    final city = query.trim();
    if (city.isEmpty) {
      inputError = 'Введите название города';
      notifyListeners();
      return;
    }

    inputError = null;
    errorMessage = null;
    lastQuery = city;
    status = WeatherStatus.loading;
    notifyListeners();

    final myId = ++_requestId;
    try {
      final result = await repository.getWeather(city);
      if (myId != _requestId) return;
      weather = result;
      status = result == null ? WeatherStatus.notFound : WeatherStatus.success;
    } on ApiException catch (e) {
      if (myId != _requestId) return;
      weather = null;
      errorMessage = e.message;
      status = WeatherStatus.error;
    }
    notifyListeners();
  }

  Future<void> retry() => search(lastQuery);
}
