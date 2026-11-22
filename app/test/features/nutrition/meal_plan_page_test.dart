import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:ana_fit_lab/features/nutrition/coach/meal_day_editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';

const _url = '/coach/nutrition/meal-plans/mp1';

Map<String, dynamic> _day(int i, {List<Map<String, dynamic>>? meals}) =>
    mealPlanDayJson(
      dayIndex: i,
      notes: 'Notes $i',
      meals: meals ?? const [],
      totals: nutrientsJson(
        kcal: 1234.5 + i,
        proteinG: 100.5,
        carbsG: 150,
        fatG: 40,
      ),
    );

Map<String, dynamic> _plan({
  required List<Map<String, dynamic>> days,
  String name = 'Cut 2000',
  String? description,
}) => mealPlanJson(
  name: name,
  description: description,
  cycleDays: days.length,
  days: days,
);

/// What `GET /meal-plans/mp1` answers; mutations replace it via [_respond].
late Map<String, dynamic> _current;

FakeResponse _respond(Map<String, dynamic> plan) {
  _current = plan;
  return FakeResponse.json(200, plan);
}

Future<FakeApi> _pump(
  WidgetTester t,
  Map<String, dynamic> plan, {
  String locale = 'en',
  Size? size,
  void Function(FakeApi api)? setup,
}) => pumpCoach(
  t,
  location: _url,
  locale: locale,
  size: size,
  setup: (api) {
    _current = plan;
    // The list page sits under this one in the route stack.
    api.on(
      'GET',
      '/meal-plans',
      (_) => FakeResponse.json(200, mealPlanPageJson([])),
    );
    api.on('GET', '/meal-plans/mp1', (_) => FakeResponse.json(200, _current));
    setup?.call(api);
  },
);

Map<String, dynamic> _breakfast() => mealJson(
  mealType: 'BREAKFAST',
  timeOfDay: '08:00',
  items: [
    mealItemJson(
      foodName: 'Oats',
      quantityG: 80,
      nutrients: nutrientsJson(kcal: 300),
    ),
  ],
  totals: nutrientsJson(kcal: 300),
);

