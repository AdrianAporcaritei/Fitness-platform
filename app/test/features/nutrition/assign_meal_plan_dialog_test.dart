import 'dart:convert';

import 'package:ana_fit_lab/features/nutrition/client_plans/client_meal_plans_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';
import 'diary_day_support.dart';
import 'client_meal_day_support.dart';

const _page = '/coach/nutrition/meal-plans/mp1';
const _client = '11111111-1111-4111-8111-111111111111';

Map<String, dynamic> _clientPlan() => {
  'id': 'cp1',
  'name': 'Cut 2000',
  'templateId': 'mp1',
  'cycleDays': 1,
  'startDate': '2026-10-12',
  'endDate': '2026-11-08',
  'lengthDays': 28,
  'status': 'ACTIVE',
  'endedAt': null,
  'createdAt': '2026-10-11T08:00:00Z',
};

Future<FakeApi> _pump(
  WidgetTester t, {
  Size size = const Size(1200, 900),
  FakeHandler? assign,
  String locale = 'en',
}) => pumpCoach(
  t,
  location: _page,
  size: size,
  locale: locale,
  clients: (_) => FakeResponse.json(
    200,
    clientPageJson(
      items: [clientItemJson(id: _client, name: 'Maria Popescu')],
    ),
  ),
  setup: (api) {
    api.on(
      'GET',
      '/meal-plans',
      (_) => FakeResponse.json(200, mealPlanPageJson([])),
    );
    api.on(
      'GET',
      '/meal-plans/mp1',
      (_) => FakeResponse.json(200, mealPlanJson()),
    );
    api.on(
      'POST',
      '/meal-plans/mp1/assign',
      assign ?? (_) => FakeResponse.json(201, _clientPlan()),
    );
    api.on(
      'GET',
      '/clients/$_client',
      (_) => FakeResponse.json(200, clientSummaryJson(id: _client)),
    );
    // The client page stays underneath the meals page.
    for (final tail in ['profile', 'health-notes', 'goals']) {
      api.on(
        'GET',
        '/clients/$_client/$tail',
        (_) => tail == 'profile'
            ? FakeResponse.problem(404, 'CLIENT_PROFILE_NOT_FOUND')
            : FakeResponse.json(200, <Object>[]),
      );
    }
    api.on(
      'GET',
      '/clients/$_client/measurements',
      (_) => FakeResponse.json(200, measurementListJson([])),
    );
    api.on(
      'GET',
      '/clients/$_client/meal-days',
      (_) => FakeResponse.json(
        200,
        mealDayRangeJson(
          today: '2026-10-11',
          from: '2026-10-05',
          to: '2026-10-11',
          dates: const [],
        ),
      ),
    );
    onDiaryRange(api, _client);
    api.on(
      'GET',
      '/clients/$_client/diary/2026-10-11',
      (_) => FakeResponse.json(
        200,
        diaryDayJson(date: '2026-10-11', today: '2026-10-11', loggable: false),
      ),
    );
    api.on(
      'GET',
      '/clients/$_client/meal-plans',
      (_) => FakeResponse.json(200, [_clientPlan()]),
    );
  },
);

Future<void> _open(WidgetTester t) async {
  await t.tap(find.byKey(const Key('meal-plan-assign')));
  await t.pumpAndSettle();
}

Future<void> _chooseClient(WidgetTester t) async {
  await t.tap(find.byKey(const Key('assign-client')));
  await t.pumpAndSettle();
  await t.tap(find.widgetWithText(ListTile, 'Maria Popescu'));
  await t.pumpAndSettle();
}

Future<void> _submit(WidgetTester t) async {
  await t.tap(find.byKey(const Key('assign-submit')));
  await t.pumpAndSettle();
}

bool _submitEnabled(WidgetTester t) =>
    t.widget<FilledButton>(find.byKey(const Key('assign-submit'))).onPressed !=
    null;

