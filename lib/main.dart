import 'package:flutter/material.dart';

import 'data/weather_api_client.dart';
import 'data/weather_repository.dart';
import 'screens/weather_screen.dart';
import 'state/weather_state.dart';

void main() {
  final state = WeatherState(WeatherRepository(WeatherApiClient()));
  runApp(WeatherApp(state: state));
}

class WeatherApp extends StatelessWidget {
  final WeatherState state;

  const WeatherApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF1C1C1E);
    const panel = Color(0xFF2C2C2E);

    return MaterialApp(
      title: 'Погода',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF9F0A),
          onPrimary: Colors.black,
          surface: background,
          onSurfaceVariant: Color(0xFFD4D4D8),
        ),
        cardTheme: const CardThemeData(color: panel, elevation: 0),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(),
        ),
      ),
      builder: (context, child) => ColoredBox(
        color: background,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
      home: WeatherScreen(state: state),
    );
  }
}
