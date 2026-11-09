import 'package:ana_fit_lab/core/util/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts dot and comma decimals', () {
    expect(parseDecimal('72.4'), 72.4);
    expect(parseDecimal(' 72,4 '), 72.4);
    expect(parseDecimal('80'), 80);
    expect(parseDecimal('-1,5'), -1.5);
    expect(parseDecimal('.5'), 0.5);
    expect(parseDecimal('72.'), 72);
  });

  test('rejects non-finite, exponent and other forms', () {
    for (final text in [
      '',
      'Infinity',
      '-Infinity',
      'NaN',
      '1e3',
      '1E3',
      '7x',
      '1.2.3',
      '0x10',
      '.',
    ]) {
      expect(parseDecimal(text), isNull, reason: text);
    }
  });
}
