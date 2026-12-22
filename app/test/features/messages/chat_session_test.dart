import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/auth/auth_controller.dart';
import 'package:ana_fit_lab/core/routing/router.dart';
import 'package:ana_fit_lab/features/messages/chat_session.dart';
import 'package:ana_fit_lab/features/messages/chat_socket.dart';
import 'package:ana_fit_lab/features/messages/messages_repository.dart';

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fake_chat_socket.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../coach/coach_test_support.dart';

const _messages = '/conversations/conv1/messages';
const _read = '/conversations/conv1/read';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late FakeApi api;
  late FakeChatSocket socket;
  late ProviderContainer container;

  /// Walks the app lifecycle through valid transitions.
  void lifecycle(List<AppLifecycleState> states) {
    for (final s in states) {
      binding.handleAppLifecycleStateChanged(s);
    }
  }

  Future<void> signIn(String role) => container
      .read(authControllerProvider.notifier)
      .applySession(
        TokenResponse.fromJson(
          tokenJson(
            user: userJson(role: role),
            now: testNow,
          ),
        ),
      );

  Future<void> openThread() async {
    container.listen(threadProvider('conv1'), (_, _) {});
    await container.read(threadProvider('conv1').future);
    container.read(openThreadsProvider.notifier).add('conv1');
  }

  List<String> threadIds() => container
      .read(threadProvider('conv1'))
      .requireValue
      .messages
      .map((m) => m.id)
      .toList();

  Message incoming(String id) =>
      Message.fromJson(messageJson(id: id, sentAt: '2026-12-18T10:05:00Z'));

  setUp(() async {
    api = FakeApi();
    socket = FakeChatSocket();
    api.on(
      'GET',
      _messages,
      (_) => FakeResponse.json(200, {
        'items': [messageJson(id: 'm1')],
        'hasMore': false,
      }),
    );
    api.on('POST', _read, (_) => FakeResponse.empty(204));
    api.on('POST', '/auth/logout', (_) => FakeResponse.empty(204));
    container = await makeContainer(api: api, chatSocket: socket);
    container.listen(chatSessionProvider, (_, _) {});
  });

  tearDown(() {
    switch (binding.lifecycleState) {
      case AppLifecycleState.hidden:
        lifecycle([AppLifecycleState.inactive, AppLifecycleState.resumed]);
      case AppLifecycleState.inactive:
        lifecycle([AppLifecycleState.resumed]);
      default:
    }
  });

  test('connectsOnSignInDisconnectsOnSignOut', () async {
    expect(socket.connectCalls, 0);

    await signIn('COACH');
    await pumpEventQueue();
    expect(socket.connectCalls, 1);
    expect(await socket.tokenSource!(), 'access-1');

    await container.read(authControllerProvider.notifier).logout();
    await pumpEventQueue();
    expect(socket.disconnectCalls, 1);
    expect(socket.connectCalls, 1);
  });

  test('liveMessageForOpenThreadAppendsAndMarksRead', () async {
    await signIn('CLIENT');
    await openThread();
    container.listen(conversationsProvider, (_, _) {});
    await container.read(conversationsProvider.future);
    expect(api.count('GET', '/conversations'), 1);

    socket.emit(ChatMessageEvent('conv1', incoming('m2')));
    await pumpEventQueue();

    expect(threadIds(), ['m1', 'm2']);
    expect(api.count('POST', _read), 1);
    // The list preview and order follow the new message.
    expect(api.count('GET', '/conversations'), 2);
  });

  test('liveMessageDuringFirstLoadKept', () async {
    await signIn('CLIENT');
    final page = Completer<FakeResponse>();
    api.on('GET', _messages, (_) => page.future);
    container.listen(threadProvider('conv1'), (_, _) {});
    container.read(openThreadsProvider.notifier).add('conv1');
    await pumpEventQueue();

    socket.emit(ChatMessageEvent('conv1', incoming('m2')));
    await pumpEventQueue();
    page.complete(
      FakeResponse.json(200, {
        'items': [messageJson(id: 'm1')],
        'hasMore': false,
      }),
    );
    await container.read(threadProvider('conv1').future);

    expect(threadIds(), ['m1', 'm2']);
  });

  test('inactiveStillMarksRead', () async {
    await signIn('CLIENT');
    await openThread();

    lifecycle([AppLifecycleState.inactive]);
    socket.emit(ChatMessageEvent('conv1', incoming('m2')));
    await pumpEventQueue();

    expect(api.count('POST', _read), 1);
  });

  test('resumeWithoutDeferredSendsNothing', () async {
    await signIn('CLIENT');
    await openThread();

    lifecycle([AppLifecycleState.inactive, AppLifecycleState.hidden]);
    lifecycle([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await pumpEventQueue();

    expect(api.count('POST', _read), 0);
  });

  test('connectionProviderTracksSocket', () async {
    expect(container.read(chatConnectionProvider), ChatConnection.disconnected);

    socket.setConnection(ChatConnection.connecting);
    await pumpEventQueue();
    expect(container.read(chatConnectionProvider), ChatConnection.connecting);

    socket.setConnection(ChatConnection.connected);
    await pumpEventQueue();
    expect(container.read(chatConnectionProvider), ChatConnection.connected);

    socket.setConnection(ChatConnection.disconnected);
    await pumpEventQueue();
    expect(container.read(chatConnectionProvider), ChatConnection.disconnected);
  });

  test('liveMessageForOtherConversationInvalidatesList', () async {
    await signIn('COACH');
    await openThread();
    container.listen(conversationsProvider, (_, _) {});
    await container.read(conversationsProvider.future);
    expect(api.count('GET', '/conversations'), 1);

    socket.emit(ChatMessageEvent('conv2', incoming('x1')));
    await pumpEventQueue();
    await container.read(conversationsProvider.future);

    expect(api.count('GET', '/conversations'), 2);
    expect(api.count('POST', '/conversations/conv2/read'), 0);
    expect(api.count('POST', _read), 0);
    expect(threadIds(), ['m1']);
  });

  test('hiddenTabDefersRead', () async {
    await signIn('CLIENT');
    await openThread();

    lifecycle([AppLifecycleState.inactive, AppLifecycleState.hidden]);
    socket.emit(ChatMessageEvent('conv1', incoming('m2')));
    await pumpEventQueue();
    expect(threadIds(), ['m1', 'm2']);
    expect(api.count('POST', _read), 0);

    lifecycle([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await pumpEventQueue();
    expect(api.count('POST', _read), 1);
  });

  test('reconnectReloads', () async {
    await signIn('COACH');
    await openThread();
    container.listen(conversationsProvider, (_, _) {});
    await container.read(conversationsProvider.future);
    container.listen(unreadMessageCountProvider, (_, _) {});
    await container.read(unreadMessageCountProvider.future);

    socket.setConnection(ChatConnection.connecting);
    socket.setConnection(ChatConnection.connected);
    await pumpEventQueue();
    expect(api.count('GET', '/conversations'), 2);
    expect(api.count('GET', '/conversations/unread-count'), 2);
    expect(api.count('GET', _messages), 2);

    socket.setConnection(ChatConnection.disconnected);
    socket.setConnection(ChatConnection.connecting);
    socket.setConnection(ChatConnection.connected);
    await pumpEventQueue();
    expect(api.count('GET', '/conversations'), 3);
    expect(api.count('GET', '/conversations/unread-count'), 3);
    expect(api.count('GET', _messages), 3);
  });

  test('deletedConversationRefreshesListAndBadge', () async {
    await signIn('COACH');
    container.listen(conversationsProvider, (_, _) {});
    await container.read(conversationsProvider.future);
    container.listen(unreadMessageCountProvider, (_, _) {});
    await container.read(unreadMessageCountProvider.future);

    socket.emit(const ChatConversationDeletedEvent('conv1'));
    await pumpEventQueue();

    expect(api.count('GET', '/conversations'), 2);
    expect(api.count('GET', '/conversations/unread-count'), 2);
  });

  /// The coach app opened at [location], then `conv1` deleted by its client:
  /// returns where the coach ends up.
  Future<String> locationAfterDeletion(
    WidgetTester t,
    String location, {
    Size? size,
  }) async {
    final socket = FakeChatSocket();
    await pumpCoach(
      t,
      location: location,
      size: size,
      chatSocket: socket,
      setup: (api) {
        api.on('GET', '/conversations', (_) => FakeResponse.json(200, []));
        api.on(
          'GET',
          '/conversations/unread-count',
          (_) => FakeResponse.json(200, {'count': 0}),
        );
      },
    );
    expect(currentLocation(t), location);

    socket.emit(const ChatConversationDeletedEvent('conv1'));
    await t.pumpAndSettle();
    return currentLocation(t);
  }

  for (final (name, size, location) in [
    ('Narrow', const Size(390, 800), Routes.coachMessage('conv1')),
    ('Wide', null, Routes.coachMessagesSelected('conv1')),
  ]) {
    testWidgets('deletedOpenConversationNavigatesToList$name', (t) async {
      expect(
        await locationAfterDeletion(t, location, size: size),
        Routes.coachMessages,
      );
    });
  }

  for (final (name, size, location) in [
    ('Narrow', const Size(390, 800), Routes.coachMessage('conv2')),
    ('Wide', null, Routes.coachMessagesSelected('conv2')),
    ('OtherPage', null, Routes.coachDashboard),
  ]) {
    testWidgets('deletedConversationNotOpenStays$name', (t) async {
      expect(await locationAfterDeletion(t, location, size: size), location);
    });
  }

  test('unreadCountResetsOnUserSwitch', () async {
    var count = 3;
    api.on(
      'GET',
      '/conversations/unread-count',
      (_) => FakeResponse.json(200, {'count': count}),
    );
    await signIn('COACH');
    container.listen(unreadMessageCountProvider, (_, _) {});
    expect(await container.read(unreadMessageCountProvider.future), 3);

    // Another user in the same tab, the socket never connecting.
    await container.read(authControllerProvider.notifier).logout();
    count = 0;
    await container
        .read(authControllerProvider.notifier)
        .applySession(
          TokenResponse.fromJson(
            tokenJson(
              user: userJson(role: 'CLIENT')
                ..['id'] = '22222222-2222-2222-2222-222222222222',
              now: testNow,
            ),
          ),
        );
    await pumpEventQueue();
    expect(container.read(unreadMessageCountProvider).value, 0);
    expect(api.count('GET', '/conversations/unread-count'), 2);
  });

  test('adminDoesNotConnect', () async {
    await signIn('ADMIN');
    await pumpEventQueue();
    expect(socket.connectCalls, 0);
  });

  test('stompUrlFromApiBaseUrl', () {
    expect(
      stompUrlFor('http://localhost:8080/api/v1'),
      'ws://localhost:8080/ws',
    );
    expect(
      stompUrlFor('https://api.example.com/api/v1'),
      'wss://api.example.com/ws',
    );
  });
}
