import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ana_fit_lab/core/errors/error_messages.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';

import '../../../support/fake_api.dart';
import '../../../support/fixtures.dart';
import '../../../support/test_app.dart';
import '../coach_test_support.dart';

const _cal = '/coach/workouts/calendar';

FakeResponse _clients(RequestOptions r) => FakeResponse.json(
  200,
  clientPageJson(
    items: [
      clientItemJson(
        id: '11111111-1111-4111-8111-111111111111',
        name: 'Maria Popescu',
      ),
      clientItemJson(
        id: '22222222-2222-4222-8222-222222222222',
        name: 'Dan Ion',
        status: 'PAUSED',
      ),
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
      '/clients/11111111-1111-4111-8111-111111111111',
      summary ??
          (_) => FakeResponse.json(
            200,
            clientSummaryJson(
              id: '11111111-1111-4111-8111-111111111111',
              firstName: 'Maria',
              lastName: 'Popescu',
            ),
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
              clientId: '11111111-1111-4111-8111-111111111111',
              clientFirstName: 'Maria',
              clientLastName: 'Popescu',
            ),
          ),
    );
  },
);

Finder _inDialog(String text) => find.descendant(
  of: find.byKey(const Key('book-dialog')),
  matching: find.text(text),
);

Finder get _bookButton => find.widgetWithText(FilledButton, 'Book');

