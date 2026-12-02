import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import 'client_meal_day_support.dart';
import 'diary_day_support.dart';

// The signed-in test client's id (userJson).
const _me = '11111111-1111-1111-1111-111111111111';

void _routes(FakeApi api) {
  api.on('GET', '/foods', (_) => FakeResponse.json(200, foodPageJson([])));
  api.on(
    'GET',
    '/clients/$_me/meal-days',
    (_) => FakeResponse.json(200, mealDayRangeJson()),
  );
  onDiaryDays(
    api,
    _me,
    diaryFromMealDays(
      (r) => FakeResponse.json(
        200,
        clientMealDayJson(
          date: r.uri.path.split('/').last,
          meals: [mealJson(name: 'Breakfast bowl')],
        ),
      ),
      loggable: true,
    ),
  );
}

void main() {
  testWidgets('keepsMyFoodsAndOpensTodaysDiary', (t) async {
    final api = await pumpClientApp(t, location: '/meals', setup: _routes);
    expect(find.text('My foods'), findsOneWidget);
    expect(lastDiaryDayRequested(api), '2026-11-18');
    expect(find.text('Breakfast bowl'), findsOneWidget);
    expect(find.byKey(const Key('diary-add-SNACK')), findsOneWidget);
    expect(find.byKey(const Key('diary-note')), findsOneWidget);
    await t.tap(find.text('My foods'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/meals/foods');
  });

  testWidgets('dateQueryOpensThatDate', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/meals?date=2026-11-19',
      setup: _routes,
    );
    expect(lastDiaryDayRequested(api), '2026-11-19');
  });

  testWidgets('invalidDateFallsBackToToday', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/meals?date=2026-02-31',
      setup: _routes,
    );
    expect(lastDiaryDayRequested(api), '2026-11-18');
  });

  testWidgets('selectingADayUpdatesTheUrl', (t) async {
    await pumpClientApp(t, location: '/meals', setup: _routes);
    await t.tap(find.byKey(const Key('week-day-2026-11-17')));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/meals?date=2026-11-17');
  });
}
