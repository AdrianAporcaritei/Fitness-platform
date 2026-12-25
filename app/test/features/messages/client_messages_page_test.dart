import 'package:ana_fit_lab/features/messages/chat_thread.dart';
import 'package:ana_fit_lab/features/messages/unread_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/avatar_finders.dart';
import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';

// testNow is 2026-10-11T12:00Z.
const _today = '2026-10-11T10:00:00Z';

Map<String, dynamic> _current({String status = 'ACTIVE'}) => conversationJson(
  id: 'cur',
  clientId: '11111111-1111-1111-1111-111111111111',
  other: authorJson(id: 'coach1', firstName: 'Dana', lastName: 'Coach'),
  status: status,
  lastMessage: {'body': 'Message in cur', 'sentAt': _today, 'mine': false},
);

Map<String, dynamic> _past({int unread = 0}) => conversationJson(
  id: 'old',
  clientId: '11111111-1111-1111-1111-111111111111',
  other: authorJson(id: 'coach0', firstName: 'Old', lastName: 'Coach'),
  status: 'ENDED',
  endedAt: '2026-10-05T09:00:00Z',
  canSend: false,
  lastMessage: {
    'body': 'Message in old',
    'sentAt': '2026-10-04T09:00:00Z',
    'mine': false,
  },
  unreadCount: unread,
);

/// Registers the conversation list, the unread count and, per
/// conversation, its messages, mark read and send.
void Function(FakeApi) _routes(
  List<Map<String, dynamic>> conversations, {
  int unread = 0,
}) => (api) {
  api.on('GET', '/conversations', (_) => FakeResponse.json(200, conversations));
  api.on(
    'GET',
    '/conversations/unread-count',
    (_) => FakeResponse.json(200, {'count': unread}),
  );
  for (final c in conversations) {
    final id = c['id'] as String;
    api.on(
      'GET',
      '/conversations/$id/messages',
      (_) => FakeResponse.json(200, {
        'items': [
          messageJson(
            id: '$id-m1',
            senderId: 'coach',
            body: 'Message in $id',
            sentAt: _today,
          ),
        ],
        'hasMore': false,
      }),
    );
    api.on('POST', '/conversations/$id/read', (_) => FakeResponse.empty(204));
    api.on(
      'POST',
      '/conversations/$id/messages',
      (r) => FakeResponse.json(
        201,
        messageJson(
          id: '$id-sent',
          mine: true,
          body: (r.data as Map)['body'] as String,
          sentAt: '2026-10-11T11:59:00Z',
        ),
      ),
    );
  }
};

Finder get _navItem => find.byKey(const ValueKey('nav-messages-badge'));

