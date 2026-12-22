import 'package:ana_fit_lab/core/auth/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

final _bell = find.byKey(const ValueKey('notification-bell'));
final _badge = find.descendant(of: _bell, matching: find.byType(Badge));

Future<void> _pump(
  WidgetTester t, {
  String role = 'CLIENT',
  int unread = 0,
  Size? size,
}) async {
  final api = FakeApi();
  api.on(
    'GET',
    '/notifications/unread-count',
    (_) => FakeResponse.json(200, {'count': unread}),
  );
  final store = MemoryTokenStore();
  await store.write('r1', testNow.add(const Duration(days: 10)));
  api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(role: role),
      ),
    ),
  );
  await pumpApp(
    t,
    api: api,
    store: store,
    initialLocation: role == 'COACH' ? '/coach/dashboard' : '/home',
  );
  if (size != null) {
    t.view.physicalSize = size;
    await t.pumpAndSettle();
  }
}

void main() {
  for (final role in ['COACH', 'CLIENT']) {
    for (final (layout, size) in [
      ('wide', const Size(1280, 900)),
      ('narrow', const Size(400, 800)),
    ]) {
      testWidgets('$role $layout layout has one bell', (t) async {
        await _pump(t, role: role, size: size);

        expect(_bell, findsOneWidget);
        expect(
          find.ancestor(of: _bell, matching: find.byType(AppBar)),
          layout == 'narrow' ? findsOneWidget : findsNothing,
        );
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('no badge without unread notifications', (t) async {
    await _pump(t);

    expect(_bell, findsOneWidget);
    expect(_badge, findsNothing);
    expect(find.byTooltip('Notifications'), findsOneWidget);
  });

  testWidgets('shows the unread count, read out in full', (t) async {
    final semantics = t.ensureSemantics();
    await _pump(t, unread: 3);

    expect(
      find.descendant(of: _badge, matching: find.text('3')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('3 unread notifications')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('shows 99+ above 99', (t) async {
    await _pump(t, unread: 120);

    expect(
      find.descendant(of: _badge, matching: find.text('99+')),
      findsOneWidget,
    );
  });

  testWidgets('a coach lands on /coach/notifications', (t) async {
    await _pump(t, role: 'COACH');

    await t.tap(_bell);
    await t.pumpAndSettle();

    expect(currentLocation(t), '/coach/notifications');
  });

  testWidgets('a client lands on /notifications', (t) async {
    await _pump(t);

    await t.tap(_bell);
    await t.pumpAndSettle();

    expect(currentLocation(t), '/notifications');
  });
}
