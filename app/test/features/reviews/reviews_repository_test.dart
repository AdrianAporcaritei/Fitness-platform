import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/errors/api_error.dart';
import 'package:ana_fit_lab/features/reviews/reviews_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

void main() {
  late FakeApi api;
  late ReviewsRepository repo;
  const path = '/clients/c1/weekly-reviews';

  setUp(() async {
    api = FakeApi();
    api.on(
      'GET',
      path,
      (_) => FakeResponse.json(
        200,
        weeklyReviewPageJson(items: [weeklyReviewJson()]),
      ),
    );
    final container = await makeContainer(api: api);
    repo = container.read(reviewsRepositoryProvider);
  });

  test('repositoryPassesPaging', () async {
    final page = await repo.list('c1', page: 2, size: 5);
    expect(page.items, hasLength(1));
    expect(page.currentWeekStart, DateTime(2026, 12, 14));
    expect(api.requests.single.queryParameters['page'], 2);
    expect(api.requests.single.queryParameters['size'], 5);

    api.requests.clear();
    await repo.list('c1');
    expect(api.requests.single.queryParameters['page'], 0);
    expect(api.requests.single.queryParameters['size'], 20);
  });

  test('failuresAreApiErrors', () async {
    api.on(
      'POST',
      path,
      (_) =>
          FakeResponse.problem(409, 'WEEKLY_REVIEW_EXISTS', existingId: 'r9'),
    );
    await expectLater(
      repo.create(
        'c1',
        CreateWeeklyReviewRequest(
          weekStart: DateTime(2026, 12, 7),
          rating: 3,
          message: 'x',
        ),
      ),
      throwsA(
        isA<ApiError>()
            .having((e) => e.code, 'code', 'WEEKLY_REVIEW_EXISTS')
            .having((e) => e.existingId, 'existingId', 'r9'),
      ),
    );
  });
}
