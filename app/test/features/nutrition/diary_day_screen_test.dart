import 'dart:async';

import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/features/nutrition/diary/diary_day_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import 'client_meal_day_support.dart';
import 'diary_day_support.dart';

const _client = 'c1';
const _today = '2026-11-18';
const _entries = '/clients/$_client/diary/$_today/entries';

Map<String, dynamic> _diary({
  String date = _today,
  bool loggable = true,
  bool? mealsTickable,
  Map<String, dynamic>? mealDay,
  List<Map<String, dynamic>> extras = const [],
  String? notes,
  Map<String, dynamic>? target,
}) => diaryDayJson(
  date: date,
  today: _today,
  loggable: loggable,
  mealsTickable: mealsTickable,
  mealDay: mealDay,
  extras: extras,
  notes: notes,
  target: target,
  planned: mealDay == null
      ? null
      : (mealDay['totals'] as Map).cast<String, dynamic>(),
);

Map<String, dynamic> _plannedDay({bool editable = false, String? eatenAt}) => {
  ...clientMealDayJson(
    date: _today,
    editable: editable,
    meals: [
      mealJson(
        id: 'm1',
        name: 'Oat bowl',
        eatenAt: eatenAt,
        items: [mealItemJson(foodName: 'Oats')],
      ),
      mealJson(
        id: 'm2',
        mealType: 'DINNER',
        name: 'Salmon plate',
        items: [mealItemJson(id: 'mi2', foodName: 'Salmon')],
      ),
    ],
  ),
};

Map<String, dynamic> _apple({
  String mealType = 'SNACK',
  num quantityG = 150,
  bool editable = true,
}) => diaryEntryJson(
  mealType: mealType,
  quantityG: quantityG,
  editable: editable,
  nutrients: nutrientsJson(kcal: 78.5),
);

void _foodsAndRecipes(FakeApi api) {
  api.on(
    'GET',
    '/foods',
    (_) => FakeResponse.json(
      200,
      foodPageJson([
        foodJson(id: 'f1', name: 'Oats', portionName: 'cup', portionG: 40),
        foodJson(id: 'f2', name: 'Apple', owner: 'LIBRARY'),
      ]),
    ),
  );
  api.on(
    'GET',
    '/recipes',
    (_) => FakeResponse.json(
      200,
      recipePageJson([recipeSummaryJson(id: 'r1', title: 'Overnight oats')]),
    ),
  );
}

/// Pumps the diary of [date] (today by default); the GET always answers
/// [day], so anything else on screen came from a write's reply.
Future<FakeApi> _pump(
  WidgetTester t,
  Map<String, dynamic> day, {
  String date = _today,
  bool asCoach = false,
  String locale = 'en',
  Size size = const Size(800, 1200),
  void Function(FakeApi api)? handlers,
}) async {
  final api = FakeApi();
  api.on(
    'GET',
    '/clients/$_client/meal-days',
    (_) => FakeResponse.json(200, mealDayRangeJson()),
  );
  api.on(
    'GET',
    '/clients/$_client/diary/$date',
    (_) => FakeResponse.json(200, day),
  );
  if (asCoach) onDiaryRange(api, _client);
  onNutritionFeedback(api, _client);
  _foodsAndRecipes(api);
  handlers?.call(api);
  await pumpMealDayWidget(
    t,
    DiaryDayScreen(
      clientId: _client,
      date: DateTime.parse(date),
      asCoach: asCoach,
      onDateChanged: (_) {},
    ),
    api: api,
    locale: locale,
    size: size,
  );
  return api;
}

Finder _section(String type) => find.byKey(Key('diary-section-$type'));

Finder _inSection(String type, Finder f) =>
    find.descendant(of: _section(type), matching: f);

Map _body(FakeApi api, String method) =>
    api.requests.lastWhere((r) => r.method == method).data as Map;

Map _nonNull(Map body) =>
    Map.fromEntries(body.entries.where((e) => e.value != null));

Finder get _dialogField => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.byType(TextField),
);

Future<void> _openMenu(WidgetTester t, [String id = 'e1']) async {
  await t.tap(find.byKey(Key('diary-extra-menu-$id')));
  await t.pumpAndSettle();
}

