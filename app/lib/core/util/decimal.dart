final _decimal = RegExp(r'^-?(\d+[.,]?\d*|[.,]\d+)$');

/// "172.5" or "172,5" as a number; null when it is not one (also for
/// "Infinity", "NaN" and exponent forms such as "1e3").
double? parseDecimal(String text) {
  final t = text.trim();
  return _decimal.hasMatch(t) ? double.parse(t.replaceAll(',', '.')) : null;
}
