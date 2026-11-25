import 'dart:convert';

import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/features/nutrition/targets/nutrition_targets_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

void main() {
  late FakeApi api;
  late NutritionTargetsRepository repo;
  const path = '/clients/c1/nutrition-targets';

  setUp(() async {
    api = FakeApi();
    api.on('GET', path, (_) => FakeResponse.json(200, [nutritionTargetJson()]));
    api.on(
      'POST',
      '$path/preview',
      (_) => FakeResponse.json(200, nutritionCalculationJson()),
    );
    api.on(
      'POST',
      path,
      (_) => FakeResponse.json(
        201,
        nutritionTargetJson(origin: 'MANUAL_OVERRIDE'),
      ),
    );
    final container = await makeContainer(api: api);
    repo = container.read(nutritionTargetsRepositoryProvider);
  });

  test('listGetsTargets', () async {
    final items = await repo.list('c1');
    expect(items.single.kcal, 2100);
    expect(api.requests.single.method, 'GET');
  });

  test('previewPostsToPreview', () async {
    final calc = await repo.preview('c1', const NutritionCalculationRequest());
    expect(calc.kcal, 2100);
    expect(api.requests.single.method, 'POST');
    expect(api.requests.single.path, endsWith('$path/preview'));
  });

  test('createPostsTarget', () async {
    final target = await repo.create(
      'c1',
      const NutritionTargetRequest(
        kcal: 2000,
        proteinG: 140,
        carbsG: 200,
        fatG: 60,
      ),
    );
    expect(target.origin, NutritionTargetOrigin.manualOverride);
    final request = api.requests.single;
    expect(request.method, 'POST');
    expect(request.path, endsWith(path));
    expect(jsonDecode(jsonEncode(request.data))['kcal'], 2000);
  });
}