void main() {
  // The app's "today" in tests is Sunday 2026-10-11.
  testWidgets('defaults to tomorrow and 28 days; needs a client', (t) async {
    await _pump(t);
    await _open(t);
    expect(find.text('Assign "Cut 2000"'), findsOneWidget);
    expect(find.text('Mon, Oct 12, 2026'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '28'), findsOneWidget);
    expect(_submitEnabled(t), isFalse);
    await _chooseClient(t);
    expect(_submitEnabled(t), isTrue);
  });

  testWidgets('the length must be an integer from 1 to 90', (t) async {
    await _pump(t);
    await _open(t);
    await _chooseClient(t);
    for (final bad in ['0', '91', '']) {
      await t.enterText(find.byKey(const Key('assign-length')), bad);
      await t.pump();
      expect(find.text('Enter a whole number from 1 to 90.'), findsOneWidget);
      expect(_submitEnabled(t), isFalse);
    }
    await t.enterText(find.byKey(const Key('assign-length')), '90');
    await t.pump();
    expect(find.text('Enter a whole number from 1 to 90.'), findsNothing);
    expect(_submitEnabled(t), isTrue);
  });

  testWidgets('submit posts the request, closes and confirms', (t) async {
    final api = await _pump(t);
    await _open(t);
    await _chooseClient(t);
    await t.enterText(find.byKey(const Key('assign-length')), '14');
    await _submit(t);
    final d = api.requests.lastWhere((r) => r.method == 'POST').data;
    final body = (d is String ? jsonDecode(d) : d) as Map<String, dynamic>;
    expect(body['clientId'], _client);
    expect(body['startDate'], startsWith('2026-10-12'));
    expect(body['lengthDays'], 14);
    expect(find.byKey(const Key('assign-meal-dialog')), findsNothing);
    expect(find.text('Assigned to Maria Popescu'), findsOneWidget);
    expect(find.text('View'), findsOneWidget);
    await t.tap(find.text('View'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/$_client/meals');
  });

  testWidgets('success invalidates the client meal plans', (t) async {
    final api = await _pump(t);
    final container = appContainer(t);
    final sub = container.listen(clientMealPlansProvider(_client), (_, _) {});
    addTearDown(sub.close);
    await t.pumpAndSettle();
    int reads() => api.requests
        .where(
          (r) =>
              r.method == 'GET' &&
              r.path.endsWith('/meal-plans') &&
              r.path.contains(_client),
        )
        .length;
    expect(reads(), 1);
    await _open(t);
    await _chooseClient(t);
    await _submit(t);
    await t.pumpAndSettle();
    expect(reads(), 2);
  });

  testWidgets('MEAL_PLAN_OVERLAP shows its message and stays open', (t) async {
    await _pump(
      t,
      assign: (_) => FakeResponse.problem(409, 'MEAL_PLAN_OVERLAP'),
    );
    await _open(t);
    await _chooseClient(t);
    await _submit(t);
    expect(
      find.text('The client already has a meal plan on some of these days.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('assign-meal-dialog')), findsOneWidget);
  });

  testWidgets('IN_PAST shows its message under the date', (t) async {
    await _pump(
      t,
      assign: (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'startDate', 'code': 'IN_PAST'},
        ],
      ),
    );
    await _open(t);
    await _chooseClient(t);
    await _submit(t);
    expect(
      find.descendant(
        of: find.byKey(const Key('assign-meal-dialog')),
        matching: find.text("The date can't be in the past."),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('assign-start-error')), findsOneWidget);
  });

  testWidgets('full screen below 700 px, a dialog otherwise', (t) async {
    await _pump(t, size: const Size(600, 900));
    await _open(t);
    expect(t.getSize(find.byKey(const Key('assign-meal-dialog'))).width, 600);
  });

  testWidgets('Romanian strings', (t) async {
    await _pump(t, locale: 'ro');
    await _open(t);
    expect(find.text('Data de început'), findsOneWidget);
    await _chooseClient(t);
    await _submit(t);
    expect(find.text('Atribuit lui Maria Popescu'), findsOneWidget);
  });
}
