String formatMoney(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  final text = out.toString();
  return negative ? '-$text' : text;
}

int goalProgressPercent(num current, num target) {
  if (target <= 0) return 0;
  final pct = (current / target * 100).round();
  return pct > 100 ? 100 : pct;
}
