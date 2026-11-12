import 'package:ana_fit_lab/features/progress/progress_metrics.dart';
import 'package:ana_fit_lab/features/progress/progress_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

void main() {
  late FakeApi api;
  late ProgressRepository repo;
  const path = '/clients/c1/measurements';

  setUp(() async {
    api = FakeApi();
    api.on(
      'GET',
      path,
      (_) => FakeResponse.json(200, measurementListJson([measurementJson()])),
    );
    final container = await makeContainer(api: api);
    repo = container.read(progressRepositoryProvider);
  });

  test('listSendsFrom', () async {
    final today = DateTime(2026, 11, 9);
    final items = await repo.list(
      'c1',
      from: ProgressRange.sixMonths.from(today),
    );
    expect(items, hasLength(1));
    expect(api.requests.single.queryParameters['from'], '2026-05-09');

    api.requests.clear();
    await repo.list('c1', from: ProgressRange.all.from(today));
    expect(api.requests.single.queryParameters.containsKey('from'), isFalse);
  });
}
