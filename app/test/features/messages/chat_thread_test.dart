import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/core/theme/app_theme.dart';
import 'package:ana_fit_lab/features/messages/chat_format.dart';
import 'package:ana_fit_lab/features/messages/chat_session.dart';
import 'package:ana_fit_lab/features/messages/chat_socket.dart';
import 'package:ana_fit_lab/features/messages/chat_thread.dart';
import 'package:ana_fit_lab/features/messages/messages_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/avatar_finders.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

const _messages = '/conversations/conv1/messages';

// testNow is 2026-10-11T12:00Z.
const _today = '2026-10-11T10:00:00Z';
const _yesterday = '2026-10-10T10:00:00Z';

typedef _Thread = ({FakeApi api, ProviderContainer container});

/// Pumps a [ChatThread] for `conv1`. [messages] are oldest first; the GET
/// answers them newest first (as the server does).
Future<_Thread> _pump(
  WidgetTester t, {
  List<Map<String, dynamic>> messages = const [],
  bool hasMore = false,
  String status = 'ACTIVE',
  bool canSend = true,
  int unreadCount = 0,
  ChatConnection connection = ChatConnection.connected,
  Size size = const Size(800, 900),
  Map<String, dynamic>? other,
  void Function(FakeApi api)? handlers,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final api = FakeApi();
  api.on(
    'GET',
    _messages,
    (_) => FakeResponse.json(200, {
      'items': messages.reversed.toList(),
      'hasMore': hasMore,
    }),
  );
  // The other person's unread messages are marked read on open.
  api.on('POST', '/conversations/conv1/read', (_) => FakeResponse.empty(204));
  handlers?.call(api);
  final container = await makeContainer(api: api);
  container.read(chatConnectionProvider.notifier).set(connection);
  final conversation = Conversation.fromJson(
    conversationJson(
      other: other,
      status: status,
      canSend: canSend,
      unreadCount: unreadCount,
      endedAt: status == 'ENDED' ? '2026-10-05T09:00:00Z' : null,
    ),
  );
  await t.pumpWidget(_app(container, ChatThread(conversation: conversation)));
  await t.pumpAndSettle();
  return (api: api, container: container);
}

Widget _app(ProviderContainer container, Widget body) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: body),
      ),
    );

void _lifecycle(WidgetTester t, List<AppLifecycleState> states) {
  for (final s in states) {
    t.binding.handleAppLifecycleStateChanged(s);
  }
}

FakeHandler _echo({String id = 'sent1'}) =>
    (r) => FakeResponse.json(
      201,
      messageJson(
        id: id,
        mine: true,
        body: (r.data as Map)['body'] as String,
        sentAt: '2026-10-11T11:59:00Z',
      ),
    );

Finder get _field => find.byType(TextField);

String _fieldText(WidgetTester t) =>
    t.widget<TextField>(_field).controller!.text;

Finder get _sendButton => find.byType(IconButton);

bool _sendEnabled(WidgetTester t) =>
    t.widget<IconButton>(_sendButton).onPressed != null;

