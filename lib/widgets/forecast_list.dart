import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../models/weather_code.dart';
import '../utils/format.dart';

class ForecastList extends StatelessWidget {
  final List<DailyForecast> days;

  const ForecastList({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
          child: Text(
            'Прогноз на ${days.length} ${daysWord(days.length)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final day in days)
          Card(
            child: ListTile(
              leading: Icon(
                weatherIcon(day.weatherCode),
                color: weatherColor(day.weatherCode),
              ),
              title: Text(formatDay(day.date)),
              subtitle: Text(weatherDescription(day.weatherCode)),
              trailing: Text(
                '${formatTemp(day.minTemp)} / ${formatTemp(day.maxTemp)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );
  }
}
