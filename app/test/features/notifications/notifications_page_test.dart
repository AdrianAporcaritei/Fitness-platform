import 'package:ana_fit_lab/features/notifications/notifications_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

/// Row [i] (0 is the newest), a weekly review posted [i] + 1 minutes ago.
Map<String, Object?> _row(int i, {bool read = true, bool available = true}) =>
    notificationJson(
      id: 'n$i',
      type: 'WEEKLY_REVIEW_POSTED',
      payload: {'reviewId': 'r1', 'weekStart': '2026-10-05'},
      createdAt: testNow.subtract(Duration(minutes: i + 1)).toIso8601String(),
      readAt: read ? '2026-10-11T11:00:00Z' : null,
      available: available,
    );

/// Serves [rows] and applies the read requests to them.
void _serve(FakeApi api, List<Map<String, Object?>> rows) {
  int unread() => rows.where((r) => r['readAt'] == null).length;
  api.on(
    'GET',
    '/notifications',
    (r) => FakeResponse.json(
      200,
      notificationPageJson(
        rows,
        page: r.queryParameters['page'] as int,
        size: r.queryParameters['size'] as int,
      ),
    ),
  );
  api.on(
    'GET',
    '/notifications/unread-count',
    (_) => FakeResponse.json(200, {'count': unread()}),
  );
  for (final row in rows) {
    api.on('POST', '/notifications/${row['id']}/read', (_) {
      row['readAt'] = '2026-10-11T12:00:00Z';
      return FakeResponse.json(204, null);
    });
  }
  api.on('POST', '/notifications/read-all', (_) {
    for (final row in rows) {
      row['readAt'] = '2026-10-11T12:00:00Z';
    }
    return FakeResponse.json(204, null);
  });
}

Future<FakeApi> _pump(WidgetTester t, List<Map<String, Object?>> rows) =>
    pumpClientApp(
      t,
      location: '/notifications',
      setup: (api) => _serve(api, rows),
    );

Finder _tile(String id) => find.byKey(ValueKey('notification-$id'));
Finder _dot(String id) => find.byKey(ValueKey('notification-dot-$id'));
final _page = find.byType(NotificationsPage);
final _bellBadge = find.descendant(
  of: find.byKey(const ValueKey('notification-bell')),
  matching: find.byType(Badge),
);

FontWeight? _titleWeight(WidgetTester t, String id) => t
    .widget<Text>(
      find.descendant(
        of: _tile(id),
        matching: find.textContaining('wrote your review'),
      ),
    )
    .style
    ?.fontWeight;

TextButton _markAll(WidgetTester t) =>
    t.widget<TextButton>(find.widgetWithText(TextButton, 'Mark all as read'));

void main() {
  testWidgets('lists the rows newest first', (t) async {
    await _pump(t, [_row(0), _row(1)]);

    expect(
      find.descendant(of: _page, matching: find.text('Notifications')),
      findsOneWidget,
    );
    expect(
      t.getTopLeft(_tile('n0')).dy,
      lessThan(t.getTopLeft(_tile('n1')).dy),
    );
    expect(find.text('1 min ago'), findsOneWidget);
    expect(find.text('2 min ago'), findsOneWidget);
    expect(find.byIcon(Icons.rate_review_outlined), findsNWidgets(2));
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('an unread row is bold with a dot', (t) async {
    await _pump(t, [_row(0, read: false), _row(1)]);

    expect(_titleWeight(t, 'n0'), FontWeight.w700);
    expect(_titleWeight(t, 'n1'), isNot(FontWeight.w700));
    expect(_dot('n0'), findsOneWidget);
    expect(_dot('n1'), findsNothing);
  });

  testWidgets('Load more appends the next page', (t) async {
    await _pump(t, [for (var i = 0; i < 25; i++) _row(i)]);
    final list = find.descendant(of: _page, matching: find.byType(Scrollable));
    await t.scrollUntilVisible(find.text('Load more'), 300, scrollable: list);

    await t.tap(find.text('Load more'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(_tile('n24'), 300, scrollable: list);

    expect(_tile('n24'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('a failed Load more keeps the rows and can be retried', (
    t,
  ) async {
    final api = await _pump(t, [for (var i = 0; i < 25; i++) _row(i)]);
    api.on('GET', '/notifications', (_) => FakeResponse.networkError());
    final list = find.descendant(of: _page, matching: find.byType(Scrollable));
    await t.scrollUntilVisible(find.text('Load more'), 300, scrollable: list);

    await t.tap(find.text('Load more'));
    await t.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Load more'), findsOneWidget);
  });

  testWidgets('empty state', (t) async {
    await _pump(t, []);

    expect(find.text('No notifications yet'), findsOneWidget);
    expect(_markAll(t).onPressed, isNull);
  });

  testWidgets('a failed load can be retried', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/notifications',
      setup: (api) =>
          api.on('GET', '/notifications', (_) => FakeResponse.networkError()),
    );
    expect(find.textContaining("Can't reach the server"), findsOneWidget);

    _serve(api, [_row(0)]);
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();

    expect(_tile('n0'), findsOneWidget);
  });

  testWidgets('Mark all as read clears the dots and the badge', (t) async {
    await _pump(t, [_row(0, read: false), _row(1, read: false)]);
    expect(_bellBadge, findsOneWidget);

    await t.tap(find.text('Mark all as read'));
    await t.pumpAndSettle();

    expect(_dot('n0'), findsNothing);
    expect(_dot('n1'), findsNothing);
    expect(_bellBadge, findsNothing);
    expect(_markAll(t).onPressed, isNull);
  });

  testWidgets('Mark all as read covers unread rows that are not loaded', (
    t,
  ) async {
    var count = 3;
    final api = await pumpClientApp(
      t,
      location: '/notifications',
      setup: (api) {
        _serve(api, [_row(0)]);
        api.on(
          'GET',
          '/notifications/unread-count',
          (_) => FakeResponse.json(200, {'count': count}),
        );
        api.on('POST', '/notifications/read-all', (_) {
          count = 0;
          return FakeResponse.json(204, null);
        });
      },
    );
    expect(_markAll(t).onPressed, isNotNull);

    await t.tap(find.text('Mark all as read'));
    await t.pumpAndSettle();

    expect(api.count('POST', '/notifications/read-all'), 1);
    expect(_markAll(t).onPressed, isNull);
  });

  testWidgets('Mark all as read is disabled when nothing is unread', (t) async {
    await _pump(t, [_row(0)]);

    expect(_markAll(t).onPressed, isNull);
  });

  testWidgets('tapping a row marks it read and opens its target', (t) async {
    final api = await _pump(t, [_row(0, read: false)]);

    await t.tap(_tile('n0'));
    await t.pumpAndSettle();

    expect(currentLocation(t), '/reviews');
    expect(api.count('POST', '/notifications/n0/read'), 1);
    expect(_bellBadge, findsNothing);
  });

  testWidgets('tapping a read row does not mark it again', (t) async {
    final api = await _pump(t, [_row(0)]);

    await t.tap(_tile('n0'));
    await t.pumpAndSettle();

    expect(currentLocation(t), '/reviews');
    expect(api.count('POST', '/notifications/n0/read'), 0);
  });

  testWidgets('an unavailable row says so and stays', (t) async {
    await _pump(t, [_row(0, available: false)]);
    const message = 'This item is no longer available';
    expect(find.text(message), findsOneWidget);

    await t.tap(_tile('n0'));
    await t.pumpAndSettle();

    expect(currentLocation(t), '/notifications');
    expect(
      find.descendant(of: find.byType(SnackBar), matching: find.text(message)),
      findsOneWidget,
    );
  });
}
