import 'dart:async';

import 'package:ana_fit_lab/core/ui/status_badge.dart';
import 'package:ana_fit_lab/features/nutrition/diary/diary_day_screen.dart';
import 'package:ana_fit_lab/features/reviews/nutrition_feedback_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../nutrition/client_meal_day_support.dart';
import '../nutrition/diary_day_support.dart';

const _client = 'c1';
const _today = '2026-11-18';
const _reviews = '/clients/$_client/nutrition-day-reviews';

/// Pumps the diary day screen of [_today] with the feedback GET answered by
/// [feedback]; tapping a day in the week strip switches the date.
Future<FakeApi> _pump(
  WidgetTester t, {
  required FakeHandler feedback,
  bool asCoach = true,
  String locale = 'en',
  Size size = const Size(800, 1400),
  void Function(FakeApi api)? handlers,
}) async {
  final api = FakeApi();
  api.on(
    'GET',
    '/clients/$_client/meal-days',
    (_) => FakeResponse.json(200, mealDayRangeJson()),
  );
  onDiaryDays(
    api,
    _client,
    (r) => FakeResponse.json(
      200,
      diaryDayJson(date: r.uri.path.split('/').last, today: _today),
    ),
  );
  api.on('GET', _reviews, feedback);
  handlers?.call(api);
  var date = DateTime.parse(_today);
  await pumpMealDayWidget(
    t,
    StatefulBuilder(
      builder: (context, setState) => DiaryDayScreen(
        clientId: _client,
        date: date,
        asCoach: asCoach,
        onDateChanged: (d) => setState(() => date = d),
      ),
    ),
    api: api,
    locale: locale,
    size: size,
  );
  return api;
}

FakeHandler _answer({
  List<Map<String, dynamic>> items = const [],
  bool canWrite = false,
}) =>
    (r) => FakeResponse.json(
      200,
      nutritionDayReviewsJson(
        date: '${r.queryParameters['date']}',
        items: items,
        canWrite: canWrite,
      ),
    );

/// The GET answers the day's own review once a PUT saved it, none after a
/// DELETE.
FakeHandler _stateful(FakeApi api, {Map<String, dynamic>? initial}) {
  var mine = initial;
  return (r) {
    final last = api.requests.lastWhere(
      (q) => q.method != 'GET',
      orElse: () => r,
    );
    if (last.method == 'PUT') {
      final body = last.data as Map;
      mine = nutritionDayReviewJson(
        verdict: body['verdict'] as String,
        message: body['message'] as String?,
      );
    } else if (last.method == 'DELETE') {
      mine = null;
    }
    return FakeResponse.json(
      200,
      nutritionDayReviewsJson(
        date: '${r.queryParameters['date']}',
        items: [?mine],
        canWrite: true,
      ),
    );
  };
}

Finder _inCard(Finder f) =>
    find.descendant(of: find.byType(NutritionFeedbackCard), matching: f);

Finder get _title => _inCard(find.text('Coach feedback'));

Finder get _save => _inCard(find.widgetWithText(FilledButton, 'Save feedback'));

Finder get _note => _inCard(find.byType(TextField));

Finder get _menu =>
    _inCard(find.byWidgetPredicate((w) => w is PopupMenuButton));

ChoiceChip _chip(WidgetTester t, String label) =>
    t.widget<ChoiceChip>(_inCard(find.widgetWithText(ChoiceChip, label)));

Map _body(FakeApi api) =>
    api.requests.lastWhere((r) => r.method == 'PUT').data as Map;

void _putOk(FakeApi api) => api.on('PUT', '$_reviews/$_today', (r) {
  final body = r.data as Map;
  return FakeResponse.json(
    200,
    nutritionDayReviewJson(
      verdict: body['verdict'] as String,
      message: body['message'] as String?,
    ),
  );
});

