import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _cal = '/coach/workouts/calendar';

Map<String, dynamic> _lastQuery(FakeApi api) => api.requests
    .lastWhere((r) => r.method == 'GET' && r.path.endsWith('/coach/calendar'))
    .queryParameters;

Future<FakeApi> _pump(
  WidgetTester t, {
  String location = '$_cal?date=2026-11-04',
  FakeHandler? calendar,
  String locale = 'en',
}) => pumpCoach(
  t,
  location: location,
  locale: locale,
  setup: (api) => api.on(
    'GET',
    '/coach/calendar',
    calendar ?? (_) => FakeResponse.json(200, [calendarEntryJson()]),
  ),
);

void main() {
  testWidgets('shows the week, the Calendar tab and the entries', (t) async {
    final api = await _pump(t);
    expect(find.text('Nov 2 – Nov 8, 2026'), findsOneWidget);
    expect(_lastQuery(api), containsPair('from', '2026-11-02'));
    expect(_lastQuery(api), containsPair('to', '2026-11-08'));
    final tabs = t.widget<TabBar>(find.byType(TabBar));
    expect(
      tabs.controller?.index ??
          DefaultTabController.of(t.element(find.byType(TabBar))).index,
      3,
    );
    expect(find.textContaining('Push day'), findsOneWidget);
  });

  testWidgets('next moves a week and updates the URL', (t) async {
    final api = await _pump(t);
    await t.tap(find.byTooltip('Next'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '$_cal?date=2026-11-11');
    expect(_lastQuery(api), containsPair('from', '2026-11-09'));
    expect(_lastQuery(api), containsPair('to', '2026-11-15'));
    expect(find.text('Nov 9 – Nov 15, 2026'), findsOneWidget);
  });

  testWidgets('switching to month requests the whole grid', (t) async {
    final api = await _pump(t);
    await t.tap(find.text('Month'));
    await t.pumpAndSettle();
    expect(_lastQuery(api), containsPair('from', '2026-10-26'));
    expect(_lastQuery(api), containsPair('to', '2026-12-06'));
    expect(find.text('November 2026'), findsOneWidget);
  });

  testWidgets('a failure shows the error and Retry requests again', (t) async {
    final api = await _pump(
      t,
      calendar: (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'),
    );
    expect(find.text('Couldn\'t load the calendar.'), findsOneWidget);
    final before = api.count('GET', '/coach/calendar');
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(api.count('GET', '/coach/calendar'), before + 1);
  });

  testWidgets('Romanian labels', (t) async {
    await _pump(t, locale: 'ro');
    expect(find.text('Azi'), findsOneWidget);
  });

  testWidgets('clientPickerSearchesServer', (t) async {
    final api = await pumpCoach(
      t,
      location: '$_cal?date=2026-11-04',
      clients: (_) => FakeResponse.json(
        200,
        clientPageJson(
          items: [
            clientItemJson(
              id: '11111111-1111-4111-8111-111111111111',
              name: 'Maria Popescu',
            ),
            clientItemJson(id: 'c3', name: 'Invited Pop', status: 'INVITED'),
            clientItemJson(id: 'c4', name: 'Ended Pop', status: 'ENDED'),
          ],
        ),
      ),
      setup: (api) {
        api.on(
          'GET',
          '/clients/11111111-1111-4111-8111-111111111111',
          (_) => FakeResponse.json(
            200,
            clientSummaryJson(firstName: 'Maria', lastName: 'Popescu'),
          ),
        );
        api.on(
          'GET',
          '/coach/calendar',
          (_) => FakeResponse.json(200, [calendarEntryJson()]),
        );
      },
    );
    await t.enterText(find.byKey(const Key('calendar-client-filter')), 'pop');
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    final q = api.requests
        .lastWhere((r) => r.path.endsWith('/coach/clients'))
        .queryParameters;
    expect(q['q'], 'pop');
    expect(q['size'], 20);
    expect(find.text('Invited Pop'), findsNothing);
    expect(find.text('Ended Pop'), findsNothing);
    expect(find.widgetWithText(ListTile, 'All clients'), findsOneWidget);

    await t.tap(find.text('Maria Popescu'));
    await t.pumpAndSettle();
    expect(
      currentLocation(t),
      '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
    );
    expect(
      _lastQuery(api),
      containsPair('clientId', '11111111-1111-4111-8111-111111111111'),
    );

    await t.tap(find.byKey(const Key('calendar-client-filter')));
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ListTile, 'All clients'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '$_cal?date=2026-11-04');
  });

  testWidgets('a filtered calendar with no entries shows the client name', (
    t,
  ) async {
    await pumpCoach(
      t,
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
      setup: (api) {
        api.on(
          'GET',
          '/clients/11111111-1111-4111-8111-111111111111',
          (_) => FakeResponse.json(
            200,
            clientSummaryJson(
              firstName: 'Maria',
              lastName: 'Popescu',
              relationshipStatus: 'PAUSED',
              canWrite: false,
            ),
          ),
        );
        api.on('GET', '/coach/calendar', (_) => FakeResponse.json(200, []));
      },
    );
    final field = t.widget<TextField>(
      find.byKey(const Key('calendar-client-filter')),
    );
    expect(field.controller!.text, 'Maria Popescu');
    expect(find.text('All clients'), findsNothing);
  });

  testWidgets('a filtered client that is gone drops the filter', (t) async {
    await pumpCoach(
      t,
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
      setup: (api) {
        api.on(
          'GET',
          '/clients/11111111-1111-4111-8111-111111111111',
          (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
        );
        api.on('GET', '/coach/calendar', (_) => FakeResponse.json(200, []));
      },
    );
    await t.pumpAndSettle();
    expect(currentLocation(t), '$_cal?date=2026-11-04');
  });
}
