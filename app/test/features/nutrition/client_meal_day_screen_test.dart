import 'package:ana_fit_lab/features/nutrition/client_plans/meal_day_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_meal_day_support.dart';

const _client = 'c1';

Future<FakeApi> _pump(
  WidgetTester t, {
  DateTime? date,
  ValueChanged<DateTime>? onDate,
  FakeHandler? day,
  FakeHandler? range,
}) async {
  final api = FakeApi();
  api.on(
    'GET',
    '/clients/$_client/meal-days',
    range ?? (_) => FakeResponse.json(200, mealDayRangeJson()),
  );
  onMealDays(
    api,
    _client,
    day ??
        (r) => FakeResponse.json(
          200,
          clientMealDayJson(
            date: r.uri.path.split('/').last,
            meals: [
              mealJson(
                name: 'Breakfast bowl',
                items: [mealItemJson(foodName: 'Oats')],
              ),
            ],
          ),
        ),
  );
  await pumpMealDayWidget(
    t,
    MealDayScreen(
      clientId: _client,
      date: date,
      asCoach: false,
      onDateChanged: onDate ?? (_) {},
      headerAction: const Text('header-action'),
    ),
    api: api,
  );
  return api;
}

void main() {
  testWidgets('opensOnTheGivenDate', (t) async {
    final api = await _pump(t, date: DateTime(2026, 11, 17));
    expect(lastMealDayRequested(api), '2026-11-17');
    final range = api.requests.firstWhere(
      (r) => r.uri.path.endsWith('/meal-days'),
    );
    expect(range.queryParameters, {'from': '2026-11-16', 'to': '2026-11-22'});
    expect(find.byKey(const Key('week-selected-2026-11-17')), findsOneWidget);
    expect(find.text('Breakfast bowl'), findsOneWidget);
    expect(find.text('1850'), findsOneWidget);
    expect(find.text('header-action'), findsOneWidget);
  });

  testWidgets('withoutADateUsesTheServersToday', (t) async {
    final api = await _pump(t);
    final range = api.requests.firstWhere(
      (r) => r.uri.path.endsWith('/meal-days'),
    );
    expect(range.queryParameters, isEmpty);
    expect(lastMealDayRequested(api), '2026-11-18');
    expect(find.byKey(const Key('week-selected-2026-11-18')), findsOneWidget);
    expect(find.byKey(const Key('week-dot-2026-11-17')), findsOneWidget);
  });

  testWidgets('tappingADayReportsIt', (t) async {
    DateTime? got;
    await _pump(t, date: DateTime(2026, 11, 17), onDate: (d) => got = d);
    await t.tap(find.byKey(const Key('week-day-2026-11-19')));
    expect(got, DateTime(2026, 11, 19));
  });

  testWidgets('nextWeekLoadsThatWeek', (t) async {
    final api = await _pump(t, date: DateTime(2026, 11, 17));
    await t.tap(find.byTooltip('Next week'));
    await t.pumpAndSettle();
    final last = api.requests.lastWhere(
      (r) => r.uri.path.endsWith('/meal-days'),
    );
    expect(last.queryParameters, {'from': '2026-11-23', 'to': '2026-11-29'});
    expect(find.byKey(const Key('week-day-2026-11-23')), findsOneWidget);
  });

  testWidgets('noDayShowsEmptyMessage', (t) async {
    await _pump(
      t,
      date: DateTime(2026, 11, 20),
      day: (_) => FakeResponse.problem(404, 'MEAL_DAY_NOT_FOUND'),
    );
    expect(find.text('No meal plan for this day'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('otherErrorsOfferRetry', (t) async {
    var calls = 0;
    await _pump(
      t,
      date: DateTime(2026, 11, 20),
      day: (r) {
        calls++;
        return calls == 1
            ? FakeResponse.problem(500, 'INTERNAL_ERROR')
            : FakeResponse.json(
                200,
                clientMealDayJson(date: '2026-11-20', meals: [mealJson()]),
              );
      },
    );
    expect(find.text('Retry'), findsOneWidget);
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Breakfast'), findsOneWidget);
  });

  testWidgets('rangeErrorWithoutADateOffersRetry', (t) async {
    await _pump(t, range: (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'));
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('rangeErrorWithADateKeepsTheStripAndOffersRetry', (t) async {
    await _pump(
      t,
      date: DateTime(2026, 11, 17),
      range: (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'),
    );
    expect(find.byKey(const Key('week-selected-2026-11-17')), findsOneWidget);
    expect(find.byKey(const Key('week-day-2026-11-19')), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Breakfast bowl'), findsOneWidget);
  });

  testWidgets('pickingTheUrlsDateAgainReturnsToItsWeek', (t) async {
    await _pump(t, date: DateTime(2026, 11, 17));
    await t.tap(find.byTooltip('Next week'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('week-day-2026-11-23')), findsOneWidget);
    await t.tap(find.byTooltip('Pick a date'));
    await t.pumpAndSettle();
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('week-selected-2026-11-17')), findsOneWidget);
    expect(find.byKey(const Key('week-day-2026-11-23')), findsNothing);
  });

  testWidgets('nothingIsEditable', (t) async {
    await _pump(t, date: DateTime(2026, 11, 17));
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.byIcon(Icons.edit), findsNothing);
  });

  testWidgets('lockNoteShownOnlyWhenNotEditable', (t) async {
    await _pump(t, date: DateTime(2026, 11, 17));
    expect(find.text("This day can't be changed."), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('noLockNoteOnEditableDay', (t) async {
    await _pump(
      t,
      date: DateTime(2026, 11, 17),
      day: (r) => FakeResponse.json(200, {
        ...clientMealDayJson(date: r.uri.path.split('/').last),
        'editable': true,
      }),
    );
    expect(find.text("This day can't be changed."), findsNothing);
  });
}