Finder _snack(String text) => find.descendant(
  of: find.byType(SnackBar),
  matching: find.textContaining(text),
);

void main() {
  testWidgets('noPlanDayShowsFourSectionsWithAdd', (t) async {
    await _pump(t, _diary());
    for (final (type, label) in [
      ('BREAKFAST', 'Breakfast'),
      ('LUNCH', 'Lunch'),
      ('DINNER', 'Dinner'),
      ('SNACK', 'Snack'),
    ]) {
      expect(_inSection(type, find.text(label)), findsOneWidget);
      expect(find.byKey(Key('diary-add-$type')), findsOneWidget);
    }
    expect(find.textContaining('Planned'), findsNothing);
    expect(find.text('No meal plan for this day'), findsNothing);
  });

  testWidgets('planDayShowsMealCardsInTheirSectionsAndPlannedLine', (t) async {
    await _pump(t, _diary(mealDay: _plannedDay()));
    expect(_inSection('BREAKFAST', find.text('Oat bowl')), findsOneWidget);
    expect(_inSection('DINNER', find.text('Salmon plate')), findsOneWidget);
    expect(find.text('Planned 1850 kcal'), findsOneWidget);
    // The summary counts what was eaten, not the plan.
    expect(find.text('1850'), findsNothing);
  });

  group('extras', () {
    final extras = [
      diaryEntryJson(
        id: 'e2',
        mealType: 'BREAKFAST',
        name: 'Egg',
        quantityG: 100,
        portionCount: 2,
        nutrients: nutrientsJson(kcal: 155),
      ),
      diaryEntryJson(
        id: 'e3',
        mealType: 'LUNCH',
        kind: 'RECIPE',
        foodId: null,
        recipeId: 'r1',
        name: 'Chili',
        quantityG: null,
        servings: 1.5,
        nutrients: nutrientsJson(kcal: 420.3),
      ),
      _apple(),
    ];

    testWidgets('extrasListedWithAmountAndKcal', (t) async {
      await _pump(t, _diary(extras: extras));
      expect(_inSection('SNACK', find.text('Apple')), findsOneWidget);
      expect(_inSection('SNACK', find.text('150 g')), findsOneWidget);
      expect(_inSection('SNACK', find.text('78.5 kcal')), findsOneWidget);
      expect(
        _inSection('BREAKFAST', find.text('2 portions · 100 g')),
        findsOneWidget,
      );
      expect(_inSection('LUNCH', find.text('1.5 servings')), findsOneWidget);
      expect(_inSection('LUNCH', find.text('420.3 kcal')), findsOneWidget);
    });

    testWidgets('phoneWidthRendersWithoutOverflow', (t) async {
      await _pump(
        t,
        _diary(extras: extras, mealDay: _plannedDay(), notes: 'Note'),
        size: const Size(390, 2400),
      );
      expect(t.takeException(), isNull);
      expect(find.text('Chili'), findsOneWidget);
    });

    testWidgets('macroRowFitsAt390', (t) async {
      final longNamed = [
        diaryEntryJson(
          id: 'e10',
          mealType: 'BREAKFAST',
          name: 'Wholegrain sourdough bread with extra seeds and butter',
          quantityG: 120,
          nutrients: nutrientsJson(kcal: 310),
        ),
        diaryEntryJson(
          id: 'e11',
          mealType: 'SNACK',
          name: 'Greek yoghurt with honey, walnuts and fresh blueberries',
          quantityG: 250,
          nutrients: nutrientsJson(kcal: 280),
        ),
      ];
      await _pump(
        t,
        _diary(
          extras: longNamed,
          mealDay: _plannedDay(),
          target: nutritionTargetJson(),
        ),
        size: const Size(390, 844),
      );
      // Both macro rows are built (summary card and meal card), so the
      // overflow check below covers them.
      expect(find.byKey(const Key('summary-bar-protein')), findsOneWidget);
      await t.scrollUntilVisible(
        find.byKey(const Key('meal-pct-protein')).first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('meal-pct-protein')), findsWidgets);
      expect(t.takeException(), isNull);
    });

    testWidgets('renderInRomanian', (t) async {
      await _pump(
        t,
        _diary(extras: extras, mealDay: _plannedDay()),
        locale: 'ro',
      );
      expect(_inSection('BREAKFAST', find.text('Mic dejun')), findsOneWidget);
      expect(_inSection('LUNCH', find.text('Prânz')), findsOneWidget);
      expect(_inSection('DINNER', find.text('Cină')), findsOneWidget);
      expect(_inSection('SNACK', find.text('Gustare')), findsOneWidget);
      expect(find.text('78,5 kcal'), findsOneWidget);
      expect(find.text('1,5 porții de rețetă'), findsOneWidget);
      expect(find.text('2 porții · 100 g'), findsOneWidget);
      expect(find.text('Planificat 1850 kcal'), findsOneWidget);
      expect(find.text('Adaugă'), findsNWidgets(4));
      expect(find.text('Nota zilei'), findsOneWidget);
    });
  });

  group('adding', () {
    testWidgets('addFoodByGrams', (t) async {
      final api = await _pump(
        t,
        _diary(),
        handlers: (api) => api.on(
          'POST',
          _entries,
          (_) => FakeResponse.json(
            200,
            _diary(extras: [_apple(mealType: 'LUNCH')]),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('diary-add-LUNCH')));
      await t.pumpAndSettle();
      await t.tap(find.text('Apple'));
      await t.pumpAndSettle();
      expect(find.text('Amount of Apple'), findsOneWidget);
      await t.enterText(_dialogField, '150');
      await t.tap(find.widgetWithText(FilledButton, 'Add'));
      await t.pumpAndSettle();
      expect(_nonNull(_body(api, 'POST')), {
        'mealType': 'LUNCH',
        'foodId': 'f2',
        'quantityG': 150,
      });
      expect(_inSection('LUNCH', find.text('Apple')), findsOneWidget);
      expect(_inSection('LUNCH', find.text('150 g')), findsOneWidget);
    });

    testWidgets('addFoodByPortions', (t) async {
      final api = await _pump(
        t,
        _diary(),
        handlers: (api) => api.on(
          'POST',
          _entries,
          (_) => FakeResponse.json(
            200,
            _diary(
              extras: [
                diaryEntryJson(
                  mealType: 'BREAKFAST',
                  name: 'Oats',
                  quantityG: 80,
                  portionCount: 2,
                ),
              ],
            ),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('diary-add-BREAKFAST')));
      await t.pumpAndSettle();
      await t.tap(find.text('Oats'));
      await t.pumpAndSettle();
      await t.enterText(_dialogField, '2');
      await t.tap(find.widgetWithText(FilledButton, 'Add'));
      await t.pumpAndSettle();
      expect(_nonNull(_body(api, 'POST')), {
        'mealType': 'BREAKFAST',
        'foodId': 'f1',
        'portionCount': 2,
      });
      expect(
        _inSection('BREAKFAST', find.text('2 portions · 80 g')),
        findsOneWidget,
      );
    });

    testWidgets('addRecipeByServings', (t) async {
      final api = await _pump(
        t,
        _diary(),
        handlers: (api) => api.on(
          'POST',
          _entries,
          (_) => FakeResponse.json(
            200,
            _diary(
              extras: [
                diaryEntryJson(
                  mealType: 'DINNER',
                  kind: 'RECIPE',
                  foodId: null,
                  recipeId: 'r1',
                  name: 'Overnight oats',
                  quantityG: null,
                  servings: 1.5,
                ),
              ],
            ),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('diary-add-DINNER')));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(Tab, 'Recipes'));
      await t.pumpAndSettle();
      await t.tap(find.text('Overnight oats'));
      await t.pumpAndSettle();
      await t.enterText(_dialogField, '1.5');
      await t.tap(find.widgetWithText(FilledButton, 'Add'));
      await t.pumpAndSettle();
      expect(_nonNull(_body(api, 'POST')), {
        'mealType': 'DINNER',
        'recipeId': 'r1',
        'servings': 1.5,
      });
      expect(_inSection('DINNER', find.text('1.5 servings')), findsOneWidget);
    });

    testWidgets('dayNotLoggableErrorReloadsDay', (t) async {
      final api = await _pump(
        t,
        _diary(),
        handlers: (api) => api.on(
          'POST',
          _entries,
          (_) => FakeResponse.problem(409, 'DAY_NOT_LOGGABLE'),
        ),
      );
      final before = api.count('GET', '/clients/$_client/diary/$_today');
      await t.tap(find.byKey(const Key('diary-add-LUNCH')));
      await t.pumpAndSettle();
      await t.tap(find.text('Apple'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Add'));
      await t.pumpAndSettle();
      expect(_snack("This day can't be logged."), findsOneWidget);
      expect(api.count('GET', '/clients/$_client/diary/$_today'), before + 1);
    });

    testWidgets('otherWriteErrorsShowInASnackbarWithoutReload', (t) async {
      final api = await _pump(
        t,
        _diary(),
        handlers: (api) => api.on(
          'POST',
          _entries,
          (_) => FakeResponse.problem(409, 'DIARY_DAY_FULL'),
        ),
      );
      final before = api.count('GET', '/clients/$_client/diary/$_today');
      await t.tap(find.byKey(const Key('diary-add-LUNCH')));
      await t.pumpAndSettle();
      await t.tap(find.text('Apple'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Add'));
      await t.pumpAndSettle();
      expect(_snack('This day already has 60 extras.'), findsOneWidget);
      expect(api.count('GET', '/clients/$_client/diary/$_today'), before);
    });
  });

  group('extra menu', () {
    const entry = '$_entries/e1';

    testWidgets('changeAmount', (t) async {
      final api = await _pump(
        t,
        _diary(extras: [_apple()]),
        handlers: (api) => api.on(
          'PATCH',
          entry,
          (_) =>
              FakeResponse.json(200, _diary(extras: [_apple(quantityG: 200)])),
        ),
      );
      await _openMenu(t);
      await t.tap(find.text('Change amount'));
      await t.pumpAndSettle();
      expect(find.widgetWithText(TextField, '150'), findsOneWidget);
      await t.enterText(_dialogField, '200');
      await t.tap(find.widgetWithText(FilledButton, 'Save'));
      await t.pumpAndSettle();
      expect(_nonNull(_body(api, 'PATCH')), {'quantityG': 200});
      expect(_inSection('SNACK', find.text('200 g')), findsOneWidget);
    });

    testWidgets('changeAmountOfPortionsAndServings', (t) async {
      final day = _diary(
        extras: [
          diaryEntryJson(
            id: 'e1',
            mealType: 'BREAKFAST',
            name: 'Egg',
            quantityG: 100,
            portionCount: 2,
          ),
          diaryEntryJson(
            id: 'e3',
            kind: 'RECIPE',
            foodId: null,
            recipeId: 'r1',
            name: 'Chili',
            quantityG: null,
            servings: 1.5,
          ),
        ],
      );
      final api = await _pump(
        t,
        day,
        handlers: (api) {
          for (final id in ['e1', 'e3']) {
            api.on(
              'PATCH',
              '$_entries/$id',
              (_) => FakeResponse.json(200, day),
            );
          }
        },
      );
      await _openMenu(t);
      await t.tap(find.text('Change amount'));
      await t.pumpAndSettle();
      expect(find.widgetWithText(TextField, '2'), findsOneWidget);
      await t.enterText(_dialogField, '3');
      await t.tap(find.widgetWithText(FilledButton, 'Save'));
      await t.pumpAndSettle();
      expect(_nonNull(_body(api, 'PATCH')), {'portionCount': 3});

      await _openMenu(t, 'e3');
      await t.tap(find.text('Change amount'));
      await t.pumpAndSettle();
      expect(find.widgetWithText(TextField, '1.5'), findsOneWidget);
      await t.enterText(_dialogField, '2');
      await t.tap(find.widgetWithText(FilledButton, 'Save'));
      await t.pumpAndSettle();
      expect(_nonNull(_body(api, 'PATCH')), {'servings': 2});
    });

    testWidgets('moveToDinner', (t) async {
      final api = await _pump(
        t,
        _diary(extras: [_apple()]),
        handlers: (api) => api.on(
          'PATCH',
          entry,
          (_) => FakeResponse.json(
            200,
            _diary(extras: [_apple(mealType: 'DINNER')]),
          ),
        ),
      );
      await _openMenu(t);
      await t.tap(find.text('Move to…'));
      await t.pumpAndSettle();
      // The current meal type is not offered.
      expect(find.byKey(const Key('diary-move-SNACK')), findsNothing);
      await t.tap(find.byKey(const Key('diary-move-DINNER')));
      await t.pumpAndSettle();
      expect(_nonNull(_body(api, 'PATCH')), {'mealType': 'DINNER'});
      expect(_inSection('DINNER', find.text('Apple')), findsOneWidget);
      expect(_inSection('SNACK', find.text('Apple')), findsNothing);
    });

    testWidgets('deleteExtra', (t) async {
      final api = await _pump(
        t,
        _diary(extras: [_apple()]),
        handlers: (api) =>
            api.on('DELETE', entry, (_) => FakeResponse.json(200, _diary())),
      );
      await _openMenu(t);
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(api.count('DELETE', entry), 1);
      expect(find.text('Apple'), findsNothing);
    });

    testWidgets('lockedEntryDisablesChangeAmountButMoveWorks', (t) async {
      final api = await _pump(
        t,
        _diary(extras: [_apple(editable: false)]),
        handlers: (api) => api.on(
          'PATCH',
          entry,
          (_) => FakeResponse.json(
            200,
            _diary(extras: [_apple(mealType: 'LUNCH', editable: false)]),
          ),
        ),
      );
      await _openMenu(t);
      final change = t.widget<PopupMenuItem<Object>>(
        find.ancestor(
          of: find.text('Change amount'),
          matching: find.byWidgetPredicate((w) => w is PopupMenuItem),
        ),
      );
      expect(change.enabled, isFalse);
      await t.tap(find.text('Move to…'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('diary-move-LUNCH')));
      await t.pumpAndSettle();
      expect(_nonNull(_body(api, 'PATCH')), {'mealType': 'LUNCH'});
      expect(_inSection('LUNCH', find.text('Apple')), findsOneWidget);
    });
  });

  group('not loggable', () {
    testWidgets('pastLockedDayHidesControlsAndShowsLine', (t) async {
      await _pump(
        t,
        _diary(
          date: '2026-11-10',
          loggable: false,
          extras: [_apple()],
          notes: 'Felt good',
        ),
        date: '2026-11-10',
      );
      expect(find.text('This day can no longer be changed'), findsOneWidget);
      expect(find.byKey(const Key('diary-add-SNACK')), findsNothing);
      expect(find.byKey(const Key('diary-extra-menu-e1')), findsNothing);
      // Only the section with something in it is shown.
      expect(_section('SNACK'), findsOneWidget);
      for (final type in ['BREAKFAST', 'LUNCH', 'DINNER']) {
        expect(_section(type), findsNothing);
      }
      expect(find.text('Felt good'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('futureDayShowsFutureLine', (t) async {
      await _pump(
        t,
        _diary(date: '2026-11-20', loggable: false),
        date: '2026-11-20',
      );
      expect(find.text('You can log this day once it starts'), findsOneWidget);
      expect(find.text('This day can no longer be changed'), findsNothing);
      expect(find.byKey(const Key('diary-add-SNACK')), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('coachSeesExtrasAndNoteReadOnlyWithoutLines', (t) async {
      await _pump(
        t,
        _diary(loggable: false, extras: [_apple()], notes: 'Felt good'),
        asCoach: true,
      );
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Felt good'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const Key('diary-extra-menu-e1')), findsNothing);
      expect(find.text('This day can no longer be changed'), findsNothing);
      expect(find.text('You can log this day once it starts'), findsNothing);
    });

    testWidgets('coachWithoutPlanOrExtrasSeesNoPlanMessage', (t) async {
      await _pump(t, _diary(loggable: false), asCoach: true);
      expect(find.text('No meal plan for this day'), findsOneWidget);
      expect(_section('BREAKFAST'), findsNothing);
    });
  });

  group('note', () {
    const notes = '/clients/$_client/diary/$_today/notes';

    testWidgets('noteSavesOnBlurOnlyWhenChanged', (t) async {
      final api = await _pump(
        t,
        _diary(notes: 'Old'),
        handlers: (api) => api.on(
          'PUT',
          notes,
          (_) => FakeResponse.json(200, _diary(notes: 'New note')),
        ),
      );
      final field = find.byKey(const Key('diary-note'));
      expect(find.text('Note for the day'), findsOneWidget);
      await t.tap(field);
      await t.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      expect(api.count('PUT', notes), 0);

      await t.enterText(field, '  New note ');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      expect(api.count('PUT', notes), 1);
      expect(_body(api, 'PUT'), {'notes': 'New note'});

      // Saved: leaving it again sends nothing.
      await t.tap(field);
      await t.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      expect(api.count('PUT', notes), 1);
    });

    testWidgets('clearingTheNoteSendsNull', (t) async {
      final api = await _pump(
        t,
        _diary(notes: 'Old'),
        handlers: (api) =>
            api.on('PUT', notes, (_) => FakeResponse.json(200, _diary())),
      );
      await t.enterText(find.byKey(const Key('diary-note')), '   ');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      expect(_body(api, 'PUT'), {'notes': null});
    });

    testWidgets('noteSaveErrorShowsSnackbar', (t) async {
      var calls = 0;
      await _pump(
        t,
        _diary(),
        handlers: (api) => api.on(
          'PUT',
          notes,
          // The first save fails; the retry when the screen goes away works.
          (_) => ++calls == 1
              ? FakeResponse.problem(409, 'DAY_NOT_LOGGABLE')
              : FakeResponse.json(200, _diary(notes: 'Late')),
        ),
      );
      await t.enterText(find.byKey(const Key('diary-note')), 'Late');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      expect(_snack("This day can't be logged."), findsOneWidget);
      // The next blur tries the failed note again.
      await t.tap(find.byKey(const Key('diary-note')));
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      expect(calls, 2);
    });
  });

  group('eaten ticks', () {
    const eaten = '/clients/$_client/meal-days/$_today/meals/m1/eaten';
    Finder tick() => find.byKey(const Key('diary-eaten-m1'));
    bool? ticked(WidgetTester t) => t.widget<Checkbox>(tick()).value;

    testWidgets('tickUpdatesAtOnceAndSaves', (t) async {
      final reply = Completer<void>();
      final api = await _pump(
        t,
        _diary(mealDay: _plannedDay(editable: true)),
        handlers: (api) => api.on('PUT', eaten, (_) async {
          await reply.future;
          return FakeResponse.json(
            200,
            _diary(
              mealDay: _plannedDay(
                editable: true,
                eatenAt: '2026-11-18T08:00:00Z',
              ),
            ),
          );
        }),
      );
      expect(ticked(t), isFalse);
      await t.tap(tick());
      await t.pump();
      // Before the server answered.
      expect(ticked(t), isTrue);
      reply.complete();
      await t.pumpAndSettle();
      expect(_body(api, 'PUT'), {'eaten': true});
      expect(ticked(t), isTrue);
    });

    testWidgets('tickErrorRollsBackWithSnackbar', (t) async {
      final api = await _pump(
        t,
        _diary(mealDay: _plannedDay(editable: true)),
        handlers: (api) => api.on(
          'PUT',
          eaten,
          (_) => FakeResponse.problem(409, 'RELATIONSHIP_NOT_ACTIVE'),
        ),
      );
      final before = api.count('GET', '/clients/$_client/diary/$_today');
      await t.tap(tick());
      await t.pumpAndSettle();
      expect(ticked(t), isFalse);
      expect(find.byType(SnackBar), findsOneWidget);
      // The day reloads so the checkbox follows the server.
      expect(api.count('GET', '/clients/$_client/diary/$_today'), before + 1);
    });

    testWidgets('tickDisabledWithoutActiveCoach', (t) async {
      await _pump(
        t,
        _diary(mealDay: _plannedDay(editable: true), mealsTickable: false),
      );
      expect(t.widget<Checkbox>(tick()).onChanged, isNull);
      expect(find.text('Ticking meals needs an active coach'), findsOneWidget);
    });

    testWidgets('tickEnabledOnADayOlderThanYesterdayWithoutHint', (t) async {
      // 6b says not editable (outside its window); ticking is still allowed.
      await _pump(t, _diary(mealDay: _plannedDay(), mealsTickable: true));
      expect(t.widget<Checkbox>(tick()).onChanged, isNotNull);
      expect(find.text('Ticking meals needs an active coach'), findsNothing);
      expect(find.text("This day can't be changed."), findsOneWidget);
    });

    testWidgets('lockedDayShowsReadOnlyTickInsteadOfCheckbox', (t) async {
      await _pump(
        t,
        _diary(
          loggable: false,
          mealDay: _plannedDay(eatenAt: '2026-11-18T08:00:00Z'),
        ),
      );
      expect(tick(), findsNothing);
      expect(find.byKey(const Key('diary-eaten-check-m1')), findsOneWidget);
    });

    testWidgets('coachSeesReadOnlyTickAndNoDiaryControls', (t) async {
      await _pump(
        t,
        _diary(
          loggable: false,
          mealDay: _plannedDay(editable: true, eatenAt: '2026-11-18T08:00:00Z'),
          extras: [_apple()],
          notes: 'Felt hungry',
        ),
        asCoach: true,
      );
      expect(tick(), findsNothing);
      expect(find.byKey(const Key('diary-eaten-check-m1')), findsOneWidget);
      expect(find.byKey(const Key('diary-eaten-check-m2')), findsNothing);
      expect(find.byKey(const Key('diary-add-SNACK')), findsNothing);
      expect(find.byKey(const Key('diary-extra-menu-e1')), findsNothing);
      expect(find.byKey(const Key('diary-note')), findsNothing);
      expect(find.text('Felt hungry'), findsOneWidget);
      // 6b editing of the plan stays on editable days.
      expect(find.byType(PopupMenuButton<VoidCallback>), findsWidgets);
    });
  });

  group('coach week dots', () {
    Future<void> pumpCoach(
      WidgetTester t, {
      required Map<String, num> days,
      num? targetKcal,
    }) => _pump(
      t,
      _diary(),
      asCoach: true,
      handlers: (api) =>
          onDiaryRange(api, _client, days: days, targetKcal: targetKcal),
    );

    Color? dot(WidgetTester t, String iso) {
      final f = find.byKey(Key('week-dot-$iso'));
      if (f.evaluate().isEmpty) return null;
      return (t.widget<DecoratedBox>(f).decoration as BoxDecoration).color;
    }

    testWidgets('coachWeekStripDots', (t) async {
      await pumpCoach(
        t,
        days: {'2026-11-16': 1900, '2026-11-17': 2300, '2026-11-18': 1800},
        targetKcal: 2000,
      );
      expect(dot(t, '2026-11-16'), AppTokens.success);
      expect(dot(t, '2026-11-17'), AppTokens.warning);
      expect(dot(t, '2026-11-18'), AppTokens.success);
      expect(dot(t, '2026-11-19'), isNull);
    });

    testWidgets('noDotWhenNothingWasEaten', (t) async {
      await pumpCoach(t, days: {'2026-11-16': 0}, targetKcal: 2000);
      expect(dot(t, '2026-11-16'), isNull);
    });

    testWidgets('noDotWithoutTarget', (t) async {
      await pumpCoach(t, days: {'2026-11-16': 1900});
      expect(dot(t, '2026-11-16'), isNull);
    });
  });

  group('review fixes', () {
    testWidgets('entryLockedErrorReloadsDay', (t) async {
      final api = await _pump(
        t,
        _diary(extras: [_apple()]),
        handlers: (api) => api.on(
          'PATCH',
          '$_entries/e1',
          (_) => FakeResponse.problem(409, 'DIARY_ENTRY_LOCKED'),
        ),
      );
      final before = api.count('GET', '/clients/$_client/diary/$_today');
      await _openMenu(t);
      await t.tap(find.text('Move to…'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('diary-move-LUNCH')));
      await t.pumpAndSettle();
      expect(api.count('GET', '/clients/$_client/diary/$_today'), before + 1);
    });
  });
}
