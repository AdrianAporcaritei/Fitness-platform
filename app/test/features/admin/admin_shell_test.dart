import 'package:ana_fit_lab/features/notifications/notification_bell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fake_chat_socket.dart';
import '../../support/test_app.dart';
import 'admin_test_support.dart';

FontWeight? _weight(WidgetTester t, String label) =>
    t.widget<Text>(find.text(label).first).style?.fontWeight;

void main() {
  testWidgets(
    'shows Overview, Coaches, Clients, Security, language and sign out; '
    'no bell and no messages',
    (t) async {
      final api = await pumpAdmin(t);
      for (final label in ['Overview', 'Coaches', 'Clients', 'Security']) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      expect(find.text('RO'), findsOneWidget);
      expect(find.byTooltip('Sign out'), findsOneWidget);
      expect(find.byType(NotificationBell), findsNothing);
      expect(find.text('Messages'), findsNothing);
      expect(find.byType(Drawer), findsNothing);

      api.on('POST', '/auth/logout', (_) => FakeResponse.empty(204));
      await t.tap(find.byTooltip('Sign out'));
      await t.pumpAndSettle();
      expect(currentLocation(t), startsWith('/login'));
      expect(api.count('POST', '/auth/logout'), 1);
    },
  );

  testWidgets('opens no chat socket and requests neither notifications nor '
      'conversations', (t) async {
    final socket = FakeChatSocket();
    final api = await pumpAdmin(t, chatSocket: socket);
    expect(socket.connectCalls, 0);
    expect(
      api.requests.map((r) => r.path),
      isNot(
        contains(anyOf(contains('notifications'), contains('conversations'))),
      ),
    );
  });

  testWidgets('highlights the current section', (t) async {
    await pumpAdmin(t);
    expect(_weight(t, 'Overview'), FontWeight.w600);
    expect(_weight(t, 'Coaches'), FontWeight.w400);

    await t.tap(find.text('Coaches').first);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/coaches');
    expect(_weight(t, 'Coaches'), FontWeight.w600);
    expect(_weight(t, 'Overview'), FontWeight.w400);

    await t.tap(find.text('Clients').first);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/clients');
    expect(_weight(t, 'Clients'), FontWeight.w600);

    await t.tap(find.text('Security'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/security');
    expect(_weight(t, 'Security'), FontWeight.w600);
    expect(_weight(t, 'Clients'), FontWeight.w400);

    await t.tap(find.text('Overview'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin');
  });

  testWidgets('below 840 px the navigation is a drawer', (t) async {
    await pumpAdmin(t, size: const Size(700, 900));
    expect(find.text('Coaches'), findsOneWidget); // the overview count only
    expect(find.byTooltip('Sign out'), findsNothing);

    await t.tap(find.byTooltip('Open menu'));
    await t.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    expect(find.byTooltip('Sign out'), findsOneWidget);

    await t.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Coaches')),
    );
    await t.pumpAndSettle();
    expect(currentLocation(t), '/admin/coaches');
    expect(find.byType(Drawer), findsNothing);
  });
}
