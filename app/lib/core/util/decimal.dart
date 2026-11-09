/// "172.5" or "172,5" as a number; null when it is not one.
double? parseDecimal(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));
