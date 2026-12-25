import 'dart:async';

import 'package:ana_fit_lab/core/avatars.dart';
import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/core/widgets/form_error_banner.dart';
import 'package:ana_fit_lab/features/account/account_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/avatar_finders.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';

/// The signed-in coach as the server answers, with [avatar] and names.
Map<String, dynamic> _user({String? avatar, String firstName = 'Ana'}) =>
    userJson(
      role: 'COACH',
      status: 'ACTIVE',
      avatar: avatar,
      firstName: firstName,
    );

/// The coach's profile, signed in with [avatar].
Future<FakeApi> _open(
  WidgetTester t, {
  String? avatar,
  Size? size,
  String locale = 'en',
}) => pumpCoach(
  t,
  location: '/coach/profile',
  size: size,
  locale: locale,
  setup: (api) => api.on(
    'POST',
    '/auth/refresh',
    (_) => FakeResponse.json(
      200,
      tokenJson(
        now: testNow,
        user: userJson(
          role: 'COACH',
          status: 'ACTIVE',
          avatar: avatar,
          locale: locale,
        ),
      ),
    ),
  ),
);

/// The bodies sent to [method] [path], without absent (null) fields.
List<Map<String, Object?>> _bodies(FakeApi api, String method, String path) => [
  for (final r in api.requests)
    if (r.method == method && r.path.endsWith(path))
      {
        for (final e in (r.data as Map<String, dynamic>).entries)
          if (e.value != null) e.key: e.value,
      },
];

Finder _inCard(Finder f) =>
    find.descendant(of: find.byType(AccountCard), matching: f);

Finder _inDialog(Finder f) =>
    find.descendant(of: find.byType(Dialog), matching: f);

/// The button of the avatar called [label].
Finder _button(String label) =>
    find.descendant(of: find.byTooltip(label), matching: find.byType(InkWell));

final _initialsButton = find.byKey(const ValueKey('avatar-initials'));

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _openDialog(WidgetTester t, String button) async {
  await t.tap(find.widgetWithText(OutlinedButton, button));
  await t.pumpAndSettle();
}

Future<void> _pick(WidgetTester t, String label) async {
  await t.ensureVisible(find.byTooltip(label));
  await t.tap(find.byTooltip(label));
  await t.pumpAndSettle();
}

Future<void> _save(WidgetTester t) async {
  await t.tap(_inDialog(find.byType(FilledButton)));
  await t.pumpAndSettle();
}

Future<void> _enterPasswords(
  WidgetTester t, {
  String current = 'old-password-1',
  String next = 'new-password-1',
  String? confirm,
}) async {
  await t.enterText(_field('Current password'), current);
  await t.enterText(_field('New password'), next);
  await t.enterText(_field('Confirm password'), confirm ?? next);
}

/// Whether a canvas call with [arguments] paints in [color].
bool _paintsIn(List<dynamic> arguments, Color color) => arguments
    .whereType<Paint>()
    .any((p) => p.color.toARGB32() == color.toARGB32());

