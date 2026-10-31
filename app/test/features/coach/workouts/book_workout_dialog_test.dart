import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _cal = '/coach/workouts/calendar';

FakeResponse _clients(RequestOptions r) => FakeResponse.json(
  200,
  clientPageJson(
    items: [
      clientItemJson(id: 'c1', name: 'Maria Popescu'),
      clientItemJson(id: 'c2', name: 'Dan Ion', status: 'PAUSED'),
    ],
  ),
);

Future<FakeApi> _pump(
  WidgetTester t, {
  String location = '$_cal?date=2026-11-04',
  Size? size,
  FakeHandler? book,
  FakeHandler? workouts,
  FakeHandler? summary,
  void Function(FakeApi api)? more,
}) => pumpCoach(
  t,
  location: location,
  size: size,
  clients: _clients,
  setup: (api) {
    api.on(
      'GET',
      '/clients/c1',
      summary ??
          (_) => FakeResponse.json(
            200,
            clientSummaryJson(firstName: 'Maria', lastName: 'Popescu'),
          ),
    );
    more?.call(api);
    api.on('GET', '/coach/calendar', (_) => FakeResponse.json(200, []));
    api.on(
      'GET',
      '/coach/workouts',
      workouts ??
          (_) => FakeResponse.json(
            200,
            workoutPageJson(
              items: [
                workoutItemJson(id: 'w1', name: 'Legs', exerciseCount: 6),
                workoutItemJson(id: 'w2', name: 'Push day'),
              ],
            ),
          ),
    );
    api.on(
      'POST',
      '/coach/scheduled-workouts',
      book ??
          (_) => FakeResponse.json(
            201,
            scheduledWorkoutJson(
              id: 's9',
              name: 'Legs',
              clientId: 'c1',
              clientFirstName: 'Maria',
              clientLastName: 'Popescu',
            ),
          ),
    );
  },
);

Finder get _bookButton => find.widgetWithText(FilledButton, 'Book');

