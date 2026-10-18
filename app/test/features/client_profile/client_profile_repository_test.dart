import 'package:ana_fit_lab/core/errors/api_error.dart';
import 'package:ana_fit_lab/features/client_profile/client_profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';

void main() {
  late FakeApi api;
  late ProviderContainer container;

  setUp(() async {
    api = FakeApi();
    container = await makeContainer(api: api);
  });

  test('profile returns null when not completed', () async {
    api.on(
      'GET',
      '/clients/c1/profile',
      (_) => FakeResponse.problem(404, 'CLIENT_PROFILE_NOT_FOUND'),
    );
    final repo = container.read(clientProfileRepositoryProvider);
    expect(await repo.profile('c1'), isNull);
  });

  test('profile rethrows other errors', () async {
    api.on(
      'GET',
      '/clients/c1/profile',
      (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
    );
    final repo = container.read(clientProfileRepositoryProvider);
    await expectLater(
      repo.profile('c1'),
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', 'CLIENT_NOT_FOUND'),
      ),
    );
  });
}
