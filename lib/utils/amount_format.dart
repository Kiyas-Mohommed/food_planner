// 250.0 -> "250", 99.5 -> "99.5"
String formatAmount(double value) {
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
}