void main() {
  testWidgets('showsDaysAndSelectedDayTotals', (t) async {
    await _pump(
      t,
      _plan(
        days: [for (var i = 0; i < 3; i++) _day(i)],
        description: 'High protein',
      ),
      locale: 'ro',
    );
    expect(find.text('Cut 2000'), findsOneWidget);
    expect(find.text('High protein'), findsOneWidget);
    for (var n = 1; n <= 3; n++) {
      expect(find.text('Ziua $n'), findsOneWidget);
    }
    expect(find.text('Adaugă o zi'), findsOneWidget);
    expect(find.textContaining('1.234,5 kcal'), findsOneWidget);
    expect(find.textContaining('100,5g'), findsOneWidget);
    expect(find.text('Notes 0'), findsOneWidget);
    expect(find.text('Nicio masă încă.'), findsOneWidget);
  });

  testWidgets('switchingDayShowsItsMeals', (t) async {
    await _pump(
      t,
      _plan(
        days: [
          _day(0, meals: [_breakfast()]),
          _day(
            1,
            meals: [
              mealJson(
                id: 'm2',
                mealType: 'DINNER',
                name: 'Big dinner',
                items: [mealItemJson(id: 'mi2', foodName: 'Rice')],
              ),
            ],
          ),
        ],
      ),
    );
    expect(find.text('Oats'), findsOneWidget);
    expect(find.text('80 g'), findsOneWidget);
    expect(find.text('Rice'), findsNothing);
    await t.tap(find.text('Day 2'));
    await t.pumpAndSettle();
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('Big dinner'), findsOneWidget);
    expect(find.text('Oats'), findsNothing);
    expect(find.text('Notes 1'), findsOneWidget);
  });

  testWidgets('recipeItemShowsIngredients', (t) async {
    await _pump(
      t,
      _plan(
        days: [
          _day(
            0,
            meals: [
              mealJson(
                items: [
                  mealItemJson(
                    kind: 'RECIPE',
                    recipeId: 'r1',
                    recipeTitle: 'Porridge',
                    servings: 1.5,
                    ingredients: [
                      {
                        'id': 'i1',
                        'foodId': 'f1',
                        'foodName': 'Rolled oats',
                        'foodOwner': 'OWN',
                        'foodDeleted': false,
                        'quantityG': 60,
                        'portionCount': null,
                        'originalQuantityG': 60,
                        'addedByClient': false,
                        'removed': false,
                        'nutrients': nutrientsJson(),
                      },
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      locale: 'ro',
    );
    expect(find.text('Porridge'), findsOneWidget);
    expect(find.text('1,5 porții'), findsOneWidget);
    expect(find.text('Rolled oats'), findsOneWidget);
    expect(find.text('60 g'), findsOneWidget);
  });

  testWidgets('addDayCallsEndpoint', (t) async {
    final api = await _pump(
      t,
      _plan(days: [_day(0)]),
      setup: (api) => api.on(
        'POST',
        '/meal-plans/mp1/days',
        (_) => _respond(_plan(days: [_day(0), _day(1)])),
      ),
    );
    expect(find.text('Day 2'), findsNothing);
    await t.tap(find.text('Add day'));
    await t.pumpAndSettle();
    expect(
      api.requests.where(
        (r) => r.method == 'POST' && r.path.endsWith('/meal-plans/mp1/days'),
      ),
      hasLength(1),
    );
    expect(find.text('Day 2'), findsOneWidget);
  });

  testWidgets('addDayDisabledAt14', (t) async {
    await _pump(t, _plan(days: [for (var i = 0; i < 14; i++) _day(i)]));
    final chip = t.widget<ActionChip>(
      find.ancestor(
        of: find.text('Add day'),
        matching: find.byType(ActionChip),
      ),
    );
    expect(chip.onPressed, isNull);
  });

  testWidgets('deleteDayAsksAndClampsSelection', (t) async {
    final api = await _pump(
      t,
      _plan(days: [_day(0), _day(1)]),
      setup: (api) => api.on(
        'DELETE',
        '/meal-plans/mp1/days/1',
        (_) => _respond(_plan(days: [_day(0)])),
      ),
    );
    await t.tap(find.text('Day 2'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete day'));
    await t.pumpAndSettle();
    expect(find.text('Delete day 2? Later days move up.'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Delete day'));
    await t.pumpAndSettle();
    expect(api.requests.where((r) => r.method == 'DELETE'), hasLength(1));
    expect(find.text('Day 2'), findsNothing);
    expect(find.text('Notes 0'), findsOneWidget);
  });

  testWidgets('lastDayDeleteShowsMessage', (t) async {
    await _pump(
      t,
      _plan(days: [_day(0)]),
      setup: (api) => api.on(
        'DELETE',
        '/meal-plans/mp1/days/0',
        (_) => FakeResponse.problem(409, 'MEAL_PLAN_LAST_DAY'),
      ),
    );
    await t.tap(find.text('Delete day'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete day'));
    await t.pumpAndSettle();
    expect(find.text('A meal plan needs at least one day.'), findsOneWidget);
  });

  testWidgets('duplicateDaySelectsTheCopyAtTheEnd', (t) async {
    final api = await _pump(
      t,
      _plan(
        days: [
          _day(0, meals: [_breakfast()]),
          _day(1),
        ],
      ),
      setup: (api) => api.on(
        'POST',
        '/meal-plans/mp1/days/0/duplicate',
        (_) => _respond(
          _plan(
            days: [
              _day(0, meals: [_breakfast()]),
              _day(1),
              _day(2, meals: [_breakfast()]),
            ],
          ),
        ),
      ),
    );
    await t.tap(find.text('Duplicate day'));
    await t.pumpAndSettle();
    expect(
      api.requests.where((r) => r.path.endsWith('/days/0/duplicate')),
      hasLength(1),
    );
    expect(find.text('Day 3'), findsOneWidget);
    expect(find.text('Notes 2'), findsOneWidget);
    expect(find.text('Oats'), findsOneWidget);
  });

  testWidgets('editDayNavigates', (t) async {
    await _pump(t, _plan(days: [_day(0), _day(1)]));
    await t.tap(find.text('Day 2'));
    await t.pumpAndSettle();
    await t.tap(find.text('Edit day'));
    await t.pumpAndSettle();
    expect(currentLocation(t), Routes.coachMealPlanDay('mp1', 1));
    expect(find.byType(MealDayEditorPage), findsOneWidget);
  });

  testWidgets('editDetailsSaves', (t) async {
    final api = await _pump(
      t,
      _plan(days: [_day(0)], description: 'Old'),
      setup: (api) => api.on(
        'PUT',
        '/meal-plans/mp1',
        (_) => _respond(
          _plan(days: [_day(0)], name: 'Renamed', description: 'New'),
        ),
      ),
    );
    await t.tap(find.byTooltip('Edit details'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'Name'), 'Renamed');
    await t.enterText(
      find.widgetWithText(TextFormField, 'Description (optional)'),
      'New',
    );
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    final put = api.requests.firstWhere((r) => r.method == 'PUT');
    expect(put.data, {'name': 'Renamed', 'description': 'New'});
    expect(find.text('Renamed'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('itemLabelsAndTags', (t) async {
    await _pump(
      t,
      _plan(
        days: [
          _day(
            0,
            meals: [
              mealJson(
                items: [
                  mealItemJson(
                    id: 'a',
                    foodName: 'Egg',
                    portionName: 'egg',
                    portionCount: 2.5,
                    quantityG: 125,
                    foodOwner: 'LIBRARY',
                  ),
                  mealItemJson(
                    id: 'b',
                    foodName: 'Gone food',
                    foodDeleted: true,
                  ),
                  mealItemJson(
                    id: 'c',
                    kind: 'RECIPE',
                    recipeId: 'r1',
                    recipeTitle: 'Gone recipe',
                    servings: 1,
                    recipeDeleted: true,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      locale: 'ro',
    );
    expect(find.text('2,5 egg (125 g)'), findsOneWidget);
    expect(find.text('Library'), findsNothing);
    expect(find.text('Bibliotecă'), findsOneWidget);
    expect(find.text('Aliment șters'), findsOneWidget);
    expect(find.text('Rețetă ștearsă'), findsOneWidget);
    expect(find.text('1 porție'), findsOneWidget);
  });

  testWidgets('oneServingIsSingular', (t) async {
    await _pump(
      t,
      _plan(
        days: [
          _day(
            0,
            meals: [
              mealJson(
                items: [
                  mealItemJson(
                    kind: 'RECIPE',
                    recipeId: 'r1',
                    recipeTitle: 'Porridge',
                    servings: 1,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    expect(find.text('1 serving'), findsOneWidget);
  });

  testWidgets('fitsAt390px', (t) async {
    await _pump(
      t,
      _plan(
        days: [
          for (var i = 0; i < 14; i++)
            _day(
              i,
              meals: [
                mealJson(
                  name:
                      'O masă cu un nume extrem de lung care nu încape pe un '
                      'ecran îngust de telefon',
                  items: [
                    mealItemJson(
                      id: 'r',
                      kind: 'RECIPE',
                      recipeId: 'r1',
                      recipeTitle:
                          'O rețetă cu un titlu extrem de lung care trebuie '
                          'să se împartă pe mai multe rânduri pe telefon',
                      servings: 1.5,
                      recipeDeleted: true,
                      ingredients: [
                        {
                          'id': 'i1',
                          'foodId': 'f1',
                          'foodName':
                              'Un ingredient cu un nume extrem de lung care '
                              'nu încape pe un singur rând',
                          'foodOwner': 'OWN',
                          'foodDeleted': true,
                          'quantityG': 60,
                          'portionCount': null,
                          'originalQuantityG': 60,
                          'addedByClient': false,
                          'removed': false,
                          'nutrients': nutrientsJson(),
                        },
                      ],
                    ),
                    mealItemJson(
                      foodName:
                          'Un aliment cu un nume extrem de lung care trebuie '
                          'să se împartă pe mai multe rânduri',
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
      locale: 'ro',
      size: const Size(390, 800),
    );
    expect(t.takeException(), isNull);
    await t.tap(find.text('Ziua 14'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