Future<void> _openFromDay(WidgetTester t, String iso) async {
  // The padding corner of the day's "Any time" cell: always on screen, never
  // on a booking chip.
  await t.tapAt(
    t.getTopLeft(find.byKey(Key('anytime-$iso'))) + const Offset(1, 1),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('opened from a day: date preset, client from the filter', (
    t,
  ) async {
    await _pump(
      t,
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
    );
    await _openFromDay(t, '2026-11-04');
    expect(find.text('Wed, Nov 4, 2026'), findsOneWidget);
    expect(find.text('Maria Popescu'), findsWidgets);
    expect(find.text('Legs'), findsOneWidget);
    expect(find.textContaining('6'), findsWidgets);
  });

  testWidgets('Book stays disabled until a workout is chosen', (t) async {
    await _pump(
      t,
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
    );
    await _openFromDay(t, '2026-11-04');
    expect(t.widget<FilledButton>(_bookButton).onPressed, isNull);
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(_bookButton).onPressed, isNotNull);
  });

  testWidgets('Book posts, closes, refreshes and shows the snackbar', (
    t,
  ) async {
    final api = await _pump(
      t,
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
    );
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
    expect(body['clientId'], '11111111-1111-4111-8111-111111111111');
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
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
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
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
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
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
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
      location:
          '$_cal?date=2026-11-04&client=15015015-0150-4150-8150-150150150150',
      more: (api) => api.on(
        'GET',
        '/clients/15015015-0150-4150-8150-150150150150',
        (_) => FakeResponse.json(
          200,
          clientSummaryJson(
            id: '15015015-0150-4150-8150-150150150150',
            firstName: 'Zed',
            lastName: 'Last',
          ),
        ),
      ),
    );
    await _openFromDay(t, '2026-11-04');
    expect(find.text('Zed Last'), findsWidgets);
    expect(
      api.count('GET', '/clients/15015015-0150-4150-8150-150150150150'),
      greaterThan(0),
    );
  });

  testWidgets('a paused client is not preset', (t) async {
    await _pump(
      t,
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
      summary: (_) => FakeResponse.json(
        200,
        clientSummaryJson(
          id: '11111111-1111-4111-8111-111111111111',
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
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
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

  testWidgets('fits a short laptop viewport and Book stays reachable', (
    t,
  ) async {
    final api = await _pump(
      t,
      location:
          '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111',
      size: const Size(1366, 620),
    );
    await _openFromDay(t, '2026-11-04');
    await t.tap(find.text('Legs'));
    await t.pumpAndSettle();
    await t.tap(_bookButton);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(api.count('POST', '/coach/scheduled-workouts'), 1);
  });

  testWidgets('full-screen variant does not overflow in a short viewport', (
    t,
  ) async {
    await _pump(t, size: const Size(390, 500));
    await t.tap(find.text('Book workout'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(_bookButton.hitTestable(), findsOneWidget);
    await t.dragUntilVisible(
      find.text('Legs'),
      find.byType(SingleChildScrollView).last,
      const Offset(0, -80),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('a date before the picker range still opens the picker', (
    t,
  ) async {
    await _pump(t, location: '$_cal?date=1999-12-31');
    await _openFromDay(t, '1999-12-31');
    await t.tap(find.byIcon(Icons.event_outlined));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  group('time', () {
    const loc =
        '$_cal?date=2026-11-04&client=11111111-1111-4111-8111-111111111111';

    Future<void> openFromSlot(WidgetTester t, int hour) async {
      final col = find.byKey(const Key('day-2026-11-04'));
      await t.tapAt(t.getTopLeft(col) + Offset(10, hour * 48.0 + 10));
      await t.pumpAndSettle();
    }

    Map<String, dynamic> postBody(FakeApi api) {
      final post = api.requests.lastWhere((r) => r.method == 'POST');
      final d = post.data;
      return (d is String ? jsonDecode(d) : d) as Map<String, dynamic>;
    }

    Future<void> chooseWorkout(WidgetTester t) async {
      await t.tap(find.text('Legs'));
      await t.pumpAndSettle();
    }

    Future<void> pickTime(WidgetTester t, String hh, String mm) async {
      await t.tap(find.byKey(const Key('book-start-time')));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.keyboard_outlined));
      await t.pumpAndSettle();
      final fields = find.byType(TextField);
      await t.enterText(fields.at(fields.evaluate().length - 2), hh);
      await t.enterText(fields.at(fields.evaluate().length - 1), mm);
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
    }

    testWidgets('from the 18:00 slot: switch on, 18:00 and 60 min, posted', (
      t,
    ) async {
      final api = await _pump(t, location: loc, size: const Size(1366, 1100));
      await openFromSlot(t, 18);
      expect(t.widget<SwitchListTile>(find.byType(SwitchListTile)).value, true);
      expect(_inDialog('18:00'), findsOneWidget);
      expect(_inDialog('60 min'), findsOneWidget);
      await chooseWorkout(t);
      await t.tap(_bookButton);
      await t.pumpAndSettle();
      final body = postBody(api);
      expect(body['startTime'], '18:00');
      expect(body['durationMinutes'], 60);
      expect(find.textContaining('at 18:00'), findsOneWidget);
    });

    testWidgets('from the toolbar: switch off and no time keys', (t) async {
      final api = await _pump(t, location: loc);
      await t.tap(find.text('Book workout'));
      await t.pumpAndSettle();
      expect(
        t.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        false,
      );
      await chooseWorkout(t);
      await t.tap(_bookButton);
      await t.pumpAndSettle();
      final body = postBody(api);
      // The generated model serializes absent optionals as null.
      expect(body['startTime'], isNull);
      expect(body['durationMinutes'], isNull);
      expect(find.textContaining('Booked Legs for Maria Popescu on'), findsOne);
      expect(find.textContaining(' at '), findsNothing);
    });

    testWidgets('turning the switch on presets 18:00', (t) async {
      await _pump(t, location: loc);
      await t.tap(find.text('Book workout'));
      await t.pumpAndSettle();
      await t.tap(find.byType(SwitchListTile));
      await t.pumpAndSettle();
      expect(_inDialog('18:00'), findsOneWidget);
    });

    testWidgets('23:30 + 60 min ends after midnight: error, Book disabled', (
      t,
    ) async {
      await _pump(t, location: loc, size: const Size(1366, 1100));
      await openFromSlot(t, 18);
      await chooseWorkout(t);
      await pickTime(t, '23', '30');
      expect(find.text('Ends after midnight.'), findsOneWidget);
      expect(t.widget<FilledButton>(_bookButton).onPressed, isNull);
    });

    testWidgets('23:00 + 60 min is allowed', (t) async {
      final api = await _pump(t, location: loc, size: const Size(1366, 1100));
      await openFromSlot(t, 18);
      await chooseWorkout(t);
      await pickTime(t, '23', '00');
      expect(find.text('Ends after midnight.'), findsNothing);
      await t.tap(_bookButton);
      await t.pumpAndSettle();
      expect(postBody(api)['startTime'], '23:00');
    });

    testWidgets('a chosen duration is sent', (t) async {
      final api = await _pump(t, location: loc, size: const Size(1366, 1100));
      await openFromSlot(t, 18);
      await chooseWorkout(t);
      await t.tap(find.text('60 min'));
      await t.pumpAndSettle();
      await t.tap(find.text('90 min').last);
      await t.pumpAndSettle();
      await t.tap(_bookButton);
      await t.pumpAndSettle();
      expect(postBody(api)['durationMinutes'], 90);
    });

    testWidgets('a startTime field error shows under the time row', (t) async {
      await _pump(
        t,
        location: loc,
        size: const Size(1366, 1100),
        book: (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'startTime', 'code': 'REQUIRED'},
          ],
        ),
      );
      await openFromSlot(t, 18);
      await chooseWorkout(t);
      await t.tap(_bookButton);
      await t.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('book-time-row')),
          matching: find.text(
            fieldErrorMessage(
              AppLocalizations.of(t.element(find.byType(Dialog))),
              'REQUIRED',
            ),
          ),
        ),
        findsOneWidget,
      );
    });
  });
}
