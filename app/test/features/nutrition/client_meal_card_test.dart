import 'package:ana_fit_lab/core/api/generated/export.dart' hide MealPlanPage;
import 'package:ana_fit_lab/features/nutrition/client_plans/client_meal_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import 'client_meal_day_support.dart';

Meal _meal(Map<String, dynamic> json) => Meal.fromJson(json);

Map<String, dynamic> _totals() => nutrientsJson(
  kcal: 327,
  proteinG: 15.4,
  carbsG: 48.8,
  fatG: 9.3,
  fibreG: 3,
);

void main() {
  testWidgets('titleIsNameElseTypeThenTime', (t) async {
    await pumpMealDayWidget(
      t,
      Column(
        children: [
          ClientMealCard(
            asCoach: false,
            meal: _meal(
              mealJson(
                name: 'Pre-workout',
                timeOfDay: '07:30',
                totals: _totals(),
              ),
            ),
          ),
          ClientMealCard(
            asCoach: false,
            meal: _meal(
              mealJson(id: 'm2', mealType: 'LUNCH', totals: _totals()),
            ),
          ),
        ],
      ),
    );
    expect(find.text('Pre-workout'), findsOneWidget);
    expect(find.text('07:30'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
  });

  testWidgets('ringShowsKcalAndPercentagesSumToAbout100', (t) async {
    await pumpMealDayWidget(
      t,
      ClientMealCard(asCoach: false, meal: _meal(mealJson(totals: _totals()))),
    );
    expect(find.byKey(const Key('meal-ring')), findsOneWidget);
    expect(find.text('327'), findsOneWidget);
    // 61.6 / 195.2 / 83.7 kcal of 340.5.
    final shown = <int>[
      for (final k in ['protein', 'carbs', 'fat'])
        int.parse(
          (t.widget<Text>(find.byKey(Key('meal-pct-$k'))).data!).replaceAll(
            '%',
            '',
          ),
        ),
    ];
    expect(shown, [18, 57, 25]);
    expect(shown.reduce((a, b) => a + b), inInclusiveRange(98, 102));
    expect(find.text('15.4 g'), findsOneWidget);
    expect(find.text('48.8 g'), findsOneWidget);
    expect(find.text('9.3 g'), findsOneWidget);
  });

  testWidgets('zeroMealDoesNotDivideByZero', (t) async {
    await pumpMealDayWidget(
      t,
      ClientMealCard(asCoach: false, meal: _meal(mealJson(items: []))),
    );
    expect(find.text('0%'), findsNWidgets(3));
  });

  testWidgets('foodItemShowsAmountKcalAndMacroLine', (t) async {
    await pumpMealDayWidget(
      t,
      ClientMealCard(
        asCoach: false,
        meal: _meal(
          mealJson(
            totals: _totals(),
            items: [
              mealItemJson(
                foodName: 'Protein bar',
                quantityG: 50,
                portionName: 'bar',
                portionCount: 1,
                nutrients: nutrientsJson(
                  kcal: 194,
                  proteinG: 12.8,
                  carbsG: 15.9,
                  fatG: 2.7,
                  fibreG: 8.6,
                ),
              ),
              mealItemJson(
                id: 'mi2',
                foodName: 'Raspberries',
                quantityG: 65,
                nutrients: nutrientsJson(kcal: 34),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('1 bar (50 g)'), findsOneWidget);
    expect(find.text('194 kcal'), findsOneWidget);
    expect(find.text('P 12.8g C 15.9g F 2.7g Fib 8.6g'), findsOneWidget);
    expect(find.text('65 g'), findsOneWidget);
  });

  testWidgets('romanianMacroLineUsesG', (t) async {
    await pumpMealDayWidget(
      t,
      ClientMealCard(
        asCoach: false,
        meal: _meal(
          mealJson(
            items: [
              mealItemJson(
                nutrients: nutrientsJson(
                  kcal: 100,
                  proteinG: 12.8,
                  carbsG: 1,
                  fatG: 2,
                  fibreG: 3,
                ),
              ),
            ],
          ),
        ),
      ),
      locale: 'ro',
    );
    expect(find.text('P 12,8g C 1g G 2g Fib 3g'), findsOneWidget);
  });

  testWidgets('recipeItemShowsServingsAndExpandsToIngredients', (t) async {
    await pumpMealDayWidget(
      t,
      ClientMealCard(
        asCoach: false,
        meal: _meal(
          mealJson(
            items: [
              mealItemJson(
                kind: 'RECIPE',
                recipeId: 'r1',
                recipeTitle: 'Overnight oats',
                servings: 2,
                nutrients: nutrientsJson(kcal: 400),
                ingredients: [
                  {
                    'id': 'i1',
                    'foodId': 'f1',
                    'foodName': 'Oats',
                    'foodOwner': 'OWN',
                    'foodDeleted': false,
                    'quantityG': 80,
                    'portionCount': null,
                    'originalQuantityG': 80,
                    'addedByClient': false,
                    'removed': false,
                    'nutrients': nutrientsJson(kcal: 300),
                  },
                ],
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Overnight oats'), findsOneWidget);
    expect(find.text('2 servings'), findsOneWidget);
    expect(find.text('Oats'), findsNothing);
    await t.tap(find.text('Overnight oats'));
    await t.pumpAndSettle();
    expect(find.text('Oats'), findsOneWidget);
    expect(find.text('80 g'), findsOneWidget);
  });

  testWidgets('deletedTagsShow', (t) async {
    await pumpMealDayWidget(
      t,
      ClientMealCard(
        asCoach: false,
        meal: _meal(
          mealJson(
            items: [
              mealItemJson(foodName: 'Old food', foodDeleted: true),
              mealItemJson(
                id: 'mi2',
                kind: 'RECIPE',
                recipeId: 'r1',
                recipeTitle: 'Old recipe',
                recipeDeleted: true,
                servings: 1,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Deleted recipe'), findsOneWidget);
    expect(find.text('Deleted food'), findsOneWidget);
  });

  group('changeMarkers', () {
    Map<String, dynamic> item(
      Map<String, dynamic> base,
      Map<String, dynamic> o,
    ) => {...base, ...o};

    Future<void> pumpItem(
      WidgetTester t,
      Map<String, dynamic> json, {
      bool asCoach = false,
      ValueChanged<MealItem>? onTap,
    }) => pumpMealDayWidget(
      t,
      ClientMealCard(
        asCoach: asCoach,
        onItemTap: onTap,
        meal: _meal(mealJson(items: [json])),
      ),
    );

    testWidgets('changedGramsShowPlannedStruckThenCurrent', (t) async {
      await pumpItem(
        t,
        item(mealItemJson(quantityG: 120), {'originalQuantityG': 80}),
      );
      final planned = t.widget<Text>(find.text('80 g'));
      expect(planned.style?.decoration, TextDecoration.lineThrough);
      expect(find.text('120 g'), findsOneWidget);
    });

    testWidgets('changedServingsShowPlannedStruck', (t) async {
      await pumpItem(
        t,
        item(mealItemJson(kind: 'RECIPE', recipeTitle: 'Soup', servings: 3), {
          'originalServings': 2,
        }),
      );
      expect(
        t.widget<Text>(find.text('2 servings')).style?.decoration,
        TextDecoration.lineThrough,
      );
      expect(find.text('3 servings'), findsOneWidget);
    });

    testWidgets('unchangedHasNoStrikeThrough', (t) async {
      await pumpItem(t, mealItemJson(quantityG: 80));
      expect(
        t.widget<Text>(find.text('80 g')).style?.decoration,
        isNot(TextDecoration.lineThrough),
      );
    });

    testWidgets('addedTagFollowsTheView', (t) async {
      final added = item(mealItemJson(), {
        'addedByClient': true,
        'originalQuantityG': null,
      });
      await pumpItem(t, added, asCoach: true);
      expect(find.text('Added by client'), findsOneWidget);
      await pumpItem(t, added);
      expect(find.text('Added by you'), findsOneWidget);
      expect(find.text('80 g').evaluate().length, 1);
    });

    testWidgets('removedIsDimmedStruckAndTagged', (t) async {
      final removed = item(mealItemJson(foodName: 'Oats'), {'removed': true});
      await pumpItem(t, removed, asCoach: true);
      expect(find.text('Removed by client'), findsOneWidget);
      expect(
        t.widget<Text>(find.text('Oats')).style?.decoration,
        TextDecoration.lineThrough,
      );
      expect(
        t.widget<Opacity>(find.byKey(const Key('meal-item-removed'))).opacity,
        0.5,
      );
      await pumpItem(t, removed);
      expect(find.text('Removed'), findsOneWidget);
    });

    testWidgets('ingredientMarkers', (t) async {
      ingredient(Map<String, dynamic> o) => {
        'id': 'i1',
        'foodId': 'f1',
        'foodName': 'Oats',
        'foodOwner': 'OWN',
        'foodDeleted': false,
        'quantityG': 100,
        'portionCount': null,
        'originalQuantityG': 100,
        'addedByClient': false,
        'removed': false,
        'nutrients': nutrientsJson(kcal: 300),
        ...o,
      };
      await pumpItem(
        t,
        mealItemJson(
          kind: 'RECIPE',
          recipeTitle: 'Soup',
          servings: 1,
          ingredients: [
            ingredient({'quantityG': 150}),
            ingredient({'id': 'i2', 'foodName': 'Milk', 'removed': true}),
            ingredient({
              'id': 'i3',
              'foodName': 'Nuts',
              'addedByClient': true,
              'originalQuantityG': null,
            }),
          ],
        ),
        asCoach: true,
      );
      await t.tap(find.text('Soup'));
      await t.pumpAndSettle();
      expect(
        t.widget<Text>(find.text('100 g').first).style?.decoration,
        TextDecoration.lineThrough,
      );
      expect(find.text('150 g'), findsOneWidget);
      expect(find.text('Removed by client'), findsOneWidget);
      expect(find.text('Added by client'), findsOneWidget);
      expect(
        t.widget<Text>(find.text('Milk')).style?.decoration,
        TextDecoration.lineThrough,
      );
    });

    testWidgets('tapCallsOnItemTapOnlyWhenGiven', (t) async {
      final taps = <String>[];
      await pumpItem(t, mealItemJson(id: 'a'), onTap: (i) => taps.add(i.id));
      await t.tap(find.text('Oats'));
      expect(taps, ['a']);
      await pumpItem(t, mealItemJson(id: 'a'));
      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('addButtonAndMenuOnlyWhenGiven', (t) async {
      await pumpMealDayWidget(
        t,
        ClientMealCard(
          asCoach: true,
          meal: _meal(mealJson()),
          onAdd: () {},
          menu: const Icon(Icons.more_vert),
        ),
      );
      expect(find.text('Add food or recipe'), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
    });
  });

  testWidgets('eatenSlotShowsInTheHeader', (t) async {
    await pumpMealDayWidget(
      t,
      ClientMealCard(
        meal: _meal(mealJson(name: 'Oat bowl')),
        asCoach: false,
        eaten: const Text('eaten-slot'),
      ),
    );
    expect(find.text('eaten-slot'), findsOneWidget);
  });
}
