import 'dart:async';

import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import 'admin_test_support.dart';

const _switchPath = '/admin/settings/coach-signup';

Switch _switch(WidgetTester t) => t.widget<Switch>(find.byType(Switch));

/// The count shown in the card labelled [label].
Finder _count(String label, int value) => find.descendant(
  of: find.ancestor(of: find.text(label).last, matching: find.byType(Card)),
  matching: find.text('$value'),
);

/// The body the switch sent last.
Object? _sent(FakeApi api) =>
    api.requests.lastWhere((r) => r.path.endsWith(_switchPath)).data;

void _answerSwitch(FakeApi api, FakeHandler handler) =>
    api.on('PUT', _switchPath, handler);

/// A server that keeps the coach signup setting, starting at [enabled].
/// [answer] gives the reply to a change, after it was applied.
Future<FakeApi> _pumpWithSetting(
  WidgetTester t, {
  required bool enabled,
  FakeHandler? answer,
}) => pumpAdmin(
  t,
  overview: (_) =>
      FakeResponse.json(200, adminOverviewJson(coachSignupEnabled: enabled)),
  setup: (api) => _answerSwitch(api, (r) async {
    final reply =
        await answer?.call(r) ?? FakeResponse.json(200, {'enabled': !enabled});
    enabled = !enabled;
    return reply;
  }),
);

