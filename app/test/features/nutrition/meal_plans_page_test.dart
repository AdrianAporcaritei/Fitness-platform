import 'dart:convert';

import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';

const _list = '/coach/nutrition/meal-plans';

FakeResponse _two(_) => FakeResponse.json(
  200,
  mealPlanPageJson([
    mealPlanSummaryJson(
      id: 'mp1',
      name: 'Cutting week',
      description: 'High protein',
      cycleDays: 7,
    ),
    mealPlanSummaryJson(
      id: 'mp2',
      name: 'Bulk',
      description: null,
      cycleDays: 1,
    ),
  ]),
);

Map<String, dynamic> _lastQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/meal-plans'))
    .queryParameters;

int _selectedTab(WidgetTester t) =>
    DefaultTabController.of(t.element(find.byType(TabBar))).index;

void main() {
  testWidgets('listsPlans', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/meal-plans', _two),
    );
    expect(find.text('Cutting week'), findsOneWidget);
    expect(find.text('High protein'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);
    expect(find.text('1 day'), findsOneWidget);
  });

  testWidgets('listsPlansInRomanian', (t) async {
    await pumpCoach(
      t,
      location: _list,
      locale: 'ro',
      setup: (api) => api.on('GET', '/meal-plans', _two),
    );
    expect(find.text('7 zile'), findsOneWidget);
    expect(find.text('1 zi'), findsOneWidget);
  });

  testWidgets('searchUpdatesQuery', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on('GET', '/meal-plans', _two),
    );
    await t.enterText(find.byType(TextField), 'cut');
    await t.pump(const Duration(milliseconds: 100));
    expect(_lastQuery(api).containsKey('q'), isFalse);
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(_lastQuery(api)['q'], 'cut');
    expect(currentLocation(t), '$_list?q=cut');
  });

  testWidgets('newPlanDialogCreatesAndOpens', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/meal-plans', _two);
        api.on(
          'POST',
          '/meal-plans',
          (_) => FakeResponse.json(
            201,
            mealPlanJson(name: 'Cutting week', cycleDays: 7),
          ),
        );
        api.on(
          'GET',
          '/meal-plans/mp1',
          (_) => FakeResponse.json(
            200,
            mealPlanJson(name: 'Cutting week', cycleDays: 7),
          ),
        );
      },
    );
    await t.tap(find.widgetWithText(FilledButton, 'New meal plan'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), ' Cutting ');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    final post = api.requests.firstWhere(
      (r) => r.method == 'POST' && r.path.endsWith('/meal-plans'),
    );
    final body = jsonDecode(jsonEncode(post.data)) as Map<String, dynamic>;
    expect(body['name'], 'Cutting');
    expect(body['cycleDays'], 7);
    expect(currentLocation(t), '/coach/nutrition/meal-plans/mp1');
  });

  testWidgets('newPlanDialogShowsServerFieldError', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/meal-plans', _two);
        api.on(
          'POST',
          '/meal-plans',
          (_) => FakeResponse.problem(
            400,
            'VALIDATION_FAILED',
            errors: [
              {'field': 'name', 'code': 'TOO_LONG'},
            ],
          ),
        );
      },
    );
    await t.tap(find.widgetWithText(FilledButton, 'New meal plan'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'x');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(find.text('Too long'), findsOneWidget);
    expect(currentLocation(t), _list);
  });

  testWidgets('rowTapOpensPlan', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/meal-plans', _two);
        api.on(
          'GET',
          '/meal-plans/mp1',
          (_) => FakeResponse.json(
            200,
            mealPlanJson(name: 'Cutting week', cycleDays: 7),
          ),
        );
      },
    );
    await t.tap(find.text('Cutting week'));
    await t.pumpAndSettle();
    expect(currentLocation(t), Routes.coachMealPlan('mp1'));
  });

  testWidgets('duplicateReloads', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/meal-plans', _two);
        api.on(
          'POST',
          '/meal-plans/mp1/duplicate',
          (_) => FakeResponse.json(201, mealPlanJson(id: 'mp3', cycleDays: 7)),
        );
      },
    );
    await t.tap(find.byIcon(Icons.more_vert).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Duplicate'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/meal-plans/mp1/duplicate'), 1);
    expect(api.count('GET', '/meal-plans'), 2);
    expect(find.text('Copy created'), findsOneWidget);
  });

  testWidgets('deleteAsksAndReloads', (t) async {
    final api = await pumpCoach(
      t,
      location: _list,
      setup: (api) {
        api.on('GET', '/meal-plans', _two);
        api.on(
          'DELETE',
          '/meal-plans/mp1',
          (_) => FakeResponse.json(204, null),
        );
      },
    );
    await t.tap(find.byIcon(Icons.more_vert).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Delete meal plan'));
    await t.pumpAndSettle();
    expect(find.text('Delete Cutting week?'), findsOneWidget);
    expect(api.count('DELETE', '/meal-plans/mp1'), 0);
    await t.tap(find.widgetWithText(FilledButton, 'Delete meal plan'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/meal-plans/mp1'), 1);
    expect(api.count('GET', '/meal-plans'), 2);
  });

  testWidgets('showsEmptyState', (t) async {
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on(
        'GET',
        '/meal-plans',
        (_) => FakeResponse.json(200, mealPlanPageJson([])),
      ),
    );
    expect(
      find.text(
        'No meal plans yet. Create a template and assign it to clients later.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('showsNoMatchAndErrorStates', (t) async {
    await pumpCoach(
      t,
      location: '$_list?q=zzz',
      setup: (api) => api.on(
        'GET',
        '/meal-plans',
        (_) => FakeResponse.json(200, mealPlanPageJson([])),
      ),
    );
    expect(find.text('No meal plan matches your search.'), findsOneWidget);
  });

  testWidgets('errorShowsRetry', (t) async {
    var fail = true;
    await pumpCoach(
      t,
      location: _list,
      setup: (api) => api.on(
        'GET',
        '/meal-plans',
        (r) => fail ? FakeResponse.problem(500, 'INTERNAL_ERROR') : _two(r),
      ),
    );
    expect(find.text("Couldn't load the meal plans."), findsOneWidget);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Cutting week'), findsOneWidget);
  });

  testWidgets('mealPlansTabNavigates', (t) async {
    await pumpCoach(
      t,
      location: '/coach/nutrition/foods',
      setup: (api) {
        api.on(
          'GET',
          '/foods',
          (_) => FakeResponse.json(200, foodPageJson([])),
        );
        api.on('GET', '/meal-plans', _two);
      },
    );
    await t.tap(find.widgetWithText(Tab, 'Meal plans'));
    await t.pumpAndSettle();
    expect(currentLocation(t), _list);
    expect(_selectedTab(t), 2);
  });

  testWidgets('dayRouteIsOneBasedAndBadDayRedirects', (t) async {
    expect(
      Routes.coachMealPlanDay('mp1', 2),
      '/coach/nutrition/meal-plans/mp1/days/3',
    );
    const day = '/coach/nutrition/meal-plans/mp1/days';
    await pumpCoach(
      t,
      location: '$day/3',
      setup: (api) {
        api.on('GET', '/meal-plans', _two);
        api.on(
          'GET',
          '/meal-plans/mp1',
          (_) => FakeResponse.json(200, mealPlanJson()),
        );
      },
    );
    expect(currentLocation(t), '$day/3');
  });

  testWidgets('badDayRedirectsToPlan', (t) async {
    await pumpCoach(
      t,
      location: '/coach/nutrition/meal-plans/mp1/days/0',
      setup: (api) => api.on('GET', '/meal-plans', _two),
    );
    expect(currentLocation(t), '/coach/nutrition/meal-plans/mp1');
  });
}
