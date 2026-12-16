import 'package:ana_fit_lab/features/reviews/review_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ro'));

  test('weekLabelFormats', () {
    expect(weekLabel(DateTime(2026, 12, 7), 'en'), '7–13 Dec');
    expect(weekLabel(DateTime(2026, 12, 8), 'en'), '8–14 Dec');
    expect(weekLabel(DateTime(2026, 11, 30), 'en'), '30 Nov – 6 Dec');
    expect(weekLabel(DateTime(2025, 12, 29), 'en'), '29 Dec 2025 – 4 Jan 2026');
    expect(weekLabel(DateTime(2026, 12, 7), 'ro'), '7–13 dec.');
    expect(weekLabel(DateTime(2026, 11, 30), 'ro'), '30 nov. – 6 dec.');
  });
}
