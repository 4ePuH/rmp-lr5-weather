import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app/data/weather_api_client.dart';
import 'package:weather_app/data/weather_repository.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/state/weather_state.dart';

void main() {
  testWidgets('Избранное открывает свежий прогноз и позволяет удалить город', (
    tester,
  ) async {
    final queries = <String>[];
    final client = MockClient((request) async {
      final name = request.url.queryParameters['name'];
      if (name != null) {
        queries.add(name);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'results': [
                {'name': name, 'latitude': 55, 'longitude': 37},
              ],
            }),
          ),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'current': {
            'temperature_2m': 8,
            'apparent_temperature': 6,
            'relative_humidity_2m': 60,
            'wind_speed_10m': 2,
            'weather_code': 0,
          },
          'daily': {
            'time': ['2026-12-03'],
            'weather_code': [73],
            'temperature_2m_min': [-2],
            'temperature_2m_max': [1],
          },
        }),
        200,
      );
    });
    final state = WeatherState(
      WeatherRepository(WeatherApiClient(client: client)),
    );
    await tester.pumpWidget(WeatherApp(state: state));

    Future<void> search(String city) async {
      await tester.enterText(find.byType(TextField), city);
      await tester.tap(find.byTooltip('Найти'));
      await tester.pumpAndSettle();
    }

    await search('Москва');
    expect(find.text('Чт, 03.12'), findsOneWidget);
    expect(find.text('Прогноз на 1 день'), findsOneWidget);
    await tester.tap(find.byTooltip('В избранное'));
    await tester.pumpAndSettle();
    await search('Казань');
    await tester.tap(find.widgetWithText(ActionChip, 'Москва'));
    await tester.pumpAndSettle();
    expect(queries, ['Москва', 'Казань', 'Москва']);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Москва',
    );
    await tester.tap(find.byTooltip('Убрать из избранного'));
    await tester.pumpAndSettle();
    expect(find.byType(ActionChip), findsNothing);
    expect(find.byTooltip('В избранное'), findsOneWidget);
    final sun = tester.widget<Icon>(find.byIcon(Icons.wb_sunny));
    final snow = tester.widget<Icon>(find.byIcon(Icons.ac_unit));
    expect(sun.color, isNot(snow.color));
  });

  test(
    'Некорректный ответ поиска переводит экран в состояние ошибки',
    () async {
      final client = MockClient(
        (_) async => http.Response('{"results":42}', 200),
      );
      final state = WeatherState(
        WeatherRepository(WeatherApiClient(client: client)),
      );
      await state.search('Тюмень');
      expect(state.status, WeatherStatus.error);
      expect(state.errorMessage, isNotEmpty);
    },
  );
}
