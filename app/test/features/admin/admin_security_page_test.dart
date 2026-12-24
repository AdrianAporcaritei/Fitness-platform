import 'dart:async';
import 'dart:convert';

import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:ana_fit_lab/core/widgets/qr_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import 'admin_test_support.dart';

const _state = '/admin/two-factor';
const _setup = '$_state/setup';
const _confirm = '$_state/confirm';
const _newCodes = '$_state/backup-codes';
const _disable = '$_state/disable';

const _key = 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP';
const _keyShown = 'JBSW Y3DP EHPK 3PXP JBSW Y3DP EHPK 3PXP';
const _uri = 'otpauth://totp/Ana%20Fit%20Lab:ana%40example.ro?secret=$_key';
final _codes = [for (var i = 0; i < 10; i++) 'ABCD$i-EFGH$i'];

const _wrongCode = 'The code is wrong or was already used.';
const _wrongPassword = 'The current password is incorrect.';
const _network = "Can't reach the server. Check your connection.";
const _codesNotShown =
    'Two-factor login is on, but this window did not get your backup codes. '
    'Close it and choose “New backup codes”.';

/// A server that keeps the two-factor state.
class _Server {
  _Server({this.enabled = false, this.codesLeft = 10});

  bool enabled;
  int codesLeft;

  /// Replace the usual answers; the state does not change by itself then.
  final Map<String, FakeHandler> answers = {};

  /// Loading the state fails.
  bool stateDown = false;

  void register(FakeApi api) {
    void on(String path, FakeHandler handler) =>
        api.on('POST', path, (r) => (answers[path] ?? handler)(r));
    api.on(
      'GET',
      _state,
      (_) => stateDown
          ? FakeResponse.networkError()
          : FakeResponse.json(
              200,
              twoFactorJson(enabled: enabled, backupCodesLeft: codesLeft),
            ),
    );
    on(
      _setup,
      (_) => FakeResponse.json(200, {'secret': _key, 'otpauthUri': _uri}),
    );
    on(_confirm, (_) {
      enabled = true;
      codesLeft = 10;
      return FakeResponse.json(200, {'backupCodes': _codes});
    });
    on(_newCodes, (_) {
      codesLeft = 10;
      return FakeResponse.json(200, {'backupCodes': _codes});
    });
    on(_disable, (_) {
      enabled = false;
      return FakeResponse.empty(204);
    });
  }
}

Future<FakeApi> _open(
  WidgetTester t,
  _Server server, {
  Size? size,
  String locale = 'en',
  void Function(FakeApi api)? setup,
}) => pumpAdmin(
  t,
  at: '/admin/security',
  size: size,
  locale: locale,
  setup: (api) {
    server.register(api);
    setup?.call(api);
  },
);

final _dialog = find.byType(Dialog);
Finder _filled(String label) => find.widgetWithText(FilledButton, label);
Finder _outlined(String label) => find.widgetWithText(OutlinedButton, label);
Finder _inDialog(Finder finder) =>
    find.descendant(of: _dialog, matching: finder);

bool _enabled(WidgetTester t, String label) =>
    t.widget<FilledButton>(_inDialog(_filled(label))).onPressed != null;

Object? _sent(FakeApi api, String path) => jsonDecode(
  jsonEncode(api.requests.lastWhere((r) => r.uri.path.endsWith(path)).data),
);

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> _enterPassword(WidgetTester t, [String password = 'pw']) async {
  await _tap(t, _filled('Turn on'));
  await t.enterText(_inDialog(find.byType(TextFormField)), password);
  await t.pump();
  await _tap(t, _filled('Continue'));
}

/// Up to the step asking for the first code.
Future<void> _toCode(WidgetTester t) async {
  await _enterPassword(t);
  await _tap(t, _filled('Continue'));
}

Future<void> _typeCode(WidgetTester t, [String code = '123456']) async {
  await t.enterText(_inDialog(find.byType(TextFormField)).last, code);
  await t.pump();
}

