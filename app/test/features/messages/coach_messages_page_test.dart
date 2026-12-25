import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/features/messages/chat_format.dart';
import 'package:ana_fit_lab/features/messages/chat_socket.dart';
import 'package:ana_fit_lab/features/messages/chat_thread.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fake_chat_socket.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../client_profile/client_test_support.dart';
import '../coach/coach_test_support.dart';
import '../../support/avatar_finders.dart';

// testNow is 2026-10-11T12:00Z.
const _today = '2026-10-11T10:00:00Z';
const _yesterday = '2026-10-10T10:00:00Z';

Map<String, dynamic> _conv1({int unread = 2}) => conversationJson(
  id: 'conv1',
  clientId: 'c1',
  other: authorJson(
    id: 'c1',
    firstName: 'Ana',
    lastName: 'Pop',
    role: 'CLIENT',
  ),
  lastMessage: {'body': 'See you Monday', 'sentAt': _today, 'mine': false},
  unreadCount: unread,
);

Map<String, dynamic> _conv2({String body = 'Great job', String? sentAt}) =>
    conversationJson(
      id: 'conv2',
      clientId: 'c2',
      other: authorJson(
        id: 'c2',
        firstName: 'Ion',
        lastName: 'Ionescu',
        role: 'CLIENT',
      ),
      lastMessage: {
        'body': body,
        'sentAt': sentAt ?? _yesterday,
        'mine': sentAt == null,
      },
    );

Map<String, dynamic> _conv3() => conversationJson(
  id: 'conv3',
  clientId: 'c3',
  other: authorJson(
    id: 'c3',
    firstName: 'Maria',
    lastName: 'Enache',
    role: 'CLIENT',
  ),
  status: 'ENDED',
  endedAt: '2026-10-05T09:00:00Z',
  canSend: false,
  lastMessage: {'body': 'Bye', 'sentAt': '2026-10-04T09:00:00Z', 'mine': false},
);

/// A coach with conv1 (Ana, 2 unread), conv2 (Ion) and conv3 (Maria, ended).
/// Marking conv1 read clears its unread messages and the badge.
class _Chat {
  List<Map<String, dynamic>> conversations = [_conv1(), _conv2(), _conv3()];
  int unread = 2;
  final socket = FakeChatSocket();

  void routes(FakeApi api) {
    api.on(
      'GET',
      '/conversations',
      (_) => FakeResponse.json(200, conversations),
    );
    api.on(
      'GET',
      '/conversations/unread-count',
      (_) => FakeResponse.json(200, {'count': unread}),
    );
    for (final id in ['conv1', 'conv2', 'conv3']) {
      api.on(
        'GET',
        '/conversations/$id/messages',
        (_) => FakeResponse.json(200, {
          'items': [
            messageJson(
              id: '$id-m1',
              senderId: 'other',
              body: 'Message in $id',
              sentAt: _today,
            ),
          ],
          'hasMore': false,
        }),
      );
      api.on('POST', '/conversations/$id/read', (_) {
        if (id == 'conv1') {
          unread = 0;
          conversations = [_conv1(unread: 0), _conv2(), _conv3()];
        }
        return FakeResponse.empty(204);
      });
    }
  }
}

Future<(FakeApi, _Chat)> _pump(
  WidgetTester t, {
  String location = '/coach/messages',
  Size? size,
  _Chat? chat,
  void Function(FakeApi api)? setup,
}) async {
  final c = chat ?? _Chat();
  final api = await pumpCoach(
    t,
    location: location,
    size: size,
    chatSocket: c.socket,
    setup: (api) {
      c.routes(api);
      setup?.call(api);
    },
  );
  return (api, c);
}

Finder _tile(String id) => find.byKey(ValueKey('conversation-$id'));

Finder _inTile(String id, Finder matching) =>
    find.descendant(of: _tile(id), matching: matching);

/// The sidebar's Messages item.
Finder get _navItem => find.byKey(const ValueKey('nav-messages'));

