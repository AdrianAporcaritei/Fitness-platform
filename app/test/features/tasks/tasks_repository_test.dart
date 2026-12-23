import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/errors/api_error.dart';
import 'package:ana_fit_lab/features/tasks/tasks_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

void main() {
  late FakeApi api;
  late ProviderContainer container;
  const path = '/clients/c1/tasks';
  const history = '$path/history';
  const request = TaskRequest(title: 'Walk');

  /// [count] done tasks, paged as the server does.
  void historyOf(int count) {
    final all = [
      for (var i = 0; i < count; i++) taskJson(id: 'h$i', status: 'DONE'),
    ];
    api.on(
      'GET',
      history,
      (r) => FakeResponse.json(
        200,
        taskPageJson(all, page: r.queryParameters['page'] as int),
      ),
    );
  }

  setUp(() async {
    api = FakeApi();
    api.on('GET', path, (_) => FakeResponse.json(200, [taskJson()]));
    historyOf(1);
    api.on('POST', path, (_) => FakeResponse.json(201, taskJson()));
    api.on('PUT', '$path/t1', (_) => FakeResponse.json(200, taskJson()));
    api.on(
      'POST',
      '$path/t1/cancel',
      (_) => FakeResponse.json(200, taskJson(status: 'CANCELLED')),
    );
    api.on(
      'PUT',
      '$path/t1/done',
      (_) => FakeResponse.json(200, taskJson(status: 'DONE')),
    );
    api.on('DELETE', '$path/t1/done', (_) {
      return FakeResponse.json(200, taskJson());
    });
    container = await makeContainer(api: api);
  });

  TasksRepository repo() => container.read(tasksRepositoryProvider);

  test('each method calls its operation', () async {
    expect((await repo().open('c1')).single.title, 'Book a blood test');
    expect((await repo().history('c1', 0)).items, hasLength(1));
    expect(api.requests.last.queryParameters['page'], 0);
    expect(api.requests.last.queryParameters['size'], 20);

    await repo().create('c1', request);
    expect((api.requests.last.data as Map)['title'], 'Walk');
    await repo().update('c1', 't1', request);
    expect((await repo().cancel('c1', 't1')).status, TaskStatus.cancelled);
    expect((await repo().complete('c1', 't1')).status, TaskStatus.done);
    expect((await repo().reopen('c1', 't1')).status, TaskStatus.open);

    expect(api.count('GET', path), 1);
    expect(api.count('GET', history), 1);
    expect(api.count('POST', path), 1);
    expect(api.count('PUT', '$path/t1'), 1);
    expect(api.count('POST', '$path/t1/cancel'), 1);
    expect(api.count('PUT', '$path/t1/done'), 1);
    expect(api.count('DELETE', '$path/t1/done'), 1);
  });

  test('failures are ApiErrors', () async {
    api.on('POST', path, (_) {
      return FakeResponse.problem(409, 'TOO_MANY_OPEN_TASKS');
    });
    await expectLater(
      repo().create('c1', request),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'TOO_MANY_OPEN_TASKS'),
      ),
    );
  });

  final actions = <String, Future<void> Function(TaskActions)>{
    'create': (a) => a.create('c1', request),
    'update': (a) => a.update('c1', 't1', request),
    'cancel': (a) => a.cancel('c1', 't1'),
    'complete': (a) => a.complete('c1', 't1'),
    'reopen': (a) => a.reopen('c1', 't1'),
  };

  for (final MapEntry(key: name, value: act) in actions.entries) {
    test('$name invalidates open and history', () async {
      container.listen(openTasksProvider('c1'), (_, _) {});
      container.listen(taskHistoryProvider('c1'), (_, _) {});
      await container.read(openTasksProvider('c1').future);
      await container.read(taskHistoryProvider('c1').future);

      await act(container.read(taskActionsProvider));
      await container.read(openTasksProvider('c1').future);
      await container.read(taskHistoryProvider('c1').future);

      expect(api.count('GET', path), 2);
      expect(api.count('GET', history), 2);
    });
  }

  group('history', () {
    final provider = taskHistoryProvider('c1');

    Future<TaskHistoryState> load() {
      container.listen(provider, (_, _) {});
      return container.read(provider.future);
    }

    TaskHistoryState state() => container.read(provider).requireValue;

    test('loadMore appends until the last page', () async {
      historyOf(25);
      final first = await load();
      expect(first.items, hasLength(20));
      expect(first.hasMore, isTrue);

      await container.read(provider.notifier).loadMore();
      expect(
        [for (final t in state().items) t.id],
        [for (var i = 0; i < 25; i++) 'h$i'],
      );
      expect(state().hasMore, isFalse);

      await container.read(provider.notifier).loadMore();
      expect(api.count('GET', history), 2);
    });

    test(
      'loadMore moves past a page that overlapped the loaded rows',
      () async {
        final all = [
          for (var i = 0; i < 45; i++) taskJson(id: 'h$i', status: 'DONE'),
        ];
        api.on(
          'GET',
          history,
          (r) => FakeResponse.json(
            200,
            taskPageJson(all, page: r.queryParameters['page'] as int),
          ),
        );
        await load();
        // Closed by the other side: every older task moves down one place.
        all.insert(0, taskJson(id: 'new', status: 'DONE'));

        await container.read(provider.notifier).loadMore();
        expect(state().items, hasLength(39));
        await container.read(provider.notifier).loadMore();

        expect(api.requests.last.queryParameters['page'], 2);
        expect(
          [for (final t in state().items) t.id],
          [for (var i = 0; i < 45; i++) 'h$i'],
        );
        expect(state().hasMore, isFalse);
      },
    );

    test('a single page has no more', () async {
      expect((await load()).hasMore, isFalse);
    });

    test(
      'a failed loadMore keeps the loaded rows and can be retried',
      () async {
        historyOf(25);
        await load();
        api.on('GET', history, (_) => FakeResponse.networkError());

        await expectLater(
          container.read(provider.notifier).loadMore(),
          throwsA(isA<ApiError>()),
        );
        expect(state().items, hasLength(20));
        expect(state().hasMore, isTrue);

        historyOf(25);
        await container.read(provider.notifier).loadMore();
        expect(state().items, hasLength(25));
      },
    );
  });
}
