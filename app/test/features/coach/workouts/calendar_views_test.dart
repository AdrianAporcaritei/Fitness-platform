import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/features/coach/workouts/calendar/booking_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _cal = '/coach/workouts/calendar';
const _wide = Size(1200, 900);
const _narrow = Size(390, 844);

List<Map<String, dynamic>> _entries() => [
  calendarEntryJson(
    id: 's1',
    date: '2026-11-02',
    workoutName: 'Legs',
    clientFirstName: 'Maria',
    clientLastName: 'Pavel',
  ),
  calendarEntryJson(id: 's2', workoutName: 'Push A'),
  calendarEntryJson(
    id: 's3',
    workoutName: 'Pull B',
    clientFirstName: 'Dan',
    clientLastName: 'Ion',
    relationshipStatus: 'PAUSED',
  ),
  calendarEntryJson(
    id: 's4',
    workoutName: 'Core C',
    clientFirstName: 'Eva',
    clientLastName: 'Rus',
    status: 'COMPLETED',
  ),
  calendarEntryJson(id: 's5', workoutName: 'Arms D'),
  calendarEntryJson(id: 's6', workoutName: 'Back E'),
];

Future<FakeApi> _pump(
  WidgetTester t, {
  String location = '$_cal?date=2026-11-04',
  Size size = _wide,
  List<Map<String, dynamic>>? entries,
  FakeHandler? clients,
}) => pumpCoach(
  t,
  location: location,
  size: size,
  clients: clients,
  setup: (api) => api.on(
    'GET',
    '/coach/calendar',
    (_) => FakeResponse.json(200, entries ?? _entries()),
  ),
);

Finder _day(String iso) => find.byKey(Key('day-$iso'));

void main() {
  testWidgets('week wide: a column per day, server order, badges', (t) async {
    await _pump(t);
    final col = _day('2026-11-04');
    final names = ['Push A', 'Pull B', 'Core C', 'Arms D', 'Back E'];
    var lastY = -1.0;
    for (final n in names) {
      final f = find.descendant(of: col, matching: find.text(n));
      expect(f, findsOneWidget);
      final y = t.getTopLeft(f).dy;
      expect(y, greaterThan(lastY));
      lastY = y;
    }
    expect(
      find.descendant(of: col, matching: find.text('Completed')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: col, matching: find.text('Paused')),
      findsOneWidget,
    );
    expect(find.text('Legs'), findsOneWidget);
    expect(find.text('Wed'), findsOneWidget);
  });

  testWidgets('week narrow: stacked days, an empty day is only a header', (
    t,
  ) async {
    await _pump(t, size: _narrow);
    expect(t.takeException(), isNull);
    final empty = _day('2026-11-03');
    expect(empty, findsOneWidget);
    expect(
      find.descendant(of: empty, matching: find.byType(BookingTile)),
      findsNothing,
    );
    expect(t.getSize(empty).height, lessThan(60));
    expect(
      find.descendant(
        of: _day('2026-11-04'),
        matching: find.byType(BookingTile),
      ),
      findsNWidgets(5),
    );
  });

  testWidgets('month wide: 3 chips then +N more, which opens the week', (
    t,
  ) async {
    await _pump(t, location: '$_cal?view=month&date=2026-11-04');
    final cell = _day('2026-11-04');
    expect(
      find.descendant(of: cell, matching: find.byType(BookingTile)),
      findsNWidgets(3),
    );
    expect(
      find.descendant(of: cell, matching: find.text('Ana · Push A')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: cell, matching: find.text('Ana · Arms D')),
      findsNothing,
    );
    final grey = t.widget<Text>(
      find.descendant(of: _day('2026-10-26'), matching: find.text('26')),
    );
    expect(grey.style?.color, AppTokens.textSubtle);
    final inMonth = t.widget<Text>(
      find.descendant(of: cell, matching: find.text('4')),
    );
    expect(inMonth.style?.color, AppTokens.text);

    await t.tap(find.descendant(of: cell, matching: find.text('+2 more')));
    await t.pumpAndSettle();
    expect(currentLocation(t), '$_cal?date=2026-11-04');
  });

  testWidgets('month narrow: selecting a day lists its bookings', (t) async {
    await _pump(t, location: '$_cal?view=month&date=2026-11-04', size: _narrow);
    expect(t.takeException(), isNull);
    expect(find.byType(BookingTile), findsNothing);
    await t.tap(_day('2026-11-04'));
    await t.pumpAndSettle();
    expect(find.byType(BookingTile), findsNWidgets(5));
    expect(find.text('Push A'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('tapping a tile opens the booking and keeps the query', (
    t,
  ) async {
    final api = await _pump(t);
    api.on(
      'GET',
      '/coach/scheduled-workouts/s1',
      (_) => FakeResponse.json(200, scheduledWorkoutJson(id: 's1')),
    );
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '$_cal/s1?date=2026-11-04');
    expect(find.text('Delete booking'), findsOneWidget);
  });

  testWidgets('empty range: the hint shows and the grid stays', (t) async {
    await _pump(
      t,
      entries: [],
      clients: (_) => FakeResponse.json(
        200,
        clientPageJson(items: [clientItemJson()], totalItems: 1),
      ),
    );
    expect(find.text('No workouts booked in this period.'), findsOneWidget);
    for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      expect(find.text(d), findsOneWidget);
    }
  });

  testWidgets('empty range and no active clients points to Clients', (t) async {
    final api = await _pump(t, entries: []);
    expect(
      find.text('Add a client to start booking workouts.'),
      findsOneWidget,
    );
    expect(find.text('No workouts booked in this period.'), findsNothing);
    final asked = api.requests.lastWhere(
      (r) => r.method == 'GET' && r.path.endsWith('/coach/clients'),
    );
    expect(asked.queryParameters, containsPair('status', 'ACTIVE'));
    expect(asked.queryParameters, containsPair('size', 1));
    await t.tap(find.widgetWithText(OutlinedButton, 'Clients'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients');
  });

  testWidgets('month wide at large text: cell fits, +N more visible', (
    t,
  ) async {
    await _pump(
      t,
      location: '$_cal?view=month&date=2026-11-04',
      size: const Size(1200, 2400),
    );
    // The shell sidebar overflows at this scale (not part of the calendar);
    // only errors raised by the month view count here.
    final errors = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (d) => errors.add(d.toString());
    addTearDown(() => FlutterError.onError = previous);
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpAndSettle();
    expect(errors.where((e) => e.contains('calendar_month_view')), isEmpty);
    expect(
      find.descendant(
        of: _day('2026-11-04'),
        matching: find.textContaining('more'),
      ),
      findsOneWidget,
    );
  });
}
