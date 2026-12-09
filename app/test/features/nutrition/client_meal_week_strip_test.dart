import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/features/nutrition/client_plans/week_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'client_meal_day_support.dart';

Widget _strip({
  DateTime? selected,
  Set<DateTime>? planned,
  Map<DateTime, Color>? dots,
  ValueChanged<DateTime>? onDate,
  ValueChanged<DateTime>? onWeek,
}) => WeekStrip(
  weekStart: DateTime(2026, 11, 16),
  selected: selected,
  today: DateTime(2026, 11, 18),
  plannedDates: planned ?? const {},
  dots: dots ?? const {},
  onDateChanged: onDate ?? (_) {},
  onWeekChanged: onWeek ?? (_) {},
);

void main() {
  testWidgets('showsMondayToSundayInEnglish', (t) async {
    await pumpMealDayWidget(t, _strip());
    for (final name in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      expect(find.text(name), findsOneWidget);
    }
    for (var d = 16; d <= 22; d++) {
      expect(find.byKey(Key('week-day-2026-11-$d')), findsOneWidget);
    }
    expect(find.text('November 2026'), findsOneWidget);
  });

  testWidgets('showsRomanianNames', (t) async {
    await pumpMealDayWidget(t, _strip(), locale: 'ro');
    for (final name in ['Lun', 'Mar', 'Mie', 'Joi', 'Vin', 'Sâm', 'Dum']) {
      expect(find.text(name), findsOneWidget);
    }
  });

  testWidgets('todayIsHighlightedAndDotsMarkPlannedDays', (t) async {
    await pumpMealDayWidget(
      t,
      _strip(
        selected: DateTime(2026, 11, 20),
        planned: {DateTime(2026, 11, 17), DateTime(2026, 11, 20)},
      ),
    );
    expect(find.byKey(const Key('week-today-2026-11-18')), findsOneWidget);
    expect(find.byKey(const Key('week-today-2026-11-17')), findsNothing);
    expect(find.byKey(const Key('week-dot-2026-11-17')), findsOneWidget);
    expect(find.byKey(const Key('week-dot-2026-11-20')), findsOneWidget);
    expect(
      (t
                  .widget<DecoratedBox>(
                    find.byKey(const Key('week-dot-2026-11-17')),
                  )
                  .decoration
              as BoxDecoration)
          .color,
      AppTokens.info,
    );
    expect(find.byKey(const Key('week-dot-2026-11-18')), findsNothing);
    expect(find.byKey(const Key('week-selected-2026-11-20')), findsOneWidget);
  });

  testWidgets('tappingADayReportsIt', (t) async {
    DateTime? got;
    await pumpMealDayWidget(t, _strip(onDate: (d) => got = d));
    await t.tap(find.byKey(const Key('week-day-2026-11-19')));
    expect(got, DateTime(2026, 11, 19));
  });

  testWidgets('previousAndNextChangeTheWeek', (t) async {
    final weeks = <DateTime>[];
    await pumpMealDayWidget(t, _strip(onWeek: weeks.add));
    await t.tap(find.byTooltip('Previous week'));
    await t.tap(find.byTooltip('Next week'));
    expect(weeks, [DateTime(2026, 11, 9), DateTime(2026, 11, 23)]);
  });

  testWidgets('calendarIconPicksADate', (t) async {
    DateTime? got;
    await pumpMealDayWidget(t, _strip(onDate: (d) => got = d));
    await t.tap(find.byTooltip('Pick a date'));
    await t.pumpAndSettle();
    await t.tap(find.text('25'));
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(got, DateTime(2026, 11, 25));
  });

  testWidgets('coloredDotsReplaceThePlannedDotOfTheirDay', (t) async {
    await pumpMealDayWidget(
      t,
      _strip(
        planned: {DateTime(2026, 11, 17)},
        dots: {
          DateTime(2026, 11, 17): Colors.green,
          DateTime(2026, 11, 19): Colors.red,
        },
      ),
    );
    Color? color(String iso) =>
        (t.widget<DecoratedBox>(find.byKey(Key('week-dot-$iso'))).decoration
                as BoxDecoration)
            .color;
    expect(color('2026-11-17'), Colors.green);
    expect(color('2026-11-19'), Colors.red);
    expect(find.byKey(const Key('week-dot-2026-11-18')), findsNothing);
  });
}
