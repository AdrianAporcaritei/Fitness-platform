import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/core/widgets/star_rating.dart';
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
  testWidgets('week wide: a column per day, any-time strip in server order', (
    t,
  ) async {
    await _pump(t);
    final strip = find.byKey(const Key('anytime-2026-11-04'));
    var lastY = -1.0;
    for (final n in ['Push A', 'Pull B', 'Core C', 'Arms D', 'Back E']) {
      final g = find.descendant(of: strip, matching: find.textContaining(n));
      expect(g, findsOneWidget);
      final y = t.getTopLeft(g).dy;
      expect(y, greaterThan(lastY));
      lastY = y;
    }
    expect(find.text('Any time'), findsOneWidget);
    expect(find.textContaining('Legs'), findsOneWidget);
    expect(find.text('Wed'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('23:00'), findsOneWidget);
    for (var i = 2; i <= 8; i++) {
      expect(_day('2026-11-0$i'), findsOneWidget);
    }
  });

  testWidgets('a timed booking sits at its hour inside its day column', (
    t,
  ) async {
    await _pump(
      t,
      entries: [
        calendarEntryJson(
          id: 'b1',
          startTime: '18:00',
          durationMinutes: 60,
          status: 'COMPLETED',
          relationshipStatus: 'PAUSED',
        ),
        calendarEntryJson(id: 'u1', workoutName: 'Any one'),
      ],
    );
    final col = _day('2026-11-04');
    final block = find.byKey(const Key('block-b1'));
    expect(find.descendant(of: col, matching: block), findsOneWidget);
    expect(t.getTopLeft(block).dy - t.getTopLeft(col).dy, 18 * 48);
    expect(t.getSize(block).height, 48);
    expect(find.textContaining('18:00–19:00'), findsOneWidget);
    final strip = find.byKey(const Key('anytime-2026-11-04'));
    expect(
      find.descendant(of: strip, matching: find.textContaining('Any one')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: col, matching: find.textContaining('Any one')),
      findsNothing,
    );
  });

  testWidgets('status icons sit inside 60 and 30 minute blocks', (t) async {
    await _pump(
      t,
      entries: [
        calendarEntryJson(
          id: 'done',
          startTime: '09:00',
          durationMinutes: 60,
          status: 'COMPLETED',
        ),
        calendarEntryJson(
          id: 'pz',
          date: '2026-11-05',
          startTime: '09:00',
          durationMinutes: 30,
          relationshipStatus: 'PAUSED',
        ),
        calendarEntryJson(
          id: 'both',
          date: '2026-11-06',
          startTime: '09:00',
          durationMinutes: 30,
          status: 'IN_PROGRESS',
          relationshipStatus: 'PAUSED',
        ),
        calendarEntryJson(
          id: 'plain',
          date: '2026-11-07',
          startTime: '09:00',
          durationMinutes: 60,
        ),
      ],
    );
    void inside(String id, String tip) {
      final block = t.getRect(find.byKey(Key('block-$id')));
      final icon = find.descendant(
        of: find.byKey(Key('block-$id')),
        matching: find.byTooltip(tip),
      );
      expect(icon, findsOneWidget);
      final r = t.getRect(icon);
      expect(block.contains(r.topLeft), isTrue);
      expect(block.contains(r.bottomRight - const Offset(0.1, 0.1)), isTrue);
    }

    inside('done', 'Completed');
    inside('pz', 'Paused');
    inside('both', 'Paused');
    inside('both', 'In progress');
    expect(
      find.descendant(
        of: find.byKey(const Key('block-plain')),
        matching: find.byType(Tooltip),
      ),
      findsNothing,
    );
    expect(t.takeException(), isNull);
    final sem = t.getSemantics(
      find.descendant(
        of: find.byKey(const Key('block-done')),
        matching: find.byTooltip('Completed'),
      ),
    );
    expect(sem.label, contains('Completed'));
  });

  testWidgets('missedTileStyle', (t) async {
    await _pump(
      t,
      entries: [
        calendarEntryJson(id: 'm1', workoutName: 'Missed one', missed: true),
        calendarEntryJson(id: 'p1', workoutName: 'Plain one'),
      ],
    );
    Finder tile(String name) => find.ancestor(
      of: find.textContaining(name),
      matching: find.byType(BookingTile),
    );
    expect(
      find.descendant(
        of: tile('Missed one').first,
        matching: find.byTooltip('Missed'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: tile('Plain one').first,
        matching: find.byTooltip('Missed'),
      ),
      findsNothing,
    );
    final missedBox = t.widget<Material>(
      find
          .descendant(
            of: tile('Missed one').first,
            matching: find.byType(Material),
          )
          .first,
    );
    expect(
      (missedBox.shape as RoundedRectangleBorder).side.color,
      AppTokens.warning,
    );
  });

  testWidgets('completedTileShowsStars', (t) async {
    await _pump(
      t,
      entries: [
        calendarEntryJson(
          id: 'r1',
          workoutName: 'Rated one',
          status: 'COMPLETED',
          rating: 4,
        ),
        calendarEntryJson(id: 'p1', workoutName: 'Plain one'),
      ],
    );
    Finder stars(String name) => find.descendant(
      of: find
          .ancestor(
            of: find.textContaining(name),
            matching: find.byType(BookingTile),
          )
          .first,
      matching: find.byType(StarRating),
    );
    expect(stars('Rated one'), findsOneWidget);
    expect(t.widget<StarRating>(stars('Rated one')).value, 4);
    expect(stars('Plain one'), findsNothing);
  });

  testWidgets('an untimed completed booking shows its icon in the chip', (
    t,
  ) async {
    await _pump(
      t,
      entries: [calendarEntryJson(id: 'u', status: 'COMPLETED')],
    );
    final chip = find.ancestor(
      of: find.text('Ana · Push day'),
      matching: find.byType(BookingTile),
    );
    final icon = find.descendant(
      of: chip,
      matching: find.byTooltip('Completed'),
    );
    expect(icon, findsOneWidget);
    final c = t.getRect(chip);
    final r = t.getRect(icon);
    expect(c.contains(r.topLeft), isTrue);
    expect(c.contains(r.bottomRight - const Offset(0.1, 0.1)), isTrue);
  });

  testWidgets('overlapping bookings share the column, adjacent ones do not', (
    t,
  ) async {
    await _pump(
      t,
      entries: [
        calendarEntryJson(id: 'a', startTime: '18:00', durationMinutes: 60),
        calendarEntryJson(id: 'b', startTime: '18:30', durationMinutes: 60),
        calendarEntryJson(
          id: 'c',
          date: '2026-11-05',
          startTime: '18:00',
          durationMinutes: 60,
        ),
        calendarEntryJson(
          id: 'd',
          date: '2026-11-05',
          startTime: '19:00',
          durationMinutes: 60,
        ),
      ],
    );
    final colA = t.getTopLeft(_day('2026-11-04')).dx;
    final w = t.getSize(_day('2026-11-04')).width;
    final a = find.byKey(const Key('block-a'));
    final b = find.byKey(const Key('block-b'));
    expect(t.getSize(a).width, closeTo(w / 2, 0.5));
    expect(t.getSize(b).width, closeTo(w / 2, 0.5));
    expect(t.getTopLeft(a).dx, closeTo(colA, 0.5));
    expect(t.getTopLeft(b).dx, closeTo(colA + w / 2, 0.5));
    for (final id in ['c', 'd']) {
      expect(t.getSize(find.byKey(Key('block-$id'))).width, closeTo(w, 0.5));
    }
  });

  testWidgets('the grid opens at 06:00, or at an earlier booking', (t) async {
    await _pump(
      t,
      entries: [
        calendarEntryJson(id: 'a', startTime: '18:00', durationMinutes: 60),
      ],
    );
    final scroll = find.byKey(const Key('grid-scroll'));
    expect(t.widget<SingleChildScrollView>(scroll).controller!.offset, 288);
    expect(
      t.getTopLeft(find.text('06:00')).dy - t.getTopLeft(scroll).dy,
      lessThan(8),
    );
  });

  testWidgets('an early booking is visible when the grid opens', (t) async {
    await _pump(
      t,
      entries: [
        calendarEntryJson(id: 'e', startTime: '05:30', durationMinutes: 60),
      ],
    );
    final scroll = find.byKey(const Key('grid-scroll'));
    expect(t.widget<SingleChildScrollView>(scroll).controller!.offset, 264);
    expect(
      t.getTopLeft(find.byKey(const Key('block-e'))).dy,
      greaterThanOrEqualTo(t.getTopLeft(scroll).dy),
    );
  });

  testWidgets('tapping an empty hour opens Book with that day', (t) async {
    await _pump(t);
    final col = _day('2026-11-05');
    await t.tapAt(t.getTopLeft(col) + const Offset(10, 10 * 48 + 10));
    await t.pumpAndSettle();
    expect(find.text('Thu, Nov 5, 2026'), findsWidgets);
    expect(t.widget<SwitchListTile>(find.byType(SwitchListTile)).value, true);
    expect(
      find.descendant(
        of: find.byKey(const Key('book-time-row')),
        matching: find.text('10:00'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping an empty any-time cell opens Book with that day', (
    t,
  ) async {
    await _pump(t);
    await t.tapAt(
      t.getTopLeft(find.byKey(const Key('anytime-2026-11-06'))) +
          const Offset(10, 10),
    );
    await t.pumpAndSettle();
    expect(find.text('Fri, Nov 6, 2026'), findsWidgets);
  });

  testWidgets('week narrow: one day, stepped with the arrows', (t) async {
    await _pump(t, size: _narrow);
    expect(t.takeException(), isNull);
    expect(_day('2026-11-04'), findsOneWidget);
    expect(_day('2026-11-05'), findsNothing);
    expect(find.text('Any time'), findsOneWidget);
    expect(find.text('Wed, Nov 4'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('anytime-2026-11-04')),
        matching: find.byType(BookingTile),
      ),
      findsNWidgets(5),
    );
    await t.tap(find.byTooltip('Next day'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '$_cal?date=2026-11-05');
    expect(_day('2026-11-05'), findsOneWidget);
    await t.tap(find.byTooltip('Previous day'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Previous day'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '$_cal?date=2026-11-03');
    expect(t.takeException(), isNull);
  });

  testWidgets('week wide: no overflow with a busy day', (t) async {
    await _pump(
      t,
      entries: [
        for (var i = 0; i < 4; i++)
          calendarEntryJson(
            id: 'x$i',
            startTime: '09:${i * 5 + 10}',
            durationMinutes: 30,
            workoutName: 'A very long workout name $i',
          ),
      ],
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('Romanian: the any-time label', (t) async {
    await pumpCoach(
      t,
      location: '$_cal?date=2026-11-04',
      locale: 'ro',
      size: _wide,
      setup: (api) => api.on(
        'GET',
        '/coach/calendar',
        (_) => FakeResponse.json(200, _entries()),
      ),
    );
    expect(find.text('Oricând'), findsOneWidget);
  });

  testWidgets('month chip shows the start time of a timed booking', (t) async {
    await _pump(
      t,
      location: '$_cal?view=month&date=2026-11-04',
      entries: [
        calendarEntryJson(
          id: 'm1',
          date: '2026-11-04',
          startTime: '18:00',
          durationMinutes: 60,
          workoutName: 'Legs',
          clientFirstName: 'Maria',
        ),
        calendarEntryJson(id: 'm2', workoutName: 'Push A'),
      ],
    );
    expect(find.text('18:00 Maria · Legs'), findsOneWidget);
    expect(find.text('Ana · Push A'), findsOneWidget);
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

  testWidgets('month narrow: a timed booking card shows its time range', (
    t,
  ) async {
    await _pump(
      t,
      location: '$_cal?view=month&date=2026-11-04',
      size: _narrow,
      entries: [
        calendarEntryJson(
          id: 'm1',
          date: '2026-11-04',
          startTime: '18:00',
          durationMinutes: 60,
        ),
        calendarEntryJson(id: 'm2', workoutName: 'Push A'),
      ],
    );
    await t.tap(_day('2026-11-04'));
    await t.pumpAndSettle();
    expect(find.textContaining('18:00–19:00'), findsOneWidget);
    expect(find.byType(BookingTile), findsNWidgets(2));
  });

  testWidgets('week narrow: the day label is accented on today', (t) async {
    await _pump(t, location: '$_cal?date=2026-10-11', size: _narrow);
    Color? colorOf(String text) => t.widget<Text>(find.text(text)).style?.color;
    expect(colorOf('Sun, Oct 11'), AppTokens.accent);
    await t.tap(find.byTooltip('Next day'));
    await t.pumpAndSettle();
    expect(colorOf('Mon, Oct 12'), isNot(AppTokens.accent));
  });

  testWidgets('tapping a block opens the booking and keeps the query', (
    t,
  ) async {
    final api = await _pump(
      t,
      entries: [
        calendarEntryJson(id: 's1', startTime: '07:00', durationMinutes: 60),
      ],
    );
    api.on(
      'GET',
      '/coach/scheduled-workouts/s1',
      (_) => FakeResponse.json(200, scheduledWorkoutJson(id: 's1')),
    );
    await t.tap(find.byKey(const Key('block-s1')));
    await t.pumpAndSettle();
    expect(currentLocation(t), '$_cal/s1?date=2026-11-04');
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
    await t.tap(find.textContaining('Legs'));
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

  group('plan marker', () {
    final planEntries = [
      calendarEntryJson(
        id: 'pl',
        workoutName: 'Plan one',
        planId: 'p1',
        planName: 'Strength 8w',
        dayIndex: 2,
      ),
      calendarEntryJson(id: 'pn', workoutName: 'Plain one'),
      calendarEntryJson(
        id: 'pt',
        workoutName: 'Timed plan',
        startTime: '09:00',
        durationMinutes: 60,
        planId: 'p1',
        planName: 'Strength 8w',
        dayIndex: 2,
      ),
    ];

    Finder icons(String key) => find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byIcon(Icons.view_week_outlined),
    );

    testWidgets('week view marks plan bookings only', (t) async {
      await _pump(t, entries: planEntries);
      expect(icons('anytime-2026-11-04'), findsOneWidget);
      expect(find.byTooltip('From plan Strength 8w'), findsNWidgets(2));
      expect(icons('block-pt'), findsOneWidget);
    });

    testWidgets('month view marks plan bookings only', (t) async {
      await _pump(
        t,
        location: '$_cal?view=month&date=2026-11-04',
        entries: planEntries,
      );
      expect(icons('day-2026-11-04'), findsNWidgets(2));
      expect(find.byIcon(Icons.view_week_outlined), findsNWidgets(2));
    });
  });
}
