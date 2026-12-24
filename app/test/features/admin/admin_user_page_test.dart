import 'dart:async';

import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:ana_fit_lab/features/admin/admin_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import 'admin_test_support.dart';

const _gone = 'This account no longer exists.';

Map<String, dynamic> _coach({String status = 'ACTIVE'}) => adminUserJson(
  status: status,
  emailVerifiedAt: status == 'PENDING' ? null : '2026-10-02T10:00:00Z',
);

/// Opens the account `u1`, which `GET` answers with [user] (read each time).
Future<FakeApi> _open(
  WidgetTester t,
  Map<String, dynamic> Function() user, {
  Size? size,
  void Function(FakeApi api)? setup,
}) => pumpAdmin(
  t,
  at: '/admin/users/u1',
  size: size,
  setup: (api) {
    api.on('GET', '/admin/users/u1', (_) => FakeResponse.json(200, user()));
    setup?.call(api);
  },
);

Finder _button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

/// The status badge, as opposed to the same word in the status filter.
Finder _badge(String label) => find.descendant(
  of: find.byType(AdminStatusBadge),
  matching: find.text(label),
);

bool _enabled(WidgetTester t, String label) =>
    t.widget<ButtonStyleButton>(_button(label)).onPressed != null;

Future<void> _confirm(WidgetTester t, String label) async {
  await t.tap(
    find.descendant(of: find.byType(AlertDialog), matching: find.text(label)),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('shows every account field of a coach', (t) async {
    await _open(t, _coach);
    for (final text in [
      'Maria Pavel',
      'maria@example.ro',
      'Coach',
      'Active',
      'Romanian',
      'Oct 1, 2026',
      'Oct 2, 2026',
      'Oct 10, 2026',
      '2',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(find.text('Current coach'), findsNothing);
    // The sidebar highlights the section of the account's role.
    expect(
      t.widget<Text>(find.text('Coaches').first).style?.fontWeight,
      FontWeight.w600,
    );
  });

  testWidgets('an unconfirmed, never active account', (t) async {
    await _open(
      t,
      () => adminUserJson(
        status: 'PENDING',
        locale: 'en',
        emailVerifiedAt: null,
        lastActiveAt: null,
      ),
    );
    expect(find.text('Not confirmed'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('PENDING offers Resend and Suspend; ACTIVE only Suspend; '
      'SUSPENDED only Reactivate', (t) async {
    var status = 'PENDING';
    await _open(t, () => _coach(status: status));
    final router = appContainer(t).read(routerProvider);

    Future<void> reload(String next) async {
      status = next;
      router.go('/admin');
      await t.pumpAndSettle();
      router.go('/admin/users/u1');
      await t.pumpAndSettle();
    }

    const resend = 'Resend confirmation email';
    expect(find.text(resend), findsOneWidget);
    expect(find.text('Suspend'), findsOneWidget);
    expect(find.text('Reactivate'), findsNothing);

    await reload('ACTIVE');
    expect(find.text(resend), findsNothing);
    expect(find.text('Suspend'), findsOneWidget);
    expect(find.text('Reactivate'), findsNothing);

    await reload('SUSPENDED');
    expect(find.text(resend), findsNothing);
    expect(find.text('Suspend'), findsNothing);
    expect(find.text('Reactivate'), findsOneWidget);
  });

  testWidgets('Suspend asks first; Cancel sends nothing; confirming shows '
      'Suspended and Reactivate', (t) async {
    final api = await _open(
      t,
      () => adminUserJson(role: 'CLIENT', clientCount: null),
      setup: (api) => api.on(
        'PUT',
        '/admin/users/u1/suspension',
        (_) => FakeResponse.json(
          200,
          adminUserJson(role: 'CLIENT', status: 'SUSPENDED', clientCount: null),
        ),
      ),
    );
    await t.tap(find.text('Suspend'));
    await t.pumpAndSettle();
    expect(find.text('Suspend Maria Pavel?'), findsOneWidget);
    expect(
      find.text(
        'They are signed out at once and cannot sign in until you reactivate '
        'the account. No data is deleted.',
      ),
      findsOneWidget,
    );
    await _confirm(t, 'Cancel');
    expect(api.count('PUT', '/admin/users/u1/suspension'), 0);
    expect(find.text('Active'), findsOneWidget);

    final gets = api.count('GET', '/admin/users/u1');
    await t.tap(find.text('Suspend'));
    await t.pumpAndSettle();
    await _confirm(t, 'Suspend');
    expect(api.count('PUT', '/admin/users/u1/suspension'), 1);
    expect(find.text('Suspended'), findsOneWidget);
    expect(find.text('Reactivate'), findsOneWidget);
    expect(find.text('Suspend'), findsNothing);
    // The returned account is used; nothing is loaded again.
    expect(api.count('GET', '/admin/users/u1'), gets);
  });

  testWidgets('an action answered after going back shows fresh data', (
    t,
  ) async {
    final gate = Completer<FakeResponse>();
    var status = 'ACTIVE';
    final api = await pumpAdmin(
      t,
      at: '/admin/coaches',
      setup: (api) {
        api.on(
          'GET',
          '/admin/users',
          (_) => FakeResponse.json(
            200,
            adminUserPageJson(items: [adminUserJson(status: status)]),
          ),
        );
        api.on(
          'GET',
          '/admin/users/u1',
          (_) => FakeResponse.json(200, adminUserJson()),
        );
        api.on('PUT', '/admin/users/u1/suspension', (_) => gate.future);
      },
    );
    await t.tap(find.text('Maria Pavel'));
    await t.pumpAndSettle();
    await t.tap(find.text('Suspend'));
    await t.pumpAndSettle();
    await _confirm(t, 'Suspend');

    // The list opens, and loads the old status, while the action still runs.
    await t.tap(find.widgetWithText(TextButton, 'Coaches'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/coaches');
    expect(_badge('Active'), findsOneWidget);
    final before = api.count('GET', '/admin/users');

    status = 'SUSPENDED';
    gate.complete(FakeResponse.json(200, adminUserJson(status: status)));
    await t.pumpAndSettle();
    expect(api.count('GET', '/admin/users'), before + 1);
    expect(_badge('Suspended'), findsOneWidget);
  });

  testWidgets('a failed action that was applied shows the new status, with '
      'the error', (t) async {
    var status = 'ACTIVE';
    await _open(
      t,
      () => _coach(status: status),
      setup: (api) => api.on('PUT', '/admin/users/u1/suspension', (_) {
        status = 'SUSPENDED';
        return FakeResponse.networkError();
      }),
    );
    await t.tap(find.text('Suspend'));
    await t.pumpAndSettle();
    await _confirm(t, 'Suspend');
    expect(find.text('Suspended'), findsOneWidget);
    expect(find.text('Reactivate'), findsOneWidget);
    expect(
      find.text("Can't reach the server. Check your connection."),
      findsOneWidget,
    );
  });

  for (final (outcome, reply) in [
    ('succeeds', FakeResponse.json(200, _coach(status: 'SUSPENDED'))),
    ('fails', FakeResponse.networkError()),
  ]) {
    testWidgets('leaving and returning while an action runs shows the real '
        'status once it $outcome', (t) async {
      final gate = Completer<FakeResponse>();
      var status = 'ACTIVE';
      await _open(
        t,
        () => _coach(status: status),
        setup: (api) =>
            api.on('PUT', '/admin/users/u1/suspension', (_) => gate.future),
      );
      await t.tap(find.text('Suspend'));
      await t.pumpAndSettle();
      await _confirm(t, 'Suspend');
      final router = appContainer(t).read(routerProvider);
      router.go('/admin');
      await t.pumpAndSettle();
      router.go('/admin/users/u1');
      await t.pumpAndSettle();
      expect(find.text('Active'), findsOneWidget);

      status = 'SUSPENDED';
      gate.complete(reply);
      await t.pumpAndSettle();
      expect(find.text('Suspended'), findsOneWidget);
      expect(find.text('Reactivate'), findsOneWidget);
    });
  }

  testWidgets('the suspend text for a coach says clients keep their plans', (
    t,
  ) async {
    await _open(t, _coach);
    await t.tap(find.text('Suspend'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'They are signed out at once and cannot sign in until you reactivate '
        'the account. Their clients keep their accounts, plans and history, '
        "but the coach's invitations stop working.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('Reactivate asks first and shows the returned status', (t) async {
    final api = await _open(
      t,
      () => _coach(status: 'SUSPENDED'),
      setup: (api) => api.on(
        'DELETE',
        '/admin/users/u1/suspension',
        (_) => FakeResponse.json(200, _coach(status: 'PENDING')),
      ),
    );
    await t.tap(find.text('Reactivate'));
    await t.pumpAndSettle();
    expect(find.text('Reactivate Maria Pavel?'), findsOneWidget);
    expect(find.text('They will be able to sign in again.'), findsOneWidget);
    await _confirm(t, 'Cancel');
    expect(api.count('DELETE', '/admin/users/u1/suspension'), 0);

    await t.tap(find.text('Reactivate'));
    await t.pumpAndSettle();
    await _confirm(t, 'Reactivate');
    expect(api.count('DELETE', '/admin/users/u1/suspension'), 1);
    expect(find.text('Email not confirmed'), findsWidgets);
    expect(find.text('Resend confirmation email'), findsOneWidget);
  });

  testWidgets('Resend shows a success message; 429 shows the rate-limit '
      'message', (t) async {
    var limited = false;
    final api = await _open(
      t,
      () => _coach(status: 'PENDING'),
      setup: (api) => api.on(
        'POST',
        '/admin/users/u1/verification-email',
        (_) => limited
            ? FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 120)
            : FakeResponse.empty(204),
      ),
    );
    final gets = api.count('GET', '/admin/users/u1');
    await t.tap(find.text('Resend confirmation email'));
    await t.pumpAndSettle();
    expect(find.text('Email sent'), findsOneWidget);
    expect(api.count('GET', '/admin/users/u1'), gets + 1);

    limited = true;
    await t.tap(find.text('Resend confirmation email'));
    await t.pumpAndSettle();
    expect(find.text('Too many attempts. Try again in 2 min.'), findsOneWidget);
    expect(api.count('GET', '/admin/users/u1'), gets + 2);
  });

  testWidgets('409 USER_NOT_PENDING shows the error and reloads to ACTIVE', (
    t,
  ) async {
    var status = 'PENDING';
    await _open(
      t,
      () => _coach(status: status),
      setup: (api) => api.on('POST', '/admin/users/u1/verification-email', (_) {
        status = 'ACTIVE';
        return FakeResponse.problem(409, 'USER_NOT_PENDING');
      }),
    );
    await t.tap(find.text('Resend confirmation email'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'This email address is already confirmed or the account is suspended.',
      ),
      findsOneWidget,
    );
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Resend confirmation email'), findsNothing);
  });

  testWidgets('404 on load or on an action shows "This account no longer '
      'exists." and a link back to the list', (t) async {
    var exists = false;
    FakeResponse missing() => FakeResponse.problem(404, 'USER_NOT_FOUND');
    await pumpAdmin(
      t,
      at: '/admin/users/u1',
      setup: (api) {
        api.on(
          'GET',
          '/admin/users/u1',
          (_) => exists
              ? FakeResponse.json(200, adminUserJson(role: 'CLIENT'))
              : missing(),
        );
        api.on('PUT', '/admin/users/u1/suspension', (_) {
          exists = false;
          return missing();
        });
        api.on(
          'GET',
          '/admin/users',
          (_) => FakeResponse.json(200, adminUserPageJson()),
        );
      },
    );
    expect(find.text(_gone), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Retry'), findsNothing);
    await t.tap(find.widgetWithText(TextButton, 'Coaches'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/coaches');

    exists = true;
    appContainer(t).read(routerProvider).go('/admin/users/u1');
    await t.pumpAndSettle();
    await t.tap(find.text('Suspend'));
    await t.pumpAndSettle();
    await _confirm(t, 'Suspend');
    expect(find.text(_gone), findsOneWidget);
    expect(find.text('Suspend'), findsNothing);
    // The role was known, so the link goes back to that list.
    await t.tap(find.widgetWithText(TextButton, 'Clients'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/clients');
  });

  testWidgets('another load error shows Retry', (t) async {
    var fail = true;
    await pumpAdmin(
      t,
      at: '/admin/users/u1',
      setup: (api) => api.on(
        'GET',
        '/admin/users/u1',
        (_) => fail
            ? FakeResponse.networkError()
            : FakeResponse.json(200, adminUserJson()),
      ),
    );
    expect(
      find.text("Can't reach the server. Check your connection."),
      findsOneWidget,
    );
    fail = false;
    await t.tap(find.widgetWithText(OutlinedButton, 'Retry'));
    await t.pumpAndSettle();
    expect(find.text('Maria Pavel'), findsOneWidget);
  });

  testWidgets('actions are disabled while one runs: two quick taps send one '
      'request', (t) async {
    final gate = Completer<FakeResponse>();
    final api = await _open(
      t,
      () => _coach(status: 'PENDING'),
      setup: (api) => api.on(
        'POST',
        '/admin/users/u1/verification-email',
        (_) => gate.future,
      ),
    );
    await t.tap(find.text('Resend confirmation email'));
    await t.tap(find.text('Resend confirmation email'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(_enabled(t, 'Resend confirmation email'), isFalse);
    expect(_enabled(t, 'Suspend'), isFalse);
    expect(api.count('POST', '/admin/users/u1/verification-email'), 1);

    gate.complete(FakeResponse.empty(204));
    await t.pumpAndSettle();
    expect(_enabled(t, 'Resend confirmation email'), isTrue);
    expect(_enabled(t, 'Suspend'), isTrue);
  });

  testWidgets('a client links to their current coach', (t) async {
    await _open(
      t,
      () => adminUserJson(
        firstName: 'Ana',
        role: 'CLIENT',
        clientCount: null,
        currentCoach: adminCurrentCoachJson(relationshipStatus: 'PAUSED'),
      ),
      setup: (api) => api.on(
        'GET',
        '/admin/users/k1',
        (_) => FakeResponse.json(
          200,
          adminUserJson(id: 'k1', firstName: 'Ion', lastName: 'Marin'),
        ),
      ),
    );
    expect(find.text('Current coach'), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, 'Ion Marin'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/users/k1');
    // The new account replaces the old one.
    expect(find.text('Ion Marin'), findsOneWidget);
    expect(find.text('Ana Pavel'), findsNothing);
    expect(find.text('Current coach'), findsNothing);
  });

  testWidgets('a client without a coach shows "No coach"', (t) async {
    await _open(t, () => adminUserJson(role: 'CLIENT', clientCount: null));
    expect(find.text('No coach'), findsOneWidget);
  });

  testWidgets('360 px wide: no overflow', (t) async {
    final name = 'N' * 60;
    final email = '${'e' * 49}@example.ro';
    await _open(
      t,
      () => adminUserJson(
        firstName: name,
        email: email,
        role: 'CLIENT',
        status: 'PENDING',
        clientCount: null,
        currentCoach: adminCurrentCoachJson(
          firstName: name,
          relationshipStatus: 'PAUSED',
        ),
      ),
      size: const Size(360, 800),
    );
    expect(find.text(email), findsOneWidget);
    expect(t.takeException(), isNull);
    // The actions sit below the fold.
    await t.scrollUntilVisible(find.text('Suspend'), 200);
    expect(find.text('Resend confirmation email'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
