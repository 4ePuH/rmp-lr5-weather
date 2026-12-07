import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../state/weather_state.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/forecast_list.dart';

class WeatherScreen extends StatefulWidget {
  final WeatherState state;

  const WeatherScreen({super.key, required this.state});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController cityController = TextEditingController();

  WeatherState get state => widget.state;

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  void search([String? city]) {
    if (city != null) cityController.text = city;
    FocusScope.of(context).unfocus();
    state.search(cityController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Погода')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            children: [
              _buildSearchField(),
              if (state.favorites.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final city in state.favorites)
                      ActionChip(
                        label: Text(city),
                        onPressed: () => search(city),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _buildBody(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: cityController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Город, например Москва',
        errorText: state.inputError,
        suffixIcon: IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Найти',
          onPressed: state.status == WeatherStatus.loading ? null : search,
        ),
      ),
      onSubmitted: (_) => search(),
    );
  }

  Widget _buildBody() {
    switch (state.status) {
      case WeatherStatus.initial:
        return const _Message(
          icon: Icons.travel_explore,
          text: 'Введите город, чтобы узнать погоду',
        );
      case WeatherStatus.loading:
        return const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        );
      case WeatherStatus.notFound:
        return _Message(
          icon: Icons.search_off,
          text: 'Город «${state.lastQuery}» не найден.\nПроверьте название',
        );
      case WeatherStatus.error:
        return _Message(
          icon: Icons.cloud_off,
          text: state.errorMessage ?? 'Ошибка',
          onRetry: state.retry,
        );
      case WeatherStatus.success:
        return _buildWeather(state.weather!);
    }
  }

  Widget _buildWeather(Weather weather) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CurrentWeatherCard(
          weather: weather,
          isFavorite: state.favorites.contains(weather.city.name),
          onToggleFavorite: () => state.toggleFavorite(weather.city.name),
        ),
        const SizedBox(height: 8),
        ForecastList(days: weather.daily),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  const _Message({required this.icon, required this.text, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64),
          const SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ],
      ),
    );
  }
}