Future<void> _openFromDay(WidgetTester t, String iso) async {
  await t.tap(find.byKey(Key('day-$iso')));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('opened from a day: date preset, client from the filter', (
    t,
  ) async {
    await _pump(t, location: '$_cal?date=2026-11-04&client=c1');
    await _openFromDay(t, '2026-11-04');
    expect(find.text('Wed, Nov 4, 2026'), findsOneWidget);
    expect(find.text('Maria Popescu'), findsWidgets);
    expect(find.text('Legs'), findsOneWidget);
    expect(find.textContaining('6'), findsWidgets);
  });

  testWidgets('Book stays disabled until a workout is chosen', (t) async {
    await _pump(t, location: '$_cal?date=2026-11-04&client=c1');
    await _openFromDay(t, '2026-11-04');
    expect(t.widget<FilledButton>(_bookButton).onPressed, isNull);
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(_bookButton).onPressed, isNotNull);
  });

  testWidgets('Book posts, closes, refreshes and shows the snackbar', (
    t,
  ) async {
    final api = await _pump(t, location: '$_cal?date=2026-11-04&client=c1');
    await _openFromDay(t, '2026-11-04');
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    final before = api.count('GET', '/coach/calendar');
    await t.tap(_bookButton);
    await t.pumpAndSettle();

    final post = api.requests.lastWhere((r) => r.method == 'POST');
    final body = post.data is String
        ? jsonDecode(post.data as String)
        : post.data;
    expect(body['clientId'], 'c1');
    expect(body['workoutId'], 'w1');
    expect(body['date'], startsWith('2026-11-04'));
    expect(find.byType(Dialog), findsNothing);
    expect(
      find.textContaining('Booked Legs for Maria Popescu on'),
      findsOneWidget,
    );
    expect(find.text('Open'), findsOneWidget);
    expect(api.count('GET', '/coach/calendar'), before + 1);
  });

  testWidgets('Open in the snackbar goes to the booking', (t) async {
    await _pump(
      t,
      location: '$_cal?date=2026-11-04&client=c1',
      more: (api) => api.on(
        'GET',
        '/coach/scheduled-workouts/s9',
        (_) => FakeResponse.json(200, scheduledWorkoutJson(id: 's9')),
      ),
    );
    await _openFromDay(t, '2026-11-04');
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    await t.tap(_bookButton);
    await t.pumpAndSettle();
    await t.tap(find.text('Open'));
    await t.pumpAndSettle(const Duration(milliseconds: 100));
    expect(currentLocation(t), startsWith('$_cal/s9'));
  });

  testWidgets('404 CLIENT_NOT_FOUND shows a message and clears the client', (
    t,
  ) async {
    await _pump(
      t,
      location: '$_cal?date=2026-11-04&client=c1',
      book: (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
    );
    await _openFromDay(t, '2026-11-04');
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    await t.tap(_bookButton);
    await t.pumpAndSettle();
    expect(find.text('This client can no longer be booked.'), findsOneWidget);
    expect(find.byType(Dialog), findsOneWidget);
    expect(t.widget<FilledButton>(_bookButton).onPressed, isNull);
  });

  testWidgets('other errors are shown inline', (t) async {
    await _pump(
      t,
      location: '$_cal?date=2026-11-04&client=c1',
      book: (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'),
    );
    await _openFromDay(t, '2026-11-04');
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    await t.tap(_bookButton);
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.textContaining('Something went wrong'), findsOneWidget);
  });

  testWidgets('an empty library offers to create a workout', (t) async {
    await _pump(t, workouts: (_) => FakeResponse.json(200, workoutPageJson()));
    await t.tap(find.text('Book workout'));
    await t.pumpAndSettle();
    expect(find.text('Your workout library is empty.'), findsOneWidget);
    await t.tap(find.text('Create workout'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/workouts/library/new');
  });

  testWidgets('narrow screens open it full-screen', (t) async {
    await _pump(t, size: const Size(390, 844));
    await t.tap(find.text('Book workout'));
    await t.pumpAndSettle();
    expect(t.getSize(find.byKey(const Key('book-dialog'))).width, 390);
  });

  testWidgets('wide screens open a dialog', (t) async {
    await _pump(t);
    await t.tap(find.text('Book workout'));
    await t.pumpAndSettle();
    expect(
      t.getSize(find.byKey(const Key('book-dialog'))).width,
      lessThan(700),
    );
  });

  testWidgets('the client field offers ACTIVE and PAUSED clients only', (
    t,
  ) async {
    final api = await _pump(t);
    await t.tap(find.text('Book workout'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('book-client')));
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    final q = api.requests
        .lastWhere((r) => r.path.endsWith('/coach/clients'))
        .queryParameters;
    expect(q['status'], 'ACTIVE');
  });

  testWidgets('preset client is found by id, beyond any list page', (t) async {
    final api = await _pump(
      t,
      location: '$_cal?date=2026-11-04&client=c150',
      more: (api) => api.on(
        'GET',
        '/clients/c150',
        (_) => FakeResponse.json(
          200,
          clientSummaryJson(id: 'c150', firstName: 'Zed', lastName: 'Last'),
        ),
      ),
    );
    await _openFromDay(t, '2026-11-04');
    expect(find.text('Zed Last'), findsWidgets);
    expect(api.count('GET', '/clients/c150'), greaterThan(0));
  });

  testWidgets('a paused client is not preset', (t) async {
    await _pump(
      t,
      location: '$_cal?date=2026-11-04&client=c1',
      summary: (_) => FakeResponse.json(
        200,
        clientSummaryJson(
          firstName: 'Maria',
          lastName: 'Popescu',
          relationshipStatus: 'PAUSED',
          canWrite: false,
        ),
      ),
    );
    await _openFromDay(t, '2026-11-04');
    final field = t.widget<TextField>(find.byKey(const Key('book-client')));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('close and Cancel are disabled while booking', (t) async {
    final gate = Completer<void>();
    await _pump(
      t,
      location: '$_cal?date=2026-11-04&client=c1',
      book: (_) async {
        await gate.future;
        return FakeResponse.json(
          201,
          scheduledWorkoutJson(id: 's9', name: 'Legs'),
        );
      },
    );
    await _openFromDay(t, '2026-11-04');
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    await t.tap(_bookButton);
    await t.pump();
    expect(
      t.widget<TextButton>(find.widgetWithText(TextButton, 'Cancel')).onPressed,
      isNull,
    );
    expect(
      t
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.close).first,
          )
          .onPressed,
      isNull,
    );
    await t.tapAt(const Offset(5, 5));
    await t.pump();
    expect(find.byType(Dialog), findsOneWidget);
    gate.complete();
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.textContaining('Booked Legs'), findsOneWidget);
  });

  testWidgets('the booking picker drops PAUSED rows', (t) async {
    await _pump(t);
    await t.tap(find.text('Book workout'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('book-client')));
    await t.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Maria Popescu'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Dan Ion'), findsNothing);
  });
}
