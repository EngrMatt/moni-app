/// 千分位金額。整數不顯示小數，有角分才顯示兩位小數。
String formatMoney(num value) {
  final negative = value < 0;
  final cents = (value.abs() * 100).round();
  final whole = (cents ~/ 100).toString();
  final fraction = cents % 100;
  final out = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    final remaining = whole.length - i;
    if (i > 0 && remaining % 3 == 0) out.write(',');
    out.write(whole[i]);
  }
  if (fraction != 0) out.write('.${fraction.toString().padLeft(2, '0')}');
  final text = out.toString();
  return negative ? '-$text' : text;
}

const _weekdays = ['週一', '週二', '週三', '週四', '週五', '週六', '週日'];

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

/// API 的日期參數格式 yyyy-MM-dd。
String apiDate(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

DateTime parseApiDate(String value) {
  final parts = value.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}

/// 例如「11 月 4 日 · 週三」。
String formatDay(DateTime day) =>
    '${day.month} 月 ${day.day} 日 · ${_weekdays[day.weekday - 1]}';

/// 記帳頁用：今天、昨天會直接標示。
String formatDayWithHint(DateTime day, DateTime today) {
  final diff = dateOnly(today).difference(dateOnly(day)).inDays;
  final hint = switch (diff) {
    0 => '今天',
    1 => '昨天',
    _ => _weekdays[day.weekday - 1],
  };
  return '${day.month} 月 ${day.day} 日（$hint）';
}

String formatTime(DateTime value) {
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String greetingFor(DateTime now) {
  if (now.hour < 5) return '晚安';
  if (now.hour < 12) return '早安';
  if (now.hour < 18) return '午安';
  return '晚安';
}
