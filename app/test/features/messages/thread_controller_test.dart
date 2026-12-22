import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/messages/messages_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

const _messages = '/conversations/conv1/messages';

void main() {
  late FakeApi api;
  late ProviderContainer container;

  Future<ThreadState> open() {
    container.listen(threadProvider('conv1'), (_, _) {});
    return container.read(threadProvider('conv1').future);
  }

  ThreadController controller() =>
      container.read(threadProvider('conv1').notifier);

  List<String> ids() => container
      .read(threadProvider('conv1'))
      .requireValue
      .messages
      .map((m) => m.id)
      .toList();

  setUp(() async {
    api = FakeApi();
    container = await makeContainer(api: api);
  });

  test('firstPageNewestLast', () async {
    api.on(
      'GET',
      _messages,
      (_) => FakeResponse.json(200, {
        'items': [
          messageJson(id: 'm3', sentAt: '2026-12-18T10:03:00Z'),
          messageJson(id: 'm2', sentAt: '2026-12-18T10:02:00Z'),
          messageJson(id: 'm1', sentAt: '2026-12-18T10:01:00Z'),
        ],
        'hasMore': false,
      }),
    );

    final state = await open();

    expect(state.messages.map((m) => m.id), ['m1', 'm2', 'm3']);
    expect(state.hasMore, isFalse);
    expect(state.loadingOlder, isFalse);
    expect(api.requests.single.queryParameters['size'], 50);
    expect(api.requests.single.queryParameters.containsKey('before'), isFalse);
  });

  test('loadOlderPassesBeforeAndPrepends', () async {
    api.on('GET', _messages, (r) {
      if (r.queryParameters['before'] == 'm2') {
        return FakeResponse.json(200, {
          'items': [
            messageJson(id: 'm1', sentAt: '2026-12-18T10:01:00Z'),
            messageJson(id: 'm0', sentAt: '2026-12-18T10:00:00Z'),
          ],
          'hasMore': false,
        });
      }
      return FakeResponse.json(200, {
        'items': [
          messageJson(id: 'm3', sentAt: '2026-12-18T10:03:00Z'),
          messageJson(id: 'm2', sentAt: '2026-12-18T10:02:00Z'),
        ],
        'hasMore': true,
      });
    });
    expect((await open()).hasMore, isTrue);

    await controller().loadOlder();

    expect(api.requests.last.queryParameters['before'], 'm2');
    expect(ids(), ['m0', 'm1', 'm2', 'm3']);
    final state = container.read(threadProvider('conv1')).requireValue;
    expect(state.hasMore, isFalse);
    expect(state.loadingOlder, isFalse);
  });

  test('ownMessageDedupedEitherOrder', () async {
    api.on(
      'GET',
      _messages,
      (_) => FakeResponse.json(200, {
        'items': [messageJson(id: 'm1')],
        'hasMore': false,
      }),
    );
    final sent = messageJson(
      id: 'm9',
      mine: true,
      body: 'Hi coach',
      sentAt: '2026-12-18T10:09:00Z',
    );
    api.on('POST', _messages, (_) => FakeResponse.json(201, sent));
    await open();

    // REST response first, then the push.
    final returned = await controller().send('Hi coach');
    expect(returned.id, 'm9');
    expect(api.requests.last.data, {'body': 'Hi coach'});
    controller().onLive(Message.fromJson(sent));
    expect(ids(), ['m1', 'm9']);

    // Push first, then the REST response.
    final second = messageJson(
      id: 'm10',
      mine: true,
      sentAt: '2026-12-18T10:10:00Z',
    );
    api.on('POST', _messages, (_) => FakeResponse.json(201, second));
    controller().onLive(Message.fromJson(second));
    await controller().send('Hello');
    expect(ids(), ['m1', 'm9', 'm10']);
  });

  test('onReadMarksOwnMessages', () async {
    api.on(
      'GET',
      _messages,
      (_) => FakeResponse.json(200, {
        'items': [
          messageJson(id: 'm3', mine: true, sentAt: '2026-12-18T10:05:00Z'),
          messageJson(id: 'm2', mine: false, sentAt: '2026-12-18T10:02:00Z'),
          messageJson(id: 'm1', mine: true, sentAt: '2026-12-18T10:00:00Z'),
        ],
        'hasMore': false,
      }),
    );
    await open();
    final readAt = DateTime.utc(2026, 12, 18, 10, 3);

    controller().onRead(readAt);

    final byId = {
      for (final m
          in container.read(threadProvider('conv1')).requireValue.messages)
        m.id: m.readAt,
    };
    expect(byId, {'m1': readAt, 'm2': null, 'm3': null});
  });
}