void main() {
  testWidgets('shows the avatar, name and email', (t) async {
    await _open(t, avatar: 'coach-bear');
    expect(_inCard(avatarImage('coach-bear')), findsOneWidget);
    expect(_inCard(find.text('Ana Popescu')), findsOneWidget);
    expect(_inCard(find.text('ana@example.ro')), findsOneWidget);
  });

  testWidgets('picks an avatar', (t) async {
    final api = await _open(t, avatar: 'coach-bear');
    api.on(
      'PATCH',
      '/me',
      (_) => FakeResponse.json(200, _user(avatar: 'gym-gorilla')),
    );
    await _openDialog(t, 'Change avatar');
    for (final key in avatarKeys) {
      expect(_inDialog(avatarImage(key)), findsOneWidget, reason: key);
    }
    expect(avatarKeys, hasLength(24));
    final semantics = t.ensureSemantics();
    await t.ensureVisible(find.byTooltip('Coach bear'));
    expect(
      t.getSemantics(_button('Coach bear')),
      isSemantics(label: 'Coach bear', isButton: true, isSelected: true),
    );
    expect(
      t.getSemantics(_button('Gym gorilla')),
      isSemantics(
        label: 'Gym gorilla',
        isButton: true,
        isSelected: false,
        hasTapAction: true,
      ),
    );
    semantics.dispose();

    await _pick(t, 'Gym gorilla');
    expect(_bodies(api, 'PATCH', '/me'), [
      {'avatar': 'gym-gorilla'},
    ]);
    expect(find.byType(Dialog), findsNothing);
    expect(_inCard(avatarImage('gym-gorilla')), findsOneWidget);
  });

  testWidgets('the keyboard focus is easy to see in the picker', (t) async {
    await _open(t, avatar: 'coach-bear');
    await _openDialog(t, 'Change avatar');
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    final button = _button('Mini barbell');
    final ring = t.widget<InkWell>(button).focusColor!;
    expect(contrast(ring, AppTokens.surface2), greaterThanOrEqualTo(3));
    expect(ring, isNot(AppTokens.accent));

    final material = Material.of(t.element(button)) as RenderBox;
    expect(material, isNot(paints..something((_, a) => _paintsIn(a, ring))));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(material, paints..something((_, a) => _paintsIn(a, ring)));
  });

  testWidgets('picking the current avatar sends nothing', (t) async {
    final api = await _open(t, avatar: 'coach-bear');
    await _openDialog(t, 'Change avatar');
    await _pick(t, 'Coach bear');
    expect(find.byType(Dialog), findsNothing);
    expect(api.count('PATCH', '/me'), 0);
  });

  testWidgets('goes back to initials', (t) async {
    final api = await _open(t, avatar: 'coach-bear');
    api.on('PATCH', '/me', (_) => FakeResponse.json(200, _user()));
    await _openDialog(t, 'Change avatar');
    await t.tap(find.text('Use my initials'));
    await t.pumpAndSettle();
    expect(_bodies(api, 'PATCH', '/me'), [
      {'avatar': ''},
    ]);
    expect(_inCard(initialsOf('Ana Popescu', 'AP')), findsOneWidget);
  });

  for (final (avatar, description) in [
    (null, 'without an avatar'),
    ('from-a-newer-version', 'with an unknown one'),
  ]) {
    testWidgets('the initials are selected $description', (t) async {
      await _open(t, avatar: avatar);
      await _openDialog(t, 'Change avatar');
      final semantics = t.ensureSemantics();
      expect(
        t.getSemantics(_initialsButton),
        isSemantics(label: 'Use my initials', isButton: true, isSelected: true),
      );
      semantics.dispose();
      expect(
        find.descendant(
          of: _initialsButton,
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('the initials are not selected beside an avatar', (t) async {
    await _open(t, avatar: 'coach-bear');
    await _openDialog(t, 'Change avatar');
    final semantics = t.ensureSemantics();
    expect(
      t.getSemantics(_initialsButton),
      isSemantics(label: 'Use my initials', isSelected: false),
    );
    semantics.dispose();
    expect(_inDialog(find.byIcon(Icons.check)), findsNothing);
  });

  testWidgets('a failed avatar change keeps the picker open', (t) async {
    final api = await _open(t);
    api.on('PATCH', '/me', (_) => FakeResponse.networkError());
    await _openDialog(t, 'Change avatar');
    await _pick(t, 'Gym gorilla');
    expect(_inDialog(find.byType(FormErrorBanner)), findsOneWidget);
    expect(_inCard(initialsOf('Ana Popescu', 'AP')), findsOneWidget);
  });

  testWidgets('changes the name', (t) async {
    final api = await _open(t);
    api.on(
      'PATCH',
      '/me',
      (_) => FakeResponse.json(200, _user(firstName: 'Maria')),
    );
    await _openDialog(t, 'Change name');
    String text(String label) =>
        t.widget<TextFormField>(_field(label)).controller!.text;
    expect(text('First name'), 'Ana');
    expect(text('Last name'), 'Popescu');

    await t.enterText(_field('First name'), '   ');
    await _save(t);
    expect(find.text('Required'), findsOneWidget);
    expect(api.count('PATCH', '/me'), 0);

    await t.enterText(_field('First name'), '  Maria ');
    await _save(t);
    expect(_bodies(api, 'PATCH', '/me'), [
      {'firstName': 'Maria', 'lastName': 'Popescu'},
    ]);
    expect(find.byType(Dialog), findsNothing);
    expect(_inCard(find.text('Maria Popescu')), findsOneWidget);
    // The sidebar follows at once.
    expect(find.text('Maria Popescu'), findsNWidgets(2));
  });

  testWidgets('shows a name error from the server at its field', (t) async {
    final api = await _open(t);
    api.on(
      'PATCH',
      '/me',
      (_) => FakeResponse.problem(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'lastName', 'code': 'TOO_LONG'},
        ],
      ),
    );
    await _openDialog(t, 'Change name');
    await _save(t);
    expect(
      find.descendant(of: _field('Last name'), matching: find.text('Too long')),
      findsOneWidget,
    );
    expect(find.byType(FormErrorBanner), findsNothing);
  });

  testWidgets('changes the password', (t) async {
    final api = await _open(t);
    api.on('POST', '/me/password', (_) => FakeResponse.empty(204));
    await _openDialog(t, 'Change password');
    await _enterPasswords(t);
    await _save(t);
    expect(_bodies(api, 'POST', '/me/password'), [
      {
        'currentPassword': 'old-password-1',
        'newPassword': 'new-password-1',
        'refreshToken': 'refresh-1',
      },
    ]);
    expect(find.byType(Dialog), findsNothing);
    expect(
      find.text(
        "Password changed. You've been signed out on your other devices.",
      ),
      findsOneWidget,
    );
    expect(currentLocation(t), '/coach/profile');
  });

  testWidgets('checks the new password first', (t) async {
    final api = await _open(t);
    await _openDialog(t, 'Change password');
    await _enterPasswords(t, next: 'short');
    await _save(t);
    expect(find.byType(Dialog), findsOneWidget);
    await _enterPasswords(t, confirm: 'new-password-2');
    await _save(t);
    expect(find.text("Passwords don't match"), findsOneWidget);
    await _enterPasswords(t, current: '');
    await _save(t);
    expect(find.text('Required'), findsOneWidget);
    expect(api.count('POST', '/me/password'), 0);
  });

  testWidgets('keeps the dialog open on an error', (t) async {
    final api = await _open(t);
    var answer = FakeResponse.problem(400, 'INVALID_CURRENT_PASSWORD');
    api.on('POST', '/me/password', (_) => answer);
    await _openDialog(t, 'Change password');
    await _enterPasswords(t);
    await _save(t);
    expect(
      find.descendant(
        of: _field('Current password'),
        matching: find.text('The current password is incorrect.'),
      ),
      findsOneWidget,
    );
    expect(find.byType(FormErrorBanner), findsNothing);

    answer = FakeResponse.problem(429, 'RATE_LIMITED', retryAfterSeconds: 60);
    await _save(t);
    expect(_inDialog(find.byType(FormErrorBanner)), findsOneWidget);
    expect(find.text('The current password is incorrect.'), findsNothing);

    answer = FakeResponse.networkError();
    await _save(t);
    expect(_inDialog(find.byType(FormErrorBanner)), findsOneWidget);
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('sends once on a double tap', (t) async {
    final api = await _open(t);
    final answer = Completer<FakeResponse>();
    api.on('POST', '/me/password', (_) => answer.future);
    await _openDialog(t, 'Change password');
    await _enterPasswords(t);
    final button = _inDialog(find.byType(FilledButton));
    await t.tap(button);
    await t.tap(button, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 100));
    expect(api.count('POST', '/me/password'), 1);
    answer.complete(FakeResponse.empty(204));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  for (final size in [const Size(390, 844), const Size(320, 640)]) {
    for (final locale in ['en', 'ro']) {
      testWidgets('fits ${size.width.toInt()} px wide ($locale)', (t) async {
        await _open(t, size: size, locale: locale, avatar: 'coach-bear');
        expect(t.takeException(), isNull);
        final buttons = _inCard(find.byType(OutlinedButton));
        for (var i = 0; i < 3; i++) {
          await t.tap(buttons.at(i));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: 'dialog $i');
          await t.tap(_inDialog(find.byType(TextButton)).last);
          await t.pumpAndSettle();
        }
      });
    }
  }
}