void main() {
  testWidgets('ownRightOthersLeft', (t) async {
    await _pump(
      t,
      messages: [
        messageJson(id: 'm1', body: 'Hello there', sentAt: _today),
        messageJson(
          id: 'm2',
          mine: true,
          body: 'Hi back',
          sentAt: '2026-10-11T10:05:00Z',
        ),
      ],
    );

    expect(find.text('Ana Pop'), findsOneWidget);
    expect(t.getTopLeft(find.text('Hello there')).dx, lessThan(200));
    expect(t.getTopRight(find.text('Hi back')).dx, greaterThan(600));
  });

  testWidgets('daySeparators', (t) async {
    await _pump(
      t,
      messages: [
        messageJson(id: 'm1', body: 'Old one', sentAt: _yesterday),
        messageJson(id: 'm2', body: 'Earlier', sentAt: '2026-10-11T08:00:00Z'),
        messageJson(id: 'm3', body: 'New one', sentAt: _today),
      ],
    );

    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    final yesterday = t.getCenter(find.text('Yesterday')).dy;
    final old = t.getCenter(find.text('Old one')).dy;
    final today = t.getCenter(find.text('Today')).dy;
    final earlier = t.getCenter(find.text('Earlier')).dy;
    expect(yesterday, lessThan(old));
    expect(old, lessThan(today));
    expect(today, lessThan(earlier));
  });

  testWidgets('seenUnderLatestOwnOnly', (t) async {
    await _pump(
      t,
      messages: [
        messageJson(
          id: 'm1',
          mine: true,
          body: 'First',
          sentAt: '2026-10-11T09:00:00Z',
          readAt: '2026-10-11T09:30:00Z',
        ),
        messageJson(
          id: 'm2',
          mine: true,
          body: 'Second',
          sentAt: '2026-10-11T09:10:00Z',
          readAt: '2026-10-11T09:30:00Z',
        ),
        messageJson(id: 'm3', body: 'Reply', sentAt: _today),
      ],
    );

    expect(find.text('Seen'), findsOneWidget);
    final seen = t.getCenter(find.text('Seen')).dy;
    expect(seen, greaterThan(t.getCenter(find.text('Second')).dy));
    expect(seen, lessThan(t.getCenter(find.text('Reply')).dy));
  });

  testWidgets('noSeenWhileLatestOwnUnread', (t) async {
    await _pump(
      t,
      messages: [
        messageJson(
          id: 'm1',
          mine: true,
          body: 'First',
          sentAt: '2026-10-11T09:00:00Z',
          readAt: '2026-10-11T09:30:00Z',
        ),
        messageJson(id: 'm2', mine: true, body: 'Second', sentAt: _today),
      ],
    );

    expect(find.text('Seen'), findsNothing);
  });

  testWidgets('loadOlderShownWhenHasMore', (t) async {
    final thread = await _pump(
      t,
      hasMore: true,
      messages: [messageJson(id: 'm2', body: 'Newer', sentAt: _today)],
      handlers: (api) => api.on('GET', _messages, (r) {
        if (r.queryParameters['before'] == 'm2') {
          return FakeResponse.json(200, {
            'items': [messageJson(id: 'm1', body: 'Older', sentAt: _yesterday)],
            'hasMore': false,
          });
        }
        return FakeResponse.json(200, {
          'items': [messageJson(id: 'm2', body: 'Newer', sentAt: _today)],
          'hasMore': true,
        });
      }),
    );

    expect(find.text('Load older'), findsOneWidget);
    await t.tap(find.text('Load older'));
    await t.pumpAndSettle();

    expect(thread.api.requests.last.queryParameters['before'], 'm2');
    expect(find.text('Older'), findsOneWidget);
    expect(find.text('Load older'), findsNothing);
  });

  testWidgets('loadOlderHiddenWithoutMore', (t) async {
    await _pump(
      t,
      messages: [messageJson(id: 'm1', body: 'Only', sentAt: _today)],
    );

    expect(find.text('Load older'), findsNothing);
  });

  testWidgets('enterSendsShiftEnterNewline', (t) async {
    final thread = await _pump(
      t,
      handlers: (api) => api.on('POST', _messages, _echo()),
    );

    await t.enterText(_field, 'Hi coach');
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pumpAndSettle();

    expect(thread.api.count('POST', _messages), 0);
    expect(_fieldText(t), 'Hi coach');

    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();

    expect(thread.api.count('POST', _messages), 1);
    final sent = thread.api.requests.lastWhere((r) => r.method == 'POST');
    expect((sent.data as Map)['body'], 'Hi coach');
    expect(_fieldText(t), isEmpty);
    expect(find.text('Hi coach'), findsOneWidget);
  });

  testWidgets('sendDisabledWhileBlank', (t) async {
    final thread = await _pump(t);

    expect(_sendEnabled(t), isFalse);
    await t.enterText(_field, '   \n ');
    await t.pump();
    expect(_sendEnabled(t), isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(thread.api.count('POST', _messages), 0);

    await t.enterText(_field, ' x ');
    await t.pump();
    expect(_sendEnabled(t), isTrue);
  });

  testWidgets('counterFrom1800', (t) async {
    await _pump(t);

    await t.enterText(_field, 'a' * 1799);
    await t.pump();
    expect(find.textContaining('/2000'), findsNothing);

    await t.enterText(_field, 'a' * 1800);
    await t.pump();
    expect(find.text('1800/2000'), findsOneWidget);
  });

  testWidgets('failedSendKeepsText', (t) async {
    final thread = await _pump(
      t,
      handlers: (api) => api.on(
        'POST',
        _messages,
        (_) => FakeResponse.problem(
          400,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'body', 'code': 'TOO_LONG'},
          ],
        ),
      ),
    );

    await t.enterText(_field, 'Too much');
    await t.pump();
    await t.tap(_sendButton);
    await t.pumpAndSettle();

    expect(thread.api.count('POST', _messages), 1);
    expect(_fieldText(t), 'Too much');
    expect(find.text('Too long'), findsOneWidget);
  });

  testWidgets('failedSendOtherErrorShowsSnack', (t) async {
    await _pump(
      t,
      handlers: (api) => api.on(
        'POST',
        _messages,
        (_) => FakeResponse.problem(404, 'CONVERSATION_NOT_FOUND'),
      ),
    );

    await t.enterText(_field, 'Hello?');
    await t.pump();
    await t.tap(_sendButton);
    await t.pumpAndSettle();

    expect(_fieldText(t), 'Hello?');
    expect(find.text('Conversation not found.'), findsOneWidget);
  });

  testWidgets('sendAfterEndShowsEndedNotice', (t) async {
    final thread = await _pump(
      t,
      handlers: (api) => api.on(
        'POST',
        _messages,
        (_) => FakeResponse.problem(409, 'CONVERSATION_ENDED'),
      ),
    );
    thread.container.listen(conversationsProvider, (_, _) {});
    await t.pumpAndSettle();
    final listLoads = thread.api.count('GET', '/conversations');

    await t.enterText(_field, 'Are you there?');
    await t.pump();
    await t.tap(_sendButton);
    await t.pumpAndSettle();

    expect(find.text('This conversation has ended.'), findsOneWidget);
    expect(_fieldText(t), 'Are you there?');
    expect(t.widget<TextField>(_field).enabled, isFalse);
    expect(_sendEnabled(t), isFalse);
    expect(thread.api.count('GET', '/conversations'), greaterThan(listLoads));
  });

  testWidgets('endedHasNoComposer', (t) async {
    await _pump(
      t,
      status: 'ENDED',
      canSend: false,
      messages: [messageJson(id: 'm1', body: 'Bye', sentAt: _yesterday)],
    );

    expect(find.text('Ended'), findsOneWidget);
    expect(find.text('This conversation has ended.'), findsOneWidget);
    expect(_field, findsNothing);
    expect(_sendButton, findsNothing);
    expect(find.text('Bye'), findsOneWidget);
  });

  testWidgets('pausedShowsBadgeAndComposer', (t) async {
    await _pump(t, status: 'PAUSED');

    expect(find.text('Paused'), findsOneWidget);
    expect(_field, findsOneWidget);
  });

  testWidgets('reconnectingLineWhileDisconnected', (t) async {
    final thread = await _pump(t);
    expect(find.text('Reconnecting…'), findsNothing);

    thread.container
        .read(chatConnectionProvider.notifier)
        .set(ChatConnection.disconnected);
    await t.pump();
    expect(find.text('Reconnecting…'), findsOneWidget);

    thread.container
        .read(chatConnectionProvider.notifier)
        .set(ChatConnection.connected);
    await t.pump();
    expect(find.text('Reconnecting…'), findsNothing);
  });

  testWidgets('emptyThreadHint', (t) async {
    await _pump(t);

    expect(find.text('No messages yet. Say hello!'), findsOneWidget);
  });

  testWidgets('marksReadOnOpenWhenOtherUnread', (t) async {
    final thread = await _pump(
      t,
      unreadCount: 1,
      messages: [messageJson(id: 'm1', body: 'Ping', sentAt: _today)],
      handlers: (api) => api.on(
        'POST',
        '/conversations/conv1/read',
        (_) => FakeResponse.empty(204),
      ),
    );

    expect(thread.api.count('POST', '/conversations/conv1/read'), 1);
    expect(thread.container.read(openThreadsProvider), {'conv1'});
  });

  testWidgets('noMarkReadWhenNothingUnread', (t) async {
    final thread = await _pump(
      t,
      messages: [
        messageJson(
          id: 'm1',
          body: 'Ping',
          sentAt: _today,
          readAt: '2026-10-11T10:01:00Z',
        ),
      ],
    );

    expect(thread.api.count('POST', '/conversations/conv1/read'), 0);
  });

  testWidgets('unregistersOnDispose', (t) async {
    final thread = await _pump(t);
    expect(thread.container.read(openThreadsProvider), {'conv1'});

    await t.pumpWidget(
      UncontrolledProviderScope(
        container: thread.container,
        child: const SizedBox(),
      ),
    );
    await t.pumpAndSettle();

    expect(thread.container.read(openThreadsProvider), isEmpty);
  });

  testWidgets('reloadAfterReconnectDropsOlderPages', (t) async {
    final thread = await _pump(
      t,
      size: const Size(390, 700),
      handlers: (api) => api.on('GET', _messages, (r) {
        if (r.queryParameters['before'] == 'n0') {
          return FakeResponse.json(200, {
            'items': [
              for (var i = 1; i <= 20; i++)
                messageJson(
                  id: 'o$i',
                  body: 'Old $i',
                  sentAt:
                      '2026-10-10T${(i + 2).toString().padLeft(2, '0')}:00:00Z',
                ),
            ].reversed.toList(),
            'hasMore': false,
          });
        }
        return FakeResponse.json(200, {
          'items': [
            for (var i = 0; i < 20; i++)
              messageJson(
                id: 'n$i',
                body: 'New $i',
                sentAt:
                    '2026-10-11T${(i + 1).toString().padLeft(2, '0')}:00:00Z',
              ),
          ].reversed.toList(),
          'hasMore': true,
        });
      }),
    );
    expect(find.text('New 19'), findsOneWidget);
    await t.dragUntilVisible(
      find.text('Load older'),
      find.byType(Scrollable).first,
      const Offset(0, 300),
    );
    await t.tap(find.text('Load older'));
    await t.pumpAndSettle();

    thread.container.invalidate(threadProvider);
    await t.pumpAndSettle();

    expect(t.takeException(), isNull);
    expect(find.text('New 19'), findsOneWidget);
  });

  testWidgets('fitsAt390', (t) async {
    await _pump(
      t,
      size: const Size(390, 844),
      status: 'PAUSED',
      messages: [
        messageJson(id: 'm1', body: 'Long ' * 60, sentAt: _yesterday),
        messageJson(
          id: 'm2',
          mine: true,
          body: 'Mine ' * 60,
          sentAt: _today,
          readAt: '2026-10-11T11:00:00Z',
        ),
      ],
      connection: ChatConnection.disconnected,
    );
    await t.enterText(_field, 'a' * 1900);
    await t.pump();

    expect(t.takeException(), isNull);
    expect(find.text('Seen'), findsOneWidget);
    expect(find.text('1900/2000'), findsOneWidget);
  });

  for (final (status, faded) in [('ACTIVE', false), ('ENDED', true)]) {
    testWidgets('header shows the avatar ($status)', (t) async {
      await _pump(
        t,
        status: status,
        canSend: !faded,
        other: authorJson(avatar: 'coach-bear'),
      );
      final icon = avatarImage('coach-bear');
      expect(icon, findsOneWidget);
      expect(
        t.getTopRight(icon).dx,
        lessThan(t.getTopLeft(find.text('Ana Pop')).dx),
      );
      final fade = find.ancestor(of: icon, matching: find.byType(Opacity));
      expect(fade, faded ? findsOneWidget : findsNothing);
      if (faded) expect(t.widget<Opacity>(fade).opacity, 0.5);
    });
  }

  testWidgets('header shows initials without an avatar', (t) async {
    await _pump(t);
    expect(initialsOf('Ana Pop', 'AP'), findsOneWidget);
  });

  for (final status in ['PAUSED', 'ENDED']) {
    testWidgets('headerFitsAt390WithLongName ($status)', (t) async {
      final name = 'Alexandrina-Constantina ' * 4;
      await _pump(
        t,
        size: const Size(390, 844),
        status: status,
        other: authorJson(firstName: name, avatar: 'coach-bear'),
      );
      expect(t.takeException(), isNull);
      expect(avatarImage('coach-bear'), findsOneWidget);
      final badge = find.text(status == 'PAUSED' ? 'Paused' : 'Ended');
      expect(t.getTopRight(badge).dx, lessThanOrEqualTo(390));
    });
  }

  test('dayLabelOlderDates', () {
    const en = Locale('en');
    expect(
      dayLabel(DateTime.utc(2026, 10, 5, 10), en, now: testNow),
      'Mon, Oct 5',
    );
    expect(
      dayLabel(DateTime.utc(2025, 12, 30, 10), en, now: testNow),
      'Tue, Dec 30, 2025',
    );
    expect(
      dayLabel(DateTime.utc(2026, 10, 11, 1), const Locale('ro'), now: testNow),
      'Azi',
    );
  });

  testWidgets('loadWhileHiddenMarksReadOnResume', (t) async {
    _lifecycle(t, [AppLifecycleState.inactive, AppLifecycleState.hidden]);
    addTearDown(
      () => _lifecycle(t, [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]),
    );
    final thread = await _pump(
      t,
      unreadCount: 1,
      messages: [messageJson(id: 'm1', body: 'Ping', sentAt: _today)],
    );
    // Hidden: no frames, but the first page has loaded.
    expect(
      thread.container.read(threadProvider('conv1')).value?.messages,
      hasLength(1),
    );
    expect(thread.api.count('POST', '/conversations/conv1/read'), 0);

    _lifecycle(t, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await t.pumpAndSettle();

    expect(thread.api.count('POST', '/conversations/conv1/read'), 1);

    // Hiding and showing again does not mark it a second time.
    _lifecycle(t, [AppLifecycleState.inactive, AppLifecycleState.hidden]);
    _lifecycle(t, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await t.pumpAndSettle();
    expect(thread.api.count('POST', '/conversations/conv1/read'), 1);
  });

  testWidgets('remountInSameFrameStaysOpen', (t) async {
    final thread = await _pump(t);
    expect(thread.container.read(openThreadsProvider), {'conv1'});

    // A different parent: the old view is disposed and a new one mounted in
    // the same frame (e.g. two-pane <-> single-pane on resize).
    await t.pumpWidget(
      _app(
        thread.container,
        Padding(
          padding: EdgeInsets.zero,
          child: ChatThread(
            conversation: Conversation.fromJson(conversationJson()),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(thread.container.read(openThreadsProvider), {'conv1'});
  });

  test('openThreadsCountsMounts', () async {
    final container = await makeContainer(api: FakeApi());
    final open = container.read(openThreadsProvider.notifier);
    open
      ..add('conv1')
      ..add('conv1')
      ..remove('conv1');
    expect(container.read(openThreadsProvider), {'conv1'});
    open.remove('conv1');
    expect(container.read(openThreadsProvider), isEmpty);
    open.remove('conv1');
    expect(container.read(openThreadsProvider), isEmpty);
  });
}