Future<void> _openMenuItem(WidgetTester t, String item) async {
  await t.tap(_menu);
  await t.pumpAndSettle();
  await t.tap(find.text(item).last);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('coachEmptyShowsFormAndSaves', (t) async {
    final api = await _pump(
      t,
      feedback: _answer(),
      handlers: (api) {
        api.on('GET', _reviews, _stateful(api));
        _putOk(api);
      },
    );
    expect(_title, findsOneWidget);
    // The card sits right under the day's totals and asks for the day.
    final get = api.requests.lastWhere((r) => r.uri.path.endsWith(_reviews));
    expect(get.uri.queryParameters['date'], _today);
    expect(t.widget<FilledButton>(_save).onPressed, isNull);

    await t.tap(_inCard(find.text('On track')));
    await t.pump();
    expect(_chip(t, 'On track').selected, isTrue);
    expect(t.widget<FilledButton>(_save).onPressed, isNotNull);
    await t.tap(_save);
    await t.pumpAndSettle();

    expect(api.count('PUT', '$_reviews/$_today'), 1);
    expect(_body(api), {'verdict': 'ON_TRACK', 'message': null});
    final badge = t.widget<StatusBadge>(_inCard(find.byType(StatusBadge)));
    expect(badge.label, 'On track');
    expect(badge.kind, StatusKind.success);
    expect(_save, findsNothing);
  });

  testWidgets('coachSavesTrimmedNote', (t) async {
    final api = await _pump(
      t,
      feedback: _answer(),
      handlers: (api) {
        api.on('GET', _reviews, _stateful(api));
        _putOk(api);
      },
    );
    await t.tap(_inCard(find.text('Partly')));
    await t.enterText(_note, '  More veg at dinner.  ');
    await t.pump();
    expect(_inCard(find.text('23/2000')), findsOneWidget);
    await t.tap(_save);
    await t.pumpAndSettle();

    expect(_body(api), {'verdict': 'PARTLY', 'message': 'More veg at dinner.'});
    expect(_inCard(find.text('More veg at dinner.')), findsOneWidget);
    expect(
      t.widget<StatusBadge>(_inCard(find.byType(StatusBadge))).kind,
      StatusKind.warning,
    );
  });

  testWidgets('ownReviewShowsBadgeAndMenu', (t) async {
    await _pump(
      t,
      feedback: _answer(
        canWrite: true,
        items: [
          nutritionDayReviewJson(
            verdict: 'OFF_TRACK',
            message: 'Skipped meals.',
          ),
        ],
      ),
    );
    final badge = t.widget<StatusBadge>(_inCard(find.byType(StatusBadge)));
    expect(badge.label, 'Off track');
    expect(badge.kind, StatusKind.error);
    expect(_inCard(find.text('Skipped meals.')), findsOneWidget);
    expect(_menu, findsOneWidget);
    expect(_save, findsNothing);
    // My own feedback: no "By".
    expect(_inCard(find.textContaining('By ')), findsNothing);
  });

  testWidgets('editPrefillsForm', (t) async {
    final api = await _pump(
      t,
      feedback: _answer(),
      handlers: (api) {
        api.on(
          'GET',
          _reviews,
          _stateful(
            api,
            initial: nutritionDayReviewJson(
              verdict: 'PARTLY',
              message: 'Too many snacks.',
            ),
          ),
        );
        _putOk(api);
      },
    );
    await _openMenuItem(t, 'Edit');

    expect(_chip(t, 'Partly').selected, isTrue);
    expect(_chip(t, 'On track').selected, isFalse);
    expect(t.widget<TextField>(_note).controller!.text, 'Too many snacks.');
    expect(_inCard(find.byType(StatusBadge)), findsNothing);

    await t.tap(_inCard(find.text('Off track')));
    await t.pump();
    await t.tap(_save);
    await t.pumpAndSettle();

    expect(_body(api), {'verdict': 'OFF_TRACK', 'message': 'Too many snacks.'});
    expect(
      t.widget<StatusBadge>(_inCard(find.byType(StatusBadge))).label,
      'Off track',
    );
    expect(_save, findsNothing);
  });

  testWidgets('editCancelKeepsReview', (t) async {
    final api = await _pump(
      t,
      feedback: _answer(
        canWrite: true,
        items: [nutritionDayReviewJson(message: 'Nice.')],
      ),
    );
    await _openMenuItem(t, 'Edit');
    await t.tap(_inCard(find.text('Cancel')));
    await t.pumpAndSettle();
    expect(_save, findsNothing);
    expect(_inCard(find.text('Nice.')), findsOneWidget);
    expect(api.count('PUT', '$_reviews/$_today'), 0);
  });

  testWidgets('deleteAsksThenDeletes', (t) async {
    final api = await _pump(
      t,
      feedback: _answer(),
      handlers: (api) {
        api.on(
          'GET',
          _reviews,
          _stateful(api, initial: nutritionDayReviewJson()),
        );
        api.on('DELETE', '$_reviews/$_today', (_) => FakeResponse.empty(204));
      },
    );
    await _openMenuItem(t, 'Delete');
    expect(find.text('Delete feedback?'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '$_reviews/$_today'), 0);
    expect(_inCard(find.byType(StatusBadge)), findsOneWidget);

    await _openMenuItem(t, 'Delete');
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '$_reviews/$_today'), 1);
    // Gone: back to the empty form.
    expect(_inCard(find.byType(StatusBadge)), findsNothing);
    expect(_save, findsOneWidget);
  });

  testWidgets('deleteThenSwitchDayDoesNotThrow', (t) async {
    final pending = Completer<FakeResponse>();
    await _pump(
      t,
      feedback: _answer(),
      handlers: (api) {
        api.on(
          'GET',
          _reviews,
          _stateful(api, initial: nutritionDayReviewJson()),
        );
        api.on('DELETE', '$_reviews/$_today', (_) => pending.future);
      },
    );
    await _openMenuItem(t, 'Delete');
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pump();

    // The coach moves to another day while the DELETE is in flight.
    await t.tap(find.byKey(const Key('week-day-2026-11-17')));
    await t.pumpAndSettle();
    pending.complete(FakeResponse.empty(204));
    await t.pumpAndSettle();

    expect(t.takeException(), isNull);
  });

  testWidgets('noFormWhenCannotWrite', (t) async {
    await _pump(t, feedback: _answer());
    expect(find.byType(NutritionFeedbackCard), findsOneWidget);
    expect(_title, findsNothing);
    expect(find.text('Save feedback'), findsNothing);
  });

  testWidgets('readOnlyOwnReviewWhenCannotWrite', (t) async {
    await _pump(
      t,
      feedback: _answer(items: [nutritionDayReviewJson(canEdit: false)]),
    );
    expect(_title, findsOneWidget);
    expect(_inCard(find.byType(StatusBadge)), findsOneWidget);
    expect(_menu, findsNothing);
    expect(_save, findsNothing);
  });

  testWidgets('otherCoachShownWithName', (t) async {
    await _pump(
      t,
      feedback: _answer(
        canWrite: true,
        items: [
          nutritionDayReviewJson(
            canEdit: false,
            coach: authorJson(id: 'c-old', firstName: 'Ion', lastName: 'Rus'),
          ),
        ],
      ),
    );
    expect(_inCard(find.text('By Ion Rus')), findsOneWidget);
    expect(_inCard(find.text('Good protein today.')), findsOneWidget);
    expect(_menu, findsNothing);
    // No feedback of mine yet: the form is there too.
    expect(_save, findsOneWidget);
  });

  testWidgets('switchingDayReloadsCard', (t) async {
    final api = await _pump(t, feedback: _answer(canWrite: true));
    await t.tap(_inCard(find.text('On track')));
    await t.enterText(_note, 'Draft');
    await t.pump();

    await t.tap(find.byKey(const Key('week-day-2026-11-17')));
    await t.pumpAndSettle();

    expect(api.requests.where((r) => r.method == 'PUT'), isEmpty);
    final dates = api.requests
        .where((r) => r.uri.path.endsWith(_reviews))
        .map((r) => r.uri.queryParameters['date']);
    expect(dates.last, '2026-11-17');
    // A fresh form for the new day.
    expect(_chip(t, 'On track').selected, isFalse);
    expect(t.widget<TextField>(_note).controller!.text, isEmpty);
  });

  testWidgets('noteFieldErrorShownOthersInSnack', (t) async {
    var calls = 0;
    final api = await _pump(
      t,
      feedback: _answer(canWrite: true),
      handlers: (api) => api.on('PUT', '$_reviews/$_today', (_) {
        calls++;
        return calls == 1
            ? FakeResponse.problem(
                400,
                'VALIDATION_FAILED',
                errors: [
                  {'field': 'message', 'code': 'TOO_LONG'},
                ],
              )
            : FakeResponse.problem(400, 'DAY_IN_FUTURE');
      }),
    );
    await t.tap(_inCard(find.text('On track')));
    await t.enterText(_note, 'x');
    await t.pump();
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(t.widget<TextField>(_note).decoration!.errorText, isNotNull);

    await t.tap(_save);
    await t.pumpAndSettle();
    expect(find.text("This day hasn't come yet."), findsOneWidget);
    expect(api.count('PUT', '$_reviews/$_today'), 2);
  });

  testWidgets('clientCardHiddenWithoutFeedback', (t) async {
    final pending = Completer<FakeResponse>();
    final api = FakeApi();
    api.on(
      'GET',
      '/clients/$_client/meal-days',
      (_) => FakeResponse.json(200, mealDayRangeJson()),
    );
    onDiaryDays(
      api,
      _client,
      (r) => FakeResponse.json(
        200,
        diaryDayJson(date: r.uri.path.split('/').last, today: _today),
      ),
    );
    api.on('GET', _reviews, (_) => pending.future);
    await pumpMealDayWidget(
      t,
      DiaryDayScreen(
        clientId: _client,
        date: DateTime.parse(_today),
        asCoach: false,
        onDateChanged: (_) {},
      ),
      api: api,
      size: const Size(800, 1400),
    );
    // Loading: nothing, not even a spinner.
    expect(_title, findsNothing);
    expect(_inCard(find.byType(CircularProgressIndicator)), findsNothing);

    pending.complete(
      FakeResponse.json(200, nutritionDayReviewsJson(date: _today)),
    );
    await t.pumpAndSettle();
    expect(_title, findsNothing);
  });

  testWidgets('clientSeesFeedbackReadOnly', (t) async {
    await _pump(
      t,
      asCoach: false,
      feedback: _answer(items: [nutritionDayReviewJson(canEdit: false)]),
    );
    expect(_title, findsOneWidget);
    expect(
      t.widget<StatusBadge>(_inCard(find.byType(StatusBadge))).label,
      'On track',
    );
    expect(_inCard(find.text('By Ana Pop')), findsOneWidget);
    expect(_inCard(find.text('Good protein today.')), findsOneWidget);
    expect(_menu, findsNothing);
    expect(_save, findsNothing);
  });

  testWidgets('fitsAt390', (t) async {
    await _pump(
      t,
      locale: 'ro',
      size: const Size(390, 1600),
      feedback: _answer(
        canWrite: true,
        items: [
          nutritionDayReviewJson(
            verdict: 'OFF_TRACK',
            canEdit: false,
            message: List.filled(40, 'prea multe gustări').join(' '),
            coach: authorJson(
              id: 'c-old',
              firstName: 'Ionela-Alexandra',
              lastName: 'Constantinescu-Dumitrescu',
            ),
          ),
        ],
      ),
    );
    expect(t.takeException(), isNull);
    expect(_inCard(find.text('Feedback-ul coach-ului')), findsOneWidget);
    expect(_inCard(find.text('Abătut de la plan')), findsNWidgets(2));
    expect(_inCard(find.text('Salvează feedback-ul')), findsOneWidget);
  });
}
