import 'package:ana_fit_lab/core/api/generated/export.dart' hide MealPlanPage;
import 'package:ana_fit_lab/core/errors/api_error.dart';
import 'package:ana_fit_lab/core/errors/error_messages.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/diary/diary_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';

void main() {
  Future<(FakeApi, DiaryRepository)> setup(String method, String path) async {
    final api = FakeApi();
    final container = await makeContainer(api: api);
    api.on(method, path, (_) => FakeResponse.json(200, diaryDayJson()));
    return (api, container.read(diaryRepositoryProvider));
  }

  test('day GETs the day with a yyyy-MM-dd date', () async {
    final (api, repo) = await setup('GET', '/clients/c1/diary/2026-12-02');
    final day = await repo.day('c1', DateTime(2026, 12, 2));
    expect(day.today, DateTime(2026, 12, 2));
    expect(api.requests.single.path, endsWith('/clients/c1/diary/2026-12-02'));
  });

  test('range sends from and to, or nothing', () async {
    final api = FakeApi();
    final container = await makeContainer(api: api);
    api.on(
      'GET',
      '/clients/c1/diary',
      (_) => FakeResponse.json(200, {
        'from': '2026-11-30',
        'to': '2026-12-06',
        'days': [],
      }),
    );
    final repo = container.read(diaryRepositoryProvider);
    await repo.range('c1');
    await repo.range(
      'c1',
      from: DateTime(2026, 11, 30),
      to: DateTime(2026, 12, 6),
    );
    final q = api.requests.map((r) => r.queryParameters).toList();
    expect(q[0], isEmpty);
    expect(q[1], {'from': '2026-11-30', 'to': '2026-12-06'});
  });

  test('setEaten PUTs eaten to the meal', () async {
    final (api, repo) = await setup(
      'PUT',
      '/clients/c1/meal-days/2026-12-02/meals/m1/eaten',
    );
    await repo.setEaten('c1', DateTime(2026, 12, 2), 'm1', true);
    expect(api.requests.single.method, 'PUT');
    expect(api.requests.single.data, {'eaten': true});
  });

  test('addEntry POSTs the body to the day entries', () async {
    final (api, repo) = await setup(
      'POST',
      '/clients/c1/diary/2026-12-02/entries',
    );
    await repo.addEntry(
      'c1',
      DateTime(2026, 12, 2),
      const DiaryEntryRequest(
        mealType: MealType.snack,
        foodId: 'f1',
        quantityG: 150,
      ),
    );
    expect(api.requests.single.method, 'POST');
    expect(api.requests.single.data['foodId'], 'f1');
    expect(api.requests.single.data['mealType'], 'SNACK');
  });

  test('patchEntry PATCHes the entry', () async {
    final (api, repo) = await setup(
      'PATCH',
      '/clients/c1/diary/2026-12-02/entries/e1',
    );
    await repo.patchEntry(
      'c1',
      DateTime(2026, 12, 2),
      'e1',
      const DiaryEntryPatchRequest(quantityG: 90),
    );
    expect(api.requests.single.method, 'PATCH');
    expect(api.requests.single.data['quantityG'], 90);
  });

  test('deleteEntry DELETEs the entry', () async {
    final (api, repo) = await setup(
      'DELETE',
      '/clients/c1/diary/2026-12-02/entries/e1',
    );
    await repo.deleteEntry('c1', DateTime(2026, 12, 2), 'e1');
    expect(api.requests.single.method, 'DELETE');
    expect(
      api.requests.single.path,
      endsWith('/clients/c1/diary/2026-12-02/entries/e1'),
    );
  });

  test('saveNotes PUTs the notes, null clears', () async {
    final (api, repo) = await setup(
      'PUT',
      '/clients/c1/diary/2026-12-02/notes',
    );
    await repo.saveNotes('c1', DateTime(2026, 12, 2), 'Felt good');
    await repo.saveNotes('c1', DateTime(2026, 12, 2), null);
    expect(api.requests[0].data, {'notes': 'Felt good'});
    expect(api.requests[1].data, {'notes': null});
  });

  test('a failure is thrown as ApiError', () async {
    final api = FakeApi();
    final container = await makeContainer(api: api);
    api.on(
      'GET',
      '/clients/c1/diary/2026-12-02',
      (_) => FakeResponse.problem(404, 'CLIENT_NOT_FOUND'),
    );
    await expectLater(
      container.read(diaryRepositoryProvider).day('c1', DateTime(2026, 12, 2)),
      throwsA(isA<ApiError>()),
    );
  });

  test('the four diary error codes have EN and RO texts', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ro = lookupAppLocalizations(const Locale('ro'));
    const expected = {
      'DAY_NOT_LOGGABLE': (
        "This day can't be logged.",
        'Această zi nu mai poate fi completată.',
      ),
      'DIARY_DAY_FULL': (
        'This day already has 60 extras.',
        'Ziua are deja 60 de extra.',
      ),
      'DIARY_ENTRY_LOCKED': (
        "This food or recipe is no longer available, so its amount can't change.",
        'Alimentul sau rețeta nu mai e disponibilă, deci cantitatea nu se mai poate schimba.',
      ),
      'DIARY_ENTRY_NOT_FOUND': (
        'This entry no longer exists.',
        'Această intrare nu mai există.',
      ),
    };
    expected.forEach((code, texts) {
      expect(knownErrorCodes, contains(code));
      expect(errorMessage(en, ApiError(code: code)), texts.$1);
      expect(errorMessage(ro, ApiError(code: code)), texts.$2);
    });
  });
}
