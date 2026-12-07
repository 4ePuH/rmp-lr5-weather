import 'package:flutter/material.dart';

// Коды погоды WMO из Open-Meteo.
String weatherDescription(int code) => switch (code) {
  0 => 'Ясно',
  1 => 'Преимущественно ясно',
  2 => 'Переменная облачность',
  3 => 'Пасмурно',
  45 || 48 => 'Туман',
  51 || 53 || 55 => 'Морось',
  56 || 57 => 'Ледяная морось',
  61 => 'Небольшой дождь',
  63 => 'Дождь',
  65 => 'Сильный дождь',
  66 || 67 => 'Ледяной дождь',
  71 => 'Небольшой снег',
  73 => 'Снег',
  75 => 'Сильный снег',
  77 => 'Снежная крупа',
  80 || 81 || 82 => 'Ливень',
  85 || 86 => 'Снегопад',
  95 => 'Гроза',
  96 || 99 => 'Гроза с градом',
  _ => 'Неизвестно',
};

IconData weatherIcon(int code) {
  if (code == 0 || code == 1) return Icons.wb_sunny;
  if (code == 2) return Icons.wb_cloudy;
  if (code == 3) return Icons.cloud;
  if (code == 45 || code == 48) return Icons.foggy;
  if (code >= 51 && code <= 57) return Icons.grain;
  if (code >= 61 && code <= 67) return Icons.water_drop;
  if (code >= 71 && code <= 77) return Icons.ac_unit;
  if (code >= 80 && code <= 82) return Icons.umbrella;
  if (code == 85 || code == 86) return Icons.cloudy_snowing;
  if (code >= 95) return Icons.thunderstorm;
  return Icons.help_outline;
}

Color weatherColor(int code) {
  if (code == 0 || code == 1) return Colors.orange;
  if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
    return Colors.lightBlue;
  }
  if (code >= 95) return Colors.deepPurple.shade200;
  return Colors.blueGrey.shade200;
}