void main() {
  testWidgets('sidebarItemLiveWithBadge', (t) async {
    final semantics = t.ensureSemantics();
    await _pump(t, location: '/coach/dashboard', chat: _Chat()..unread = 3);

    expect(find.text('Coming soon'), findsNothing);
    expect(
      find.descendant(of: _navItem, matching: find.text('Messages')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _navItem, matching: find.text('3')),
      findsOneWidget,
    );
    // Read out with the item's label: "Messages\n3 unread messages".
    expect(find.bySemanticsLabel(RegExp('3 unread messages')), findsOneWidget);
    semantics.dispose();

    await t.tap(_navItem);
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/messages');
    final label = t.widget<Text>(
      find.descendant(of: _navItem, matching: find.text('Messages')),
    );
    expect(label.style?.fontWeight, FontWeight.w600);
  });

  testWidgets('narrowMenuButtonShowsUnread', (t) async {
    final chat = _Chat()..unread = 3;
    await _pump(
      t,
      location: '/coach/dashboard',
      size: const Size(390, 800),
      chat: chat,
    );
    final indicator = find.descendant(
      of: find.byTooltip('Open menu'),
      matching: find.byKey(const ValueKey('menu-unread')),
    );
    expect(indicator, findsOneWidget);
    expect(
      find.descendant(of: indicator, matching: find.text('3')),
      findsOneWidget,
    );
    final semantics = t.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp('3 unread messages')), findsOneWidget);
    semantics.dispose();

    // Everything read elsewhere: the count refetches to 0.
    chat.unread = 0;
    chat.socket.emit(ChatReadEvent('conv2', DateTime.utc(2026, 10, 11, 12)));
    await t.pumpAndSettle();
    expect(indicator, findsNothing);
    expect(find.byTooltip('Open menu'), findsOneWidget);
  });

  testWidgets('wideShowsTwoPanes', (t) async {
    await _pump(t);

    expect(_tile('conv1'), findsOneWidget);
    expect(find.text('Select a conversation'), findsOneWidget);
    expect(find.byType(ChatThread), findsNothing);

    await t.tap(_tile('conv2'));
    await t.pumpAndSettle();

    expect(currentLocation(t), '/coach/messages?conversation=conv2');
    expect(find.byType(ChatThread), findsOneWidget);
    expect(find.text('Message in conv2'), findsOneWidget);
    // The list stays beside the thread, with the selection highlighted.
    expect(_tile('conv1'), findsOneWidget);
    expect(
      t.getTopLeft(find.byType(ChatThread)).dx,
      greaterThan(t.getTopRight(_tile('conv1')).dx - 1),
    );
    expect(find.text('Select a conversation'), findsNothing);
  });

  testWidgets('narrowListThenThread', (t) async {
    await _pump(t, size: const Size(390, 800));

    expect(_tile('conv2'), findsOneWidget);
    expect(find.byType(ChatThread), findsNothing);
    expect(find.text('Select a conversation'), findsNothing);

    await t.tap(_tile('conv2'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/messages/conv2');
    expect(find.byType(ChatThread), findsOneWidget);
    expect(find.text('Message in conv2'), findsOneWidget);
    expect(_tile('conv1'), findsNothing);

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/messages');
    expect(_tile('conv1'), findsOneWidget);
    expect(find.byType(ChatThread), findsNothing);
  });

  testWidgets('listShowsPreviewUnreadAndEnded', (t) async {
    await _pump(t);
    const en = Locale('en');

    expect(_inTile('conv1', find.text('Ana Pop')), findsOneWidget);
    expect(_inTile('conv1', find.text('See you Monday')), findsOneWidget);
    expect(
      _inTile('conv1', find.text(timeLabel(DateTime.parse(_today), en))),
      findsOneWidget,
    );
    expect(_inTile('conv1', find.text('2')), findsOneWidget);
    expect(_inTile('conv1', find.text('AP')), findsOneWidget);

    expect(_inTile('conv2', find.text('You: Great job')), findsOneWidget);
    expect(_inTile('conv2', find.text('Yesterday')), findsOneWidget);

    expect(_inTile('conv3', find.text('Ended')), findsOneWidget);
    expect(_inTile('conv1', find.text('Ended')), findsNothing);
    // The ended conversation is greyed out.
    final ended = t.widget<Text>(_inTile('conv3', find.text('Maria Enache')));
    final active = t.widget<Text>(_inTile('conv1', find.text('Ana Pop')));
    expect(ended.style?.color, isNot(active.style?.color));

    // Server order is kept: ended at the bottom.
    final y1 = t.getTopLeft(_tile('conv1')).dy;
    final y2 = t.getTopLeft(_tile('conv2')).dy;
    final y3 = t.getTopLeft(_tile('conv3')).dy;
    expect(y1 < y2 && y2 < y3, isTrue);
  });

  testWidgets('selectingConversationMarksReadAndClearsBadge', (t) async {
    final (api, _) = await _pump(t);
    expect(
      find.descendant(of: _navItem, matching: find.text('2')),
      findsOneWidget,
    );
    expect(_inTile('conv1', find.text('2')), findsOneWidget);

    await t.tap(_tile('conv1'));
    await t.pumpAndSettle();

    expect(api.count('POST', '/conversations/conv1/read'), 1);
    expect(
      find.descendant(of: _navItem, matching: find.text('2')),
      findsNothing,
    );
    expect(_inTile('conv1', find.text('2')), findsNothing);
    expect(find.text('Message in conv1'), findsOneWidget);
  });

  for (final wide in [true, false]) {
    testWidgets('coachSendAfterEndKeepsThread (${wide ? 'wide' : 'narrow'})', (
      t,
    ) async {
      final chat = _Chat();
      final (api, _) = await _pump(
        t,
        chat: chat,
        size: wide ? null : const Size(390, 800),
        location: wide
            ? '/coach/messages?conversation=conv2'
            : '/coach/messages/conv2',
        setup: (api) => api.on('POST', '/conversations/conv2/messages', (_) {
          // Ended with nothing the client wrote: it leaves the list.
          chat.conversations = [_conv1(), _conv3()];
          return FakeResponse.problem(409, 'CONVERSATION_ENDED');
        }),
      );
      final loads = api.count('GET', '/conversations');

      await t.enterText(find.byType(TextField), 'Are you there?');
      await t.pump();
      await t.tap(find.byTooltip('Send'));
      await t.pumpAndSettle();

      expect(api.count('GET', '/conversations'), greaterThan(loads));
      expect(find.byType(ChatThread), findsOneWidget);
      expect(find.text('Conversation not found.'), findsNothing);
      expect(find.text('This conversation has ended.'), findsOneWidget);
      final field = t.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, 'Are you there?');
      expect(field.enabled, isFalse);
      if (wide) expect(_tile('conv2'), findsNothing);
    });
  }

  testWidgets('queryParamSelectsConversation', (t) async {
    await _pump(t, location: '/coach/messages?conversation=conv2');

    expect(find.byType(ChatThread), findsOneWidget);
    expect(
      t.widget<ChatThread>(find.byType(ChatThread)).conversation.id,
      'conv2',
    );
    expect(find.text('Message in conv2'), findsOneWidget);
    expect(_tile('conv1'), findsOneWidget);
  });

  testWidgets('queryParamOpensThreadOnNarrow', (t) async {
    await _pump(
      t,
      location: '/coach/messages?conversation=conv2',
      size: const Size(390, 800),
    );

    expect(find.text('Message in conv2'), findsOneWidget);
    expect(_tile('conv1'), findsNothing);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/messages');
    expect(_tile('conv1'), findsOneWidget);
  });

  testWidgets('clientPageMessageButtonOpensThread', (t) async {
    await _pump(t, location: '/coach/clients/c1', setup: clientRoutes);

    await t.tap(find.widgetWithText(OutlinedButton, 'Message'));
    await t.pumpAndSettle();

    expect(currentLocation(t), '/coach/messages?conversation=conv1');
    expect(
      t.widget<ChatThread>(find.byType(ChatThread)).conversation.id,
      'conv1',
    );
    expect(find.text('Message in conv1'), findsOneWidget);
  });

  testWidgets('clientPageMessageButtonHiddenWithoutConversation', (t) async {
    await _pump(
      t,
      location: '/coach/clients/c1',
      chat: _Chat()..conversations = [_conv2()],
      setup: clientRoutes,
    );

    expect(find.text('andrei@example.ro'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Message'), findsNothing);
  });

  testWidgets('liveMessageMovesConversationToTop', (t) async {
    final chat = _Chat()..conversations = [_conv1(unread: 0), _conv2()];
    chat.unread = 0;
    final (api, _) = await _pump(t, chat: chat);
    expect(
      t.getTopLeft(_tile('conv1')).dy,
      lessThan(t.getTopLeft(_tile('conv2')).dy),
    );
    final before = api.count('GET', '/conversations');

    chat
      ..conversations = [
        _conv2(body: 'Just finished!', sentAt: '2026-10-11T11:30:00Z'),
        _conv1(unread: 0),
      ]
      ..unread = 1;
    chat.socket.emit(
      ChatMessageEvent(
        'conv2',
        Message.fromJson(
          messageJson(
            id: 'live1',
            senderId: 'c2',
            body: 'Just finished!',
            sentAt: '2026-10-11T11:30:00Z',
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(api.count('GET', '/conversations'), greaterThan(before));
    expect(
      t.getTopLeft(_tile('conv2')).dy,
      lessThan(t.getTopLeft(_tile('conv1')).dy),
    );
    expect(_inTile('conv2', find.text('Just finished!')), findsOneWidget);
    expect(
      find.descendant(of: _navItem, matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('conversations show the avatar, else initials', (t) async {
    final chat = _Chat();
    chat.conversations = [
      {
        ..._conv1(),
        'other': authorJson(
          id: 'c1',
          firstName: 'Ana',
          lastName: 'Pop',
          role: 'CLIENT',
          avatar: 'coach-bear',
        ),
      },
      _conv2(),
      _conv3(),
    ];
    await _pump(t, chat: chat);

    expect(_inTile('conv1', avatarImage('coach-bear')), findsOneWidget);
    expect(_inTile('conv2', find.text('II')), findsOneWidget);
    expect(_inTile('conv1', find.byType(Opacity)), findsNothing);
    // The ended conversation's initials stay greyed.
    final initials = t.widget<Text>(_inTile('conv3', find.text('ME')));
    expect(initials.style?.color, AppTokens.textSubtle);
  });

  testWidgets('the open conversation shows the avatar in its header', (
    t,
  ) async {
    final chat = _Chat();
    chat.conversations = [
      {
        ..._conv2(),
        'other': authorJson(
          id: 'c2',
          firstName: 'Ion',
          lastName: 'Ionescu',
          role: 'CLIENT',
          avatar: 'coach-bear',
        ),
      },
    ];
    await _pump(t, chat: chat, location: '/coach/messages/conv2');
    expect(
      find.descendant(
        of: find.byType(ChatThread),
        matching: avatarImage('coach-bear'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an ended conversation dims its avatar', (t) async {
    final chat = _Chat();
    chat.conversations = [
      {
        ..._conv3(),
        'other': authorJson(
          id: 'c3',
          firstName: 'Maria',
          lastName: 'Enache',
          role: 'CLIENT',
          avatar: 'coach-bear',
        ),
      },
    ];
    await _pump(t, chat: chat);

    final dimmed = t.widget<Opacity>(_inTile('conv3', find.byType(Opacity)));
    expect(dimmed.opacity, lessThan(1));
    expect(
      find.descendant(
        of: _inTile('conv3', find.byType(Opacity)),
        matching: avatarImage('coach-bear'),
      ),
      findsOneWidget,
    );
  });
}
