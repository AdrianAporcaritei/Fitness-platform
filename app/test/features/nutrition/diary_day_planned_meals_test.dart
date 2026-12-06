import 'package:ana_fit_lab/features/nutrition/diary/diary_day_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_meal_day_support.dart';
import 'diary_day_support.dart';

const _client = 'c1';

Future<FakeApi> _pump(
  WidgetTester t, {
  DateTime? date,
  ValueChanged<DateTime>? onDate,
  FakeHandler? day,
  FakeHandler? range,
  bool asCoach = false,
  bool loggable = false,
}) async {
  final api = FakeApi();
  api.on(
    'GET',
    '/clients/$_client/meal-days',
    range ?? (_) => FakeResponse.json(200, mealDayRangeJson()),
  );
  onDiaryDays(
    api,
    _client,
    diaryFromMealDays(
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
      loggable: loggable,
    ),
  );
  await pumpMealDayWidget(
    t,
    DiaryDayScreen(
      clientId: _client,
      date: date,
      asCoach: asCoach,
      onDateChanged: onDate ?? (_) {},
      headerAction: const Text('header-action'),
    ),
    api: api,
  );
  return api;
}

void main() {
  for (final asCoach in [true, false]) {
    testWidgets('dayTargetShowsRatios asCoach=$asCoach', (t) async {
      await _pump(
        t,
        date: DateTime(2026, 11, 17),
        asCoach: asCoach,
        day: (r) => FakeResponse.json(
          200,
          clientMealDayJson(
            date: r.uri.path.split('/').last,
            target: {
              'kcal': 2100,
              'proteinG': 150.0,
              'carbsG': 250.0,
              'fatG': 70.0,
            },
          ),
        ),
      );
      // Eaten (nothing yet) against the target; the plan as a second line.
      expect(find.text('0 / 2100'), findsOneWidget);
      expect(find.text('0 / 150 g'), findsOneWidget);
      expect(find.text('Planned 1850 kcal'), findsOneWidget);
    });
  }

  testWidgets('opensOnTheGivenDate', (t) async {
    final api = await _pump(t, date: DateTime(2026, 11, 17));
    expect(lastDiaryDayRequested(api), '2026-11-17');
    final range = api.requests.firstWhere(
      (r) => r.uri.path.endsWith('/meal-days'),
    );
    expect(range.queryParameters, {'from': '2026-11-16', 'to': '2026-11-22'});
    expect(find.byKey(const Key('week-selected-2026-11-17')), findsOneWidget);
    expect(find.text('Breakfast bowl'), findsOneWidget);
    expect(find.text('Planned 1850 kcal'), findsOneWidget);
    expect(find.text('header-action'), findsOneWidget);
  });

  testWidgets('withoutADateUsesTheServersToday', (t) async {
    final api = await _pump(t);
    final range = api.requests.firstWhere(
      (r) => r.uri.path.endsWith('/meal-days'),
    );
    expect(range.queryParameters, isEmpty);
    expect(lastDiaryDayRequested(api), '2026-11-18');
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
    // The section title and the unnamed meal's title.
    expect(find.text('Breakfast'), findsNWidgets(2));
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
    await _pump(t, date: DateTime(2026, 11, 17), asCoach: true);
    expect(find.text("This day can't be changed."), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('loggableClientWithoutEditRightsSeesTheTickHint', (t) async {
    await _pump(t, date: DateTime(2026, 11, 17), loggable: true);
    expect(find.text('Ticking meals needs an active coach'), findsOneWidget);
    expect(find.text("This day can't be changed."), findsNothing);
    expect(find.text('This day can no longer be changed'), findsNothing);
  });

  testWidgets('diaryLockLineReplacesThePlanLockNoteForTheClient', (t) async {
    await _pump(t, date: DateTime(2026, 11, 17));
    expect(find.text('This day can no longer be changed'), findsOneWidget);
    expect(find.text("This day can't be changed."), findsNothing);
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

  group('meal management', () {
    const meals = '/clients/$_client/meal-days/2026-11-18/meals';

    Map<String, dynamic> day({bool editable = true}) => {
      ...clientMealDayJson(
        date: '2026-11-18',
        meals: [
          mealJson(
            name: 'Breakfast bowl',
            timeOfDay: '08:30:00',
            items: [mealItemJson(foodName: 'Oats')],
          ),
        ],
      ),
      'editable': editable,
    };

    Future<FakeApi> pumpDay(
      WidgetTester t, {
      bool asCoach = true,
      bool editable = true,
      bool loggable = false,
      void Function(FakeApi api)? handlers,
    }) async {
      final api = FakeApi();
      api.on(
        'GET',
        '/clients/$_client/meal-days',
        (_) => FakeResponse.json(200, mealDayRangeJson()),
      );
      onDiaryDays(
        api,
        _client,
        diaryFromMealDays(
          (_) => FakeResponse.json(200, day(editable: editable)),
          loggable: loggable,
        ),
      );
      handlers?.call(api);
      await pumpMealDayWidget(
        t,
        DiaryDayScreen(
          clientId: _client,
          date: DateTime(2026, 11, 18),
          asCoach: asCoach,
          onDateChanged: (_) {},
        ),
        api: api,
      );
      return api;
    }

    Map body(FakeApi api, String method) =>
        api.requests.lastWhere((r) => r.method == method).data as Map;

    testWidgets('addMealPostsTheDialogsValuesAndRefreshes', (t) async {
      final api = await pumpDay(
        t,
        handlers: (api) =>
            api.on('POST', meals, (_) => FakeResponse.json(200, day())),
      );
      final daysBefore = api.count('GET', '/clients/$_client/diary/2026-11-18');
      await t.tap(find.byKey(const Key('meal-add')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('meal-details-type')));
      await t.pumpAndSettle();
      await t.tap(find.text('Snack').last);
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('meal-details-name')), ' Late ');
      await t.enterText(find.byKey(const Key('meal-details-time')), '21:15');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(body(api, 'POST'), {
        'mealType': 'SNACK',
        'name': 'Late',
        'timeOfDay': '21:15',
      });
      expect(
        api.count('GET', '/clients/$_client/diary/2026-11-18'),
        daysBefore + 1,
      );
    });

    testWidgets('editMealPatchesWithTheCurrentValuesPrefilled', (t) async {
      final api = await pumpDay(
        t,
        handlers: (api) => api.on(
          'PATCH',
          '/clients/$_client/meals/m1',
          (_) => FakeResponse.json(200, day()),
        ),
      );
      await t.tap(find.byType(PopupMenuButton<VoidCallback>));
      await t.pumpAndSettle();
      await t.tap(find.text('Edit'));
      await t.pumpAndSettle();
      expect(find.text('Breakfast bowl'), findsWidgets);
      expect(find.widgetWithText(TextField, '08:30'), findsOneWidget);
      await t.enterText(find.byKey(const Key('meal-details-name')), 'Brunch');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(body(api, 'PATCH'), {
        'mealType': 'BREAKFAST',
        'name': 'Brunch',
        'timeOfDay': '08:30',
      });
    });

    testWidgets('deleteConfirmsByNameThenDeletes', (t) async {
      final api = await pumpDay(
        t,
        handlers: (api) => api.on(
          'DELETE',
          '/clients/$_client/meals/m1',
          (_) => FakeResponse.json(200, day()),
        ),
      );
      await t.tap(find.byType(PopupMenuButton<VoidCallback>));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(
        find.textContaining('Breakfast bowl and its items'),
        findsOneWidget,
      );
      expect(api.count('DELETE', '/clients/$_client/meals/m1'), 0);
      await t.tap(find.widgetWithText(FilledButton, 'Delete'));
      await t.pumpAndSettle();
      expect(api.count('DELETE', '/clients/$_client/meals/m1'), 1);
    });

    testWidgets('cancellingTheDeleteSendsNothing', (t) async {
      final api = await pumpDay(t);
      await t.tap(find.byType(PopupMenuButton<VoidCallback>));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(api.count('DELETE', '/clients/$_client/meals/m1'), 0);
    });

    testWidgets('controlsAreHiddenForTheClientAndOnLockedDays', (t) async {
      await pumpDay(t, asCoach: false);
      expect(find.byKey(const Key('meal-add')), findsNothing);
      expect(find.byType(PopupMenuButton<VoidCallback>), findsNothing);
      await pumpDay(t, editable: false);
      expect(find.byKey(const Key('meal-add')), findsNothing);
      expect(find.byType(PopupMenuButton<VoidCallback>), findsNothing);
    });

    testWidgets('nameOverSixtyShowsAFieldErrorInTheDialog', (t) async {
      final api = await pumpDay(t);
      await t.tap(find.byKey(const Key('meal-add')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('meal-details-name')), 'x' * 61);
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('Too long'), findsOneWidget);
      expect(find.byKey(const Key('meal-details-name')), findsOneWidget);
      expect(api.count('POST', meals), 0);
    });

    testWidgets('badTimeShowsAFieldErrorInTheDialog', (t) async {
      await pumpDay(t);
      await t.tap(find.byKey(const Key('meal-add')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('meal-details-time')), '25:00');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.text('Use HH:mm, e.g. 08:30'), findsOneWidget);
    });

    testWidgets('serverFieldErrorAndUnknownFailuresShowInASnackbar', (t) async {
      var calls = 0;
      await pumpDay(
        t,
        handlers: (api) => api.on('POST', meals, (_) {
          calls++;
          return calls == 1
              ? FakeResponse.problem(
                  400,
                  'VALIDATION_FAILED',
                  errors: [
                    {'field': 'name', 'code': 'TOO_LONG'},
                  ],
                )
              : FakeResponse.json(200, {'unexpected': true});
        }),
      );
      for (final expected in ['Too long', 'Something went wrong']) {
        await t.tap(find.byKey(const Key('meal-add')));
        await t.pumpAndSettle();
        await t.tap(find.text('Save'));
        await t.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.textContaining(expected),
          ),
          findsOneWidget,
        );
        ScaffoldMessenger.of(t.element(find.byType(DiaryDayScreen)))
            .hideCurrentSnackBar();
        await t.pumpAndSettle();
      }
    });
  });
}
