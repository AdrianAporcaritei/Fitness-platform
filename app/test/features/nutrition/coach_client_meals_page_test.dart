import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../client_profile/client_test_support.dart';
import '../coach/coach_test_support.dart';
import 'client_meal_day_support.dart';
import 'diary_day_support.dart';

Future<FakeApi> _open(WidgetTester t, String location) => pumpCoach(
  t,
  location: location,
  setup: (api) {
    clientRoutes(api);
    api.on(
      'GET',
      '/clients/c1/meal-days',
      (_) => FakeResponse.json(200, mealDayRangeJson()),
    );
    onDiaryDays(
      api,
      'c1',
      diaryFromMealDays(
        (r) => FakeResponse.json(
          200,
          clientMealDayJson(
            date: r.uri.path.split('/').last,
            meals: [mealJson(name: 'Breakfast bowl')],
          ),
        ),
      ),
    );
  },
);

void main() {
  testWidgets('shows the client name, the day and a back link', (t) async {
    final api = await _open(t, '/coach/clients/c1/meals');
    expect(find.text('Meals · Andrei Popescu'), findsOneWidget);
    expect(find.text('Breakfast bowl'), findsOneWidget);
    expect(lastDiaryDayRequested(api), '2026-11-18');
    // The coach reads the diary: no logging controls.
    expect(find.byKey(const Key('diary-add-SNACK')), findsNothing);
    expect(find.byKey(const Key('diary-note')), findsNothing);
    await t.tap(find.text('Back to client'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/c1');
  });

  testWidgets('?date= opens that date and selecting a day updates the URL', (
    t,
  ) async {
    final api = await _open(t, '/coach/clients/c1/meals?date=2026-11-19');
    expect(lastDiaryDayRequested(api), '2026-11-19');
    await t.tap(find.byKey(const Key('week-day-2026-11-17')));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/c1/meals?date=2026-11-17');
  });
}