Future<void> _tapSwitch(WidgetTester t) async {
  await t.tap(find.byType(Switch));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('loading, then every count', (t) async {
    final gate = Completer<FakeResponse>();
    // The spinner never settles, so the page is opened from another one and
    // pumped by hand.
    await pumpAdmin(t, at: '/admin/coaches', overview: (_) => gate.future);
    await t.tap(find.text('Overview'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete(FakeResponse.json(200, adminOverviewJson()));
    await t.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(_count('Coaches', 3), findsOneWidget);
    expect(_count('Clients', 12), findsOneWidget);
    expect(_count('New in the last 7 days', 2), findsOneWidget);
    expect(_count('New in the last 30 days', 5), findsOneWidget);
    expect(_count('Email not confirmed', 4), findsOneWidget);
    expect(_count('Suspended', 1), findsOneWidget);
    expect(find.text('Coach signup'), findsOneWidget);
    expect(_switch(t).value, isTrue);
  });

  testWidgets('error shows Retry, which reloads', (t) async {
    var fail = true;
    await pumpAdmin(
      t,
      overview: (_) => fail
          ? FakeResponse.problem(500, 'INTERNAL_ERROR')
          : FakeResponse.json(200, adminOverviewJson()),
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('Retry'), findsNothing);
    expect(_count('Clients', 12), findsOneWidget);
  });

  testWidgets(
    'switching signup off asks first; Cancel changes nothing and sends nothing',
    (t) async {
      final api = await pumpAdmin(t);
      await _tapSwitch(t);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Close coach signup?'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(_switch(t).value, isTrue);
      expect(api.count('PUT', _switchPath), 0);
    },
  );

  testWidgets('confirming sends enabled:false and shows the new position', (
    t,
  ) async {
    final api = await _pumpWithSetting(t, enabled: true);
    final loads = api.count('GET', '/admin/overview');
    await _tapSwitch(t);
    await t.tap(find.widgetWithText(FilledButton, 'Close signup'));
    await t.pumpAndSettle();
    expect(_sent(api), {'enabled': false});
    expect(_switch(t).value, isFalse);
    expect(api.count('GET', '/admin/overview'), loads + 1);
    expect(_switch(t).onChanged, isNotNull);
  });

  testWidgets('switching on asks first and sends enabled:true', (t) async {
    final api = await _pumpWithSetting(t, enabled: false);
    await _tapSwitch(t);
    expect(
      find.text(
        'Open coach signup? Anyone will be able to create a coach account.',
      ),
      findsOneWidget,
    );
    await t.tap(find.widgetWithText(FilledButton, 'Open signup'));
    await t.pumpAndSettle();
    expect(_sent(api), {'enabled': true});
    expect(_switch(t).value, isTrue);
  });

  testWidgets('a failed switch returns to the old position and shows the '
      'error', (t) async {
    await pumpAdmin(
      t,
      setup: (api) => _answerSwitch(
        api,
        (_) => FakeResponse.problem(500, 'INTERNAL_ERROR'),
      ),
    );
    await _tapSwitch(t);
    await t.tap(find.widgetWithText(FilledButton, 'Close signup'));
    await t.pumpAndSettle();
    expect(_switch(t).value, isTrue);
    expect(_switch(t).onChanged, isNotNull);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text('Something went wrong on our side. Please try again later.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed save that was applied shows the new position, with the '
      'error', (t) async {
    await _pumpWithSetting(
      t,
      enabled: true,
      answer: (_) => FakeResponse.networkError(),
    );
    await _tapSwitch(t);
    await t.tap(find.widgetWithText(FilledButton, 'Close signup'));
    await t.pumpAndSettle();
    expect(_switch(t).value, isFalse);
    expect(_switch(t).onChanged, isNotNull);
    expect(
      find.text("Can't reach the server. Check your connection."),
      findsOneWidget,
    );
  });

  testWidgets('a save answered after leaving and returning shows the new '
      'position', (t) async {
    final gate = Completer<FakeResponse>();
    await _pumpWithSetting(t, enabled: true, answer: (_) => gate.future);
    await _tapSwitch(t);
    await t.tap(find.widgetWithText(FilledButton, 'Close signup'));
    await t.pumpAndSettle();
    final router = appContainer(t).read(routerProvider);
    router.go('/admin/coaches');
    await t.pumpAndSettle();
    router.go('/admin');
    await t.pumpAndSettle();
    expect(_switch(t).value, isTrue);

    gate.complete(FakeResponse.json(200, {'enabled': false}));
    await t.pumpAndSettle();
    expect(_switch(t).value, isFalse);
  });

  testWidgets('the switch is disabled while the request runs', (t) async {
    final gate = Completer<FakeResponse>();
    final api = await _pumpWithSetting(
      t,
      enabled: true,
      answer: (_) => gate.future,
    );
    await _tapSwitch(t);
    await t.tap(find.widgetWithText(FilledButton, 'Close signup'));
    await t.pumpAndSettle();
    expect(_switch(t).onChanged, isNull);
    expect(_switch(t).value, isTrue);

    gate.complete(FakeResponse.json(200, {'enabled': false}));
    await t.pumpAndSettle();
    expect(_switch(t).onChanged, isNotNull);
    expect(_switch(t).value, isFalse);
    expect(api.count('PUT', _switchPath), 1);
  });

  group('two-factor reminder', () {
    final reminder = find.textContaining('Two-factor login is off.');
    void Function(FakeApi) state(FakeHandler handler) =>
        (api) => api.on('GET', '/admin/two-factor', handler);

    testWidgets('while it is off, links to the Security page', (t) async {
      await pumpAdmin(
        t,
        setup: state(
          (_) => FakeResponse.json(200, twoFactorJson(enabled: false)),
        ),
      );
      expect(reminder, findsOneWidget);
      await t.tap(find.text('Go to Security'));
      await t.pumpAndSettle();
      expect(currentLocation(t), '/admin/security');
    });

    testWidgets('not while it is on', (t) async {
      final api = await pumpAdmin(t);
      expect(api.count('GET', '/admin/two-factor'), 1);
      expect(reminder, findsNothing);
    });

    testWidgets('an error loading the state leaves the overview as it is', (
      t,
    ) async {
      await pumpAdmin(
        t,
        setup: state((_) => FakeResponse.problem(500, 'INTERNAL_ERROR')),
      );
      expect(reminder, findsNothing);
      expect(find.text('Retry'), findsNothing);
      expect(_count('Clients', 12), findsOneWidget);
    });

    testWidgets('the overview does not wait for the state', (t) async {
      final gate = Completer<FakeResponse>();
      await pumpAdmin(t, setup: state((_) => gate.future));
      expect(_count('Clients', 12), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(reminder, findsNothing);

      gate.complete(FakeResponse.json(200, twoFactorJson(enabled: false)));
      await t.pumpAndSettle();
      expect(reminder, findsOneWidget);
    });
  });

  testWidgets('Romanian', (t) async {
    await pumpAdmin(t, locale: 'ro');
    for (final text in [
      'Prezentare generală',
      'Coachi',
      'Clienți',
      'Noi în ultimele 7 zile',
      'Noi în ultimele 30 de zile',
      'Email neconfirmat',
      'Suspendate',
      'Înregistrarea coachilor',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
  });
}