void main() {
  for (final wide in [true, false]) {
    testWidgets('navHasMessagesWithBadge (${wide ? 'rail' : 'bar'})', (
      t,
    ) async {
      await pumpClientApp(
        t,
        location: '/messages',
        size: wide ? const Size(1280, 900) : const Size(600, 900),
        setup: _routes([], unread: 3),
      );
      final nav = wide
          ? find.byType(NavigationRail)
          : find.byType(NavigationBar);
      expect(
        find.descendant(of: nav, matching: find.text('Messages')),
        findsOneWidget,
      );
      expect(find.descendant(of: nav, matching: _navItem), findsOneWidget);
      expect(
        find.descendant(of: _navItem, matching: find.text('3')),
        findsOneWidget,
      );
      final semantics = t.ensureSemantics();
      expect(
        find.bySemanticsLabel(RegExp('3 unread messages')),
        findsOneWidget,
      );
      semantics.dispose();
      // The Messages destination is selected on /messages.
      final selected = wide
          ? t.widget<NavigationRail>(nav).selectedIndex
          : t.widget<NavigationBar>(nav).selectedIndex;
      expect(selected, 4);
    });
  }

  testWidgets('navBadgeHiddenWithoutUnread', (t) async {
    await pumpClientApp(t, location: '/messages', setup: _routes([]));
    expect(_navItem, findsNothing);
  });

  testWidgets('opensCurrentConversation', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/messages',
      setup: _routes([_current()]),
    );
    expect(find.byType(ChatThread), findsOneWidget);
    expect(find.text('Dana Coach'), findsOneWidget);
    expect(find.text('Message in cur'), findsOneWidget);
    expect(api.count('POST', '/conversations/cur/read'), 1);
    expect(find.text('Past conversations'), findsNothing);
    api.verifyNoUnmatched();
  });

  testWidgets('currentConversationShowsTheCoachsAvatar', (t) async {
    await pumpClientApp(
      t,
      location: '/messages',
      setup: _routes([
        {
          ..._current(),
          'other': authorJson(
            id: 'coach1',
            firstName: 'Dana',
            lastName: 'Coach',
            avatar: 'coach-bear',
          ),
        },
      ]),
    );
    expect(
      find.descendant(
        of: find.byType(ChatThread),
        matching: avatarImage('coach-bear'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('pausedCanStillSend', (t) async {
    final api = await pumpClientApp(
      t,
      location: '/messages',
      setup: _routes([_current(status: 'PAUSED')]),
    );
    expect(find.text('Paused'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Still here');
    await t.pump();
    await t.tap(find.byTooltip('Send'));
    await t.pumpAndSettle();
    expect(api.count('POST', '/conversations/cur/messages'), 1);
    expect(find.text('Still here'), findsOneWidget);
  });

  testWidgets('pastLinkOnlyWithEndedConversations', (t) async {
    await pumpClientApp(
      t,
      location: '/messages',
      setup: _routes([_current(), _past()]),
    );
    // The current conversation is the one opened, not the ended one.
    expect(find.text('Dana Coach'), findsOneWidget);
    expect(find.text('Message in cur'), findsOneWidget);
    expect(find.text('Message in old'), findsNothing);

    await t.tap(find.text('Past conversations'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/messages/past');
    expect(find.byKey(const ValueKey('conversation-old')), findsOneWidget);
    expect(find.byKey(const ValueKey('conversation-cur')), findsNothing);
    expect(find.text('Old Coach'), findsOneWidget);
    expect(find.text('Ended Oct 5, 2026'), findsOneWidget);
    // Still under the Messages destination.
    expect(
      t.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      4,
    );

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/messages');
  });

  testWidgets('pastLinkShowsEndedUnread', (t) async {
    await pumpClientApp(
      t,
      location: '/messages',
      setup: _routes([
        conversationJson(
          id: 'cur',
          other: authorJson(id: 'coach1', firstName: 'Dana', lastName: 'Coach'),
          unreadCount: 4,
        ),
        _past(unread: 2),
        conversationJson(
          id: 'older',
          status: 'ENDED',
          canSend: false,
          unreadCount: 1,
        ),
      ]),
    );
    final link = find.widgetWithText(TextButton, 'Past conversations');
    final badge = find.descendant(of: link, matching: find.byType(UnreadBadge));
    expect(badge, findsOneWidget);
    // Only the ended conversations' unread messages.
    expect(
      find.descendant(of: badge, matching: find.text('3')),
      findsOneWidget,
    );
  });

  testWidgets('pastLinkWithoutEndedUnreadHasNoBadge', (t) async {
    await pumpClientApp(
      t,
      location: '/messages',
      setup: _routes([_current(), _past()]),
    );
    final link = find.widgetWithText(TextButton, 'Past conversations');
    expect(link, findsOneWidget);
    expect(
      find.descendant(of: link, matching: find.byType(UnreadBadge)),
      findsNothing,
    );
  });

  for (final dropped in [false, true]) {
    testWidgets(
      'clientSendAfterEndKeepsThread${dropped ? ' (dropped from list)' : ''}',
      (t) async {
        var ended = false;
        final api = await pumpClientApp(
          t,
          location: '/messages',
          setup: (api) {
            _routes([_current()])(api);
            api.on(
              'GET',
              '/conversations',
              (_) => FakeResponse.json(
                200,
                !ended
                    ? [_current()]
                    : dropped
                    ? <Map<String, dynamic>>[]
                    : [
                        conversationJson(
                          id: 'cur',
                          clientId: '11111111-1111-1111-1111-111111111111',
                          other: authorJson(
                            id: 'coach1',
                            firstName: 'Dana',
                            lastName: 'Coach',
                          ),
                          status: 'ENDED',
                          endedAt: '2026-10-11T11:58:00Z',
                          canSend: false,
                        ),
                      ],
              ),
            );
            api.on('POST', '/conversations/cur/messages', (_) {
              ended = true;
              return FakeResponse.problem(409, 'CONVERSATION_ENDED');
            });
          },
        );
        final loads = api.count('GET', '/conversations');

        await t.enterText(find.byType(TextField), 'Are you there?');
        await t.pump();
        await t.tap(find.byTooltip('Send'));
        await t.pumpAndSettle();

        expect(api.count('GET', '/conversations'), greaterThan(loads));
        expect(find.byType(ChatThread), findsOneWidget);
        expect(find.text('Dana Coach'), findsOneWidget);
        expect(find.text('This conversation has ended.'), findsOneWidget);
        final field = t.widget<TextField>(find.byType(TextField));
        expect(field.controller!.text, 'Are you there?');
        expect(field.enabled, isFalse);
        expect(
          find.text("You don't have a coach to message yet."),
          findsNothing,
        );
      },
    );
  }

  testWidgets('pastConversationReadOnly', (t) async {
    await pumpClientApp(
      t,
      location: '/messages/past',
      setup: _routes([_current(), _past()]),
    );
    await t.tap(find.byKey(const ValueKey('conversation-old')));
    await t.pumpAndSettle();

    expect(currentLocation(t), '/messages/old');
    expect(find.byType(ChatThread), findsOneWidget);
    expect(find.text('Message in old'), findsOneWidget);
    expect(find.text('This conversation has ended.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/messages/past');
  });

  testWidgets('unknownConversationShowsNotFound', (t) async {
    await pumpClientApp(
      t,
      location: '/messages/nope',
      setup: _routes([_current()]),
    );
    expect(find.byType(ChatThread), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('emptyStateWithoutCoach', (t) async {
    await pumpClientApp(t, location: '/messages', setup: _routes([]));
    expect(find.text("You don't have a coach to message yet."), findsOneWidget);
    expect(find.byType(ChatThread), findsNothing);
    expect(find.text('Past conversations'), findsNothing);
  });

  testWidgets('onlyPastConversations: empty state with the link', (t) async {
    await pumpClientApp(t, location: '/messages', setup: _routes([_past()]));
    expect(find.text("You don't have a coach to message yet."), findsOneWidget);
    expect(find.byType(ChatThread), findsNothing);
    expect(find.text('Past conversations'), findsOneWidget);
  });

  testWidgets('errorShowsRetry', (t) async {
    var fail = true;
    await pumpClientApp(
      t,
      location: '/messages',
      setup: (api) {
        _routes([_current()])(api);
        api.on(
          'GET',
          '/conversations',
          (_) => fail
              ? FakeResponse.problem(500, 'INTERNAL')
              : FakeResponse.json(200, [_current()]),
        );
      },
    );
    expect(find.byType(ChatThread), findsNothing);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.byType(ChatThread), findsOneWidget);
  });

  for (final locale in ['en', 'ro']) {
    testWidgets('bottomBarFitsAt390 ($locale)', (t) async {
      await pumpClientApp(
        t,
        location: '/messages',
        size: const Size(390, 800),
        locale: locale,
        setup: _routes([_current()], unread: 120),
      );
      expect(find.byType(NavigationDestination), findsNWidgets(6));
      expect(t.takeException(), isNull);
      expect(find.text('99+'), findsOneWidget);
    });
  }

  testWidgets('Romanian texts', (t) async {
    await pumpClientApp(
      t,
      location: '/messages',
      locale: 'ro',
      setup: _routes([_past()]),
    );
    expect(find.text('Mesaje'), findsOneWidget);
    expect(find.text('Conversații anterioare'), findsOneWidget);
    expect(find.text('Nu ai încă un coach căruia să-i scrii.'), findsOneWidget);
  });
}