Future<void> _sendFirstCode(WidgetTester t, [String code = '123456']) async {
  await _typeCode(t, code);
  await _tap(t, _inDialog(_filled('Turn on')));
}

/// Opens New backup codes or Turn off and fills it in.
Future<void> _fillAction(
  WidgetTester t,
  String button, {
  String code = '123456',
}) async {
  await _tap(t, _outlined(button));
  await t.enterText(_inDialog(find.byType(TextFormField)).first, 'pw');
  await _typeCode(t, code);
}

/// Tries Escape, Back, a click outside and leaving for another page.
Future<void> _tryToClose(WidgetTester t) async {
  Future<void> frames() async {
    // Two frames: the first only starts an exit animation.
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }

  await t.sendKeyEvent(LogicalKeyboardKey.escape);
  await frames();
  await t.binding.handlePopRoute();
  await frames();
  await t.tapAt(const Offset(2, 2));
  await frames();
  // What the browser's Back button does.
  appContainer(t).read(routerProvider).go('/admin');
  await frames();
}

List<String> _mockClipboard(WidgetTester t) {
  final copied = <String>[];
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return copied;
}

void main() {
  group('page', () {
    testWidgets('off: only Turn on', (t) async {
      await _open(t, _Server());
      expect(find.text('Two-factor login'), findsOneWidget);
      expect(find.text('Off'), findsOneWidget);
      expect(_filled('Turn on'), findsOneWidget);
      expect(_outlined('New backup codes'), findsNothing);
      expect(_outlined('Turn off'), findsNothing);
      expect(find.textContaining('backup codes left'), findsNothing);
    });

    testWidgets('on: codes left, New backup codes and Turn off', (t) async {
      await _open(t, _Server(enabled: true, codesLeft: 4));
      expect(find.text('On'), findsOneWidget);
      expect(find.text('4 backup codes left'), findsOneWidget);
      expect(find.textContaining('Create new backup codes'), findsNothing);
      expect(_outlined('New backup codes'), findsOneWidget);
      expect(_outlined('Turn off'), findsOneWidget);
      expect(_filled('Turn on'), findsNothing);
    });

    for (final (left, text) in [
      (3, '3 backup codes left'),
      (1, '1 backup code left'),
      (0, 'No backup codes left'),
    ]) {
      testWidgets('$left codes left: a warning', (t) async {
        await _open(t, _Server(enabled: true, codesLeft: left));
        expect(find.text(text), findsOneWidget);
        expect(find.textContaining('Create new backup codes'), findsOneWidget);
      });
    }

    testWidgets('an error shows Retry, which reloads', (t) async {
      final server = _Server()..stateDown = true;
      await _open(t, server);
      expect(find.text(_network), findsOneWidget);
      expect(_filled('Turn on'), findsNothing);
      server.stateDown = false;
      await _tap(t, find.text('Retry'));
      expect(_filled('Turn on'), findsOneWidget);
    });
  });

  group('turning on', () {
    testWidgets('password, QR code and key, first code, backup codes', (
      t,
    ) async {
      final api = await _open(t, _Server());
      await _tap(t, _filled('Turn on'));
      expect(_enabled(t, 'Continue'), isFalse);
      await t.enterText(_inDialog(find.byType(TextFormField)), ' my pass ');
      await t.pump();
      await _tap(t, _filled('Continue'));
      expect(_sent(api, _setup), {'password': ' my pass '});

      expect(t.widget<QrCode>(find.byType(QrCode)).data, _uri);
      expect(find.text(_keyShown), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      await _tap(t, _filled('Continue'));

      expect(find.byType(QrCode), findsNothing);
      await _typeCode(t, '12345');
      expect(_enabled(t, 'Turn on'), isFalse);
      await _sendFirstCode(t, ' 012 345 ');
      expect(_sent(api, _confirm), {
        'code': '012345',
        'refreshToken': 'refresh-1',
      });

      for (final code in _codes) {
        expect(find.text(code), findsOneWidget);
      }
      expect(_enabled(t, 'Close'), isFalse);
      await _tap(t, find.text('I saved these codes'));
      await _tap(t, _filled('Close'));
      expect(_dialog, findsNothing);
      expect(find.text('On'), findsOneWidget);
      expect(find.text('10 backup codes left'), findsOneWidget);
      expect(currentLocation(t), '/admin/security');
    });

    testWidgets('Copy puts the bare key and the codes on the clipboard', (
      t,
    ) async {
      final copied = _mockClipboard(t);
      await _open(t, _Server());
      await _enterPassword(t);
      await t.ensureVisible(find.text('Copy key'));
      await t.tap(find.text('Copy key'));
      await t.pump();
      expect(copied, [_key]);
      expect(find.text('Copied'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      expect(find.text('Copy key'), findsOneWidget);

      await _tap(t, _filled('Continue'));
      await _sendFirstCode(t);
      await t.ensureVisible(find.text('Copy codes'));
      await t.tap(find.text('Copy codes'));
      await t.pump();
      expect(copied.last, _codes.join('\n'));
      expect(find.text('Copied'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets('a wrong password stays in the first step', (t) async {
      final server = _Server();
      server.answers[_setup] = (_) =>
          FakeResponse.problem(400, 'INVALID_CURRENT_PASSWORD');
      final api = await _open(t, server);
      await _enterPassword(t);
      expect(find.text(_wrongPassword), findsOneWidget);
      expect(find.byType(QrCode), findsNothing);
      expect(_enabled(t, 'Continue'), isTrue);

      server.answers.clear();
      await _tap(t, _filled('Continue'));
      expect(find.byType(QrCode), findsOneWidget);
      expect(api.count('POST', _setup), 2);
    });

    testWidgets('a wrong code stays in its step and reloads the state', (
      t,
    ) async {
      final server = _Server();
      server.answers[_confirm] = (_) =>
          FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE');
      final api = await _open(t, server);
      await _toCode(t);
      final loads = api.count('GET', _state);
      await _sendFirstCode(t);
      expect(find.text(_wrongCode), findsOneWidget);
      expect(_inDialog(find.text('123456')), findsOneWidget);
      expect(api.count('GET', _state), loads + 1);

      server.answers.clear();
      await _sendFirstCode(t, '654321');
      expect(find.text(_codes.first), findsOneWidget);
    });

    testWidgets('Back from the code shows the same QR code again', (t) async {
      final api = await _open(t, _Server());
      await _toCode(t);
      await _tap(t, find.text('Back'));
      expect(find.byType(QrCode), findsOneWidget);
      expect(api.count('POST', _setup), 1);
    });

    testWidgets('closing before the first code changes nothing', (t) async {
      final api = await _open(t, _Server());
      await _enterPassword(t);
      await _tap(t, find.text('Cancel'));
      expect(_dialog, findsNothing);
      expect(find.text('Off'), findsOneWidget);

      await _toCode(t);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(_dialog, findsNothing);
      expect(find.text('Off'), findsOneWidget);
      expect(api.count('POST', _confirm), 0);
    });

    testWidgets('cannot be closed while the code is being checked', (t) async {
      final gate = Completer<FakeResponse>();
      final server = _Server();
      server.answers[_confirm] = (_) => gate.future;
      final api = await _open(t, server);
      await _toCode(t);
      await _typeCode(t);
      await t.tap(_inDialog(_filled('Turn on')));
      await t.pump();
      await _tryToClose(t);
      expect(_dialog, findsOneWidget);
      expect(api.count('POST', _confirm), 1);

      server.enabled = true;
      gate.complete(FakeResponse.json(200, {'backupCodes': _codes}));
      await t.pumpAndSettle();
      expect(find.text(_codes.last), findsOneWidget);
    });

    testWidgets('the backup codes close only with the checkbox and Close', (
      t,
    ) async {
      await _open(t, _Server());
      await _toCode(t);
      await _sendFirstCode(t);
      await _tryToClose(t);
      expect(find.text(_codes.first), findsOneWidget);
      await _tap(t, find.text('I saved these codes'));
      await _tryToClose(t);
      expect(find.text(_codes.first), findsOneWidget);
      await _tap(t, _filled('Close'));
      expect(_dialog, findsNothing);
    });

    testWidgets('a lost answer that turned it on asks for new backup codes', (
      t,
    ) async {
      final server = _Server();
      server.answers[_confirm] = (_) {
        server.enabled = true;
        return FakeResponse.networkError();
      };
      await _open(t, server);
      await _toCode(t);
      await _sendFirstCode(t);
      expect(find.text(_codesNotShown), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
      await _tap(t, _filled('Close'));
      expect(find.text('On'), findsOneWidget);
      expect(_outlined('New backup codes'), findsOneWidget);
    });

    testWidgets('the same, when the state could not be loaded either: found '
        'out on the next try', (t) async {
      final server = _Server();
      server.answers[_confirm] = (_) {
        server
          ..enabled = true
          ..stateDown = true;
        return FakeResponse.networkError();
      };
      await _open(t, server);
      await _toCode(t);
      await _sendFirstCode(t);
      expect(_inDialog(find.text(_network)), findsOneWidget);
      expect(_enabled(t, 'Turn on'), isTrue);

      server.answers[_confirm] = (_) =>
          FakeResponse.problem(409, 'TWO_FACTOR_ALREADY_ON');
      await _sendFirstCode(t);
      expect(find.text(_codesNotShown), findsOneWidget);
      expect(find.text('Two-factor login is already on.'), findsOneWidget);
    });

    testWidgets('a lost request that changed nothing can be sent again', (
      t,
    ) async {
      final server = _Server();
      server.answers[_confirm] = (_) => FakeResponse.networkError();
      await _open(t, server);
      await _toCode(t);
      await _sendFirstCode(t);
      expect(find.text(_network), findsOneWidget);
      server.answers.clear();
      await _sendFirstCode(t);
      expect(find.text(_codes.first), findsOneWidget);
    });

    testWidgets('already on: says so and shows it', (t) async {
      final server = _Server();
      server.answers[_setup] = (_) {
        server.enabled = true;
        return FakeResponse.problem(409, 'TWO_FACTOR_ALREADY_ON');
      };
      await _open(t, server);
      await _enterPassword(t);
      expect(find.text('Two-factor login is already on.'), findsOneWidget);
      expect(find.text(_codesNotShown), findsNothing);
      await _tap(t, _filled('Close'));
      expect(find.text('On'), findsOneWidget);
    });

    testWidgets('a setup that is gone has to start again', (t) async {
      final server = _Server();
      server.answers[_confirm] = (_) =>
          FakeResponse.problem(409, 'TWO_FACTOR_NOT_STARTED');
      await _open(t, server);
      await _toCode(t);
      await _sendFirstCode(t);
      expect(
        find.text('Start turning on two-factor login again.'),
        findsOneWidget,
      );
      await _tap(t, _filled('Close'));
      expect(_filled('Turn on'), findsOneWidget);
    });

    testWidgets('an access token about to expire is renewed first, and the new '
        'refresh token is sent', (t) async {
      final api = await _open(t, _Server());
      await _toCode(t);
      final user = userJson(role: 'ADMIN', status: 'ACTIVE');
      await appContainer(t)
          .read(authControllerProvider.notifier)
          .applySession(
            TokenResponse.fromJson(
              tokenJson(
                now: testNow,
                refresh: 'expiring',
                accessValidFor: const Duration(seconds: 30),
                user: user,
              ),
            ),
          );
      final renewed = <Object?>[];
      api.on('POST', '/auth/refresh', (r) {
        renewed.add((_sent(api, '/auth/refresh')! as Map)['refreshToken']);
        return FakeResponse.json(
          200,
          tokenJson(
            now: testNow,
            access: 'access-2',
            refresh: 'renewed',
            user: user,
          ),
        );
      });
      await _sendFirstCode(t);
      expect(renewed, ['expiring']);
      expect(_sent(api, _confirm), {
        'code': '123456',
        'refreshToken': 'renewed',
      });
      expect(find.text(_codes.first), findsOneWidget);
      expect(currentLocation(t), '/admin/security');
    });
  });

  testWidgets('a session that ended meanwhile leaves for sign-in, without the '
      'dialog', (t) async {
    final server = _Server();
    server.answers[_confirm] = (_) => FakeResponse.problem(401, 'UNAUTHORIZED');
    final api = await _open(t, server);
    await _toCode(t);
    api.on(
      'POST',
      '/auth/refresh',
      (_) => FakeResponse.problem(401, 'INVALID_REFRESH_TOKEN'),
    );
    await _sendFirstCode(t);
    expect(currentLocation(t), startsWith('/login'));
    expect(_dialog, findsNothing);
  });

  group('new backup codes', () {
    testWidgets('needs password and code, then shows the codes', (t) async {
      final api = await _open(t, _Server(enabled: true, codesLeft: 2));
      await _tap(t, _outlined('New backup codes'));
      expect(_enabled(t, 'Create codes'), isFalse);
      await t.enterText(_inDialog(find.byType(TextFormField)).first, 'pw');
      await t.pump();
      expect(_enabled(t, 'Create codes'), isFalse);
      expect(find.textContaining('wait for a new code'), findsOneWidget);
      await _typeCode(t, '012 345');
      await _tap(t, _filled('Create codes'));
      expect(_sent(api, _newCodes), {'password': 'pw', 'code': '012345'});

      expect(find.text(_codes.first), findsOneWidget);
      await _tryToClose(t);
      expect(find.text(_codes.first), findsOneWidget);
      await _tap(t, find.text('I saved these codes'));
      await _tap(t, _filled('Close'));
      appContainer(t).read(routerProvider).go('/admin/security');
      await t.pumpAndSettle();
      expect(find.text('10 backup codes left'), findsOneWidget);
    });

    testWidgets('a lost answer warns that the old codes may be gone', (
      t,
    ) async {
      final server = _Server(enabled: true, codesLeft: 2);
      server.answers[_newCodes] = (_) => FakeResponse.networkError();
      final api = await _open(t, server);
      final loads = api.count('GET', _state);
      await _fillAction(t, 'New backup codes');
      await _tap(t, _filled('Create codes'));
      expect(find.text(_network), findsOneWidget);
      expect(find.textContaining('Create them again.'), findsOneWidget);
      expect(api.count('GET', _state), loads + 1);

      // The next try may fail for another reason: the warning still holds.
      server.answers[_newCodes] = (_) =>
          FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE');
      await _tap(t, _filled('Create codes'));
      expect(find.text(_wrongCode), findsOneWidget);
      expect(find.textContaining('Create them again.'), findsOneWidget);
    });
  });

  group('turning off', () {
    testWidgets('needs password and code; a backup code works too', (t) async {
      final api = await _open(t, _Server(enabled: true));
      await _tap(t, _outlined('Turn off'));
      await t.enterText(_inDialog(find.byType(TextFormField)).first, 'pw');
      await _tap(t, find.text('Use a backup code'));
      await _typeCode(t, ' abcd0-efgh0 ');
      await _tap(t, _inDialog(_filled('Turn off')));
      expect(_sent(api, _disable), {'password': 'pw', 'code': 'abcd0-efgh0'});
      expect(_dialog, findsNothing);
      expect(find.text('Off'), findsOneWidget);
      expect(_filled('Turn on'), findsOneWidget);
    });

    testWidgets('Cancel sends nothing', (t) async {
      final api = await _open(t, _Server(enabled: true));
      await _fillAction(t, 'Turn off');
      await _tap(t, find.text('Cancel'));
      expect(_dialog, findsNothing);
      expect(api.count('POST', _disable), 0);
    });

    testWidgets('a wrong password and a wrong code stay in the dialog', (
      t,
    ) async {
      final server = _Server(enabled: true);
      server.answers[_disable] = (_) =>
          FakeResponse.problem(400, 'INVALID_CURRENT_PASSWORD');
      await _open(t, server);
      await _fillAction(t, 'Turn off');
      await _tap(t, _inDialog(_filled('Turn off')));
      expect(find.text(_wrongPassword), findsOneWidget);

      server.answers[_disable] = (_) =>
          FakeResponse.problem(400, 'INVALID_TWO_FACTOR_CODE');
      await _tap(t, _inDialog(_filled('Turn off')));
      expect(find.text(_wrongPassword), findsNothing);
      expect(find.text(_wrongCode), findsOneWidget);
      expect(_enabled(t, 'Turn off'), isTrue);
    });

    testWidgets('a lost answer that turned it off says that it is off', (
      t,
    ) async {
      final server = _Server(enabled: true);
      server.answers[_disable] = (_) {
        server.enabled = false;
        return FakeResponse.networkError();
      };
      await _open(t, server);
      await _fillAction(t, 'Turn off');
      await _tap(t, _inDialog(_filled('Turn off')));
      expect(find.text('Two-factor login is off.'), findsOneWidget);
      await _tap(t, _filled('Close'));
      expect(_filled('Turn on'), findsOneWidget);
    });

    testWidgets('already off: says so and shows it', (t) async {
      final server = _Server(enabled: true);
      server.answers[_disable] = (_) {
        server.enabled = false;
        return FakeResponse.problem(409, 'TWO_FACTOR_OFF');
      };
      await _open(t, server);
      await _fillAction(t, 'Turn off');
      await _tap(t, _inDialog(_filled('Turn off')));
      expect(find.text('Two-factor login is off.'), findsOneWidget);
      await _tap(t, _filled('Close'));
      expect(find.text('Off'), findsOneWidget);
    });

    testWidgets('a double tap sends one request, and it cannot be closed '
        'meanwhile', (t) async {
      final gate = Completer<FakeResponse>();
      final server = _Server(enabled: true);
      server.answers[_disable] = (_) => gate.future;
      final api = await _open(t, server);
      await _fillAction(t, 'Turn off');
      final button = _inDialog(_filled('Turn off'));
      await t.ensureVisible(button);
      await t.pumpAndSettle();
      await t.tap(button);
      await t.tap(button);
      await t.pump();
      await _tryToClose(t);
      expect(_dialog, findsOneWidget);
      server.enabled = false;
      gate.complete(FakeResponse.empty(204));
      await t.pumpAndSettle();
      expect(_dialog, findsNothing);
      expect(api.count('POST', _disable), 1);
    });
  });

  for (final locale in ['en', 'ro']) {
    testWidgets('every step fits a phone ($locale)', (t) async {
      final ro = locale == 'ro';
      final next = ro ? 'Continuă' : 'Continue';
      final on = ro ? 'Pornește' : 'Turn on';
      await _open(t, _Server(), locale: locale, size: const Size(360, 640));
      await _tap(t, _filled(on));
      await t.enterText(_inDialog(find.byType(TextFormField)), 'pw');
      await t.pump();
      await _tap(t, _filled(next));
      expect(find.byType(QrCode), findsOneWidget);
      await _tap(t, _filled(next));
      await _typeCode(t);
      await _tap(t, _inDialog(_filled(on)));
      expect(find.text(_codes.last), findsOneWidget);
      await _tap(t, find.byType(CheckboxListTile));
      await _tap(t, _filled(ro ? 'Închide' : 'Close'));
      expect(
        find.text(
          ro ? 'Au mai rămas 10 coduri de rezervă' : '10 backup codes left',
        ),
        findsOneWidget,
      );
      for (final button
          in ro
              ? ['Coduri de rezervă noi', 'Oprește']
              : ['New backup codes', 'Turn off']) {
        await _tap(t, _outlined(button));
        expect(_inDialog(find.byType(TextFormField)), findsNWidgets(2));
        await _tap(t, find.text(ro ? 'Anulează' : 'Cancel'));
      }
      expect(t.takeException(), isNull);
    });
  }
}
