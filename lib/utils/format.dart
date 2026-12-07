String formatTemp(double temperature) => '${temperature.round()}°';

String daysWord(int n) {
  int lastTwo = n % 100;
  int last = n % 10;
  if (lastTwo >= 11 && lastTwo <= 14) return 'дней';
  if (last == 1) return 'день';
  if (last >= 2 && last <= 4) return 'дня';
  return 'дней';
}

String formatDay(DateTime date) {
  const weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '${weekdays[date.weekday - 1]}, $day.$month';
}
