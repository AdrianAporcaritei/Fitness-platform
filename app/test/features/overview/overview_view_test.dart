import 'dart:async';

import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/core/theme/app_theme.dart';
import 'package:ana_fit_lab/core/theme/tokens.dart';
import 'package:ana_fit_lab/features/coach/workouts/calendar/calendar_dates.dart';
import 'package:ana_fit_lab/features/overview/overview_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/app_container.dart';
import '../../support/fake_api.dart';

const _client = 'c1';
const _path = '/clients/$_client/overview';
final _today = DateTime(2026, 12, 9); // a Wednesday

Map<String, dynamic> _summary({
  String id = 'w1',
  String name = 'Leg day',
  String date = '2026-12-09',
  String status = 'PLANNED',
  bool missed = false,
}) => {
  'id': id,
  'name': name,
  'scheduledDate': date,
  'startTime': null,
  'durationMinutes': null,
  'status': status,
  'missed': missed,
  'planName': null,
  'exerciseCount': 5,
  'setCount': 16,
  'doneSetCount': 0,
  'perceivedExertion': null,
  'rating': null,
};

Map<String, dynamic> _workout(Map<String, dynamic> summary) => {
  'workout': summary,
  'exercises': [
    {'name': 'Back squat', 'sets': 4, 'reps': 6, 'kg': 90},
    {'name': 'Plank', 'sets': 3, 'reps': null, 'kg': null},
  ],
  'moreExercises': 3,
};

const _target = {'kcal': 2300, 'proteinG': 150, 'carbsG': 250, 'fatG': 70};

const _planMeal = {
  'name': 'Oat bowl',
  'mealType': 'BREAKFAST',
  'foods': ['Oats', 'Milk', 'Banana'],
  'moreFoods': 2,
  'kcal': 450,
  'eaten': true,
};

/// The overview of [date] (default today) in the client's week.
Map<String, dynamic> _overview({
  DateTime? date,
  num eatenKcal = 1640,
  Map<String, dynamic>? target = _target,
  List<Map<String, dynamic>> meals = const [_planMeal],
  Map<String, dynamic> extras = const {'count': 1, 'kcal': 80},
  List<Map<String, dynamic>>? workouts,
  List<Map<String, dynamic>> missed = const [],
  Object? weight = const {
    'kg': 82.4,
    'measuredOn': '2026-12-08',
    'changeKg': -1.2,
    'comparedOn': '2026-11-07',
  },
  bool canAct = true,
  Map<String, dynamic>? inProgress,
}) {
  final d = date ?? _today;
  final start = weekStart(d);
  return {
    'date': isoDate(d),
    'today': isoDate(_today),
    'weekStart': isoDate(start),
    'canAct': canAct,
    'inProgress': inProgress,
    'day': {
      'eaten': {
        'kcal': eatenKcal,
        'proteinG': 120.4,
        'carbsG': 180,
        'fatG': 50,
        'fibreG': 20,
      },
      'target': target,
      'meals': meals,
      'extras': extras,
      'workouts': workouts ?? [_workout(_summary())],
      'missed': missed,
    },
    'week': {
      'days': [
        for (var i = 0; i < 7; i++)
          {
            'date': isoDate(addDays(start, i)),
            'eatenKcal': addDays(start, i).isAfter(_today)
                ? null
                : (addDays(start, i) == d ? eatenKcal : 2000),
            'targetKcal': target == null ? null : 2300,
            'workoutCompleted': i == 0,
          },
      ],
      'workoutsCompleted': 2,
      'workoutsScheduled': 4,
      'next': {'id': 'w1', 'name': 'Leg day', 'date': '2026-12-10'},
    },
    'weight': weight,
  };
}

/// Answers every overview GET with [build] of the requested date (today when
/// the request has none).
void _serve(FakeApi api, Map<String, dynamic> Function(DateTime date) build) =>
    api.on('GET', _path, (r) {
      final q = r.queryParameters['date'] as String?;
      return FakeResponse.json(
        200,
        build(q == null ? _today : DateTime.parse(q)),
      );
    });

late GoRouter _router;

Future<void> _pump(
  WidgetTester t,
  FakeApi api, {
  bool isCoach = false,
  OverviewWorkoutActions? actions,
  Size size = const Size(1280, 1800),
  bool settle = true,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  Widget target(GoRouterState s) => Scaffold(body: Text('at ${s.uri}'));
  _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: OverviewView(
              clientId: _client,
              isCoach: isCoach,
              actions: actions,
            ),
          ),
        ),
      ),
      for (final p in [
        '/progress',
        '/meals',
        '/workouts/:id',
        '/coach/workouts/calendar/:id',
        '/coach/clients/:id/progress',
        '/coach/clients/:id/meals',
      ])
        GoRoute(path: p, builder: (_, s) => target(s)),
    ],
  );
  addTearDown(_router.dispose);
  final overrides = await testOverrides(api: api);
  await t.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        theme: buildAppTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    ),
  );
  if (settle) await t.pumpAndSettle();
}

String get _location =>
    _router.routerDelegate.currentConfiguration.uri.toString();

List<String?> _requestedDates(FakeApi api) => [
  for (final r in api.requests)
    if (r.uri.path.endsWith('/overview')) r.queryParameters['date'] as String?,
];

Finder _bar(String date) => find.byKey(Key('overview-bar-$date'));

void main() {
  testWidgets('showsTilesForChosenDay', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d));
    await _pump(t, api);

    expect(find.text('Week of 7–13 Dec'), findsOneWidget);
    expect(find.text('Wednesday, December 9'), findsOneWidget);
    expect(find.text('1,640'), findsOneWidget);
    expect(find.text('660 left'), findsOneWidget);
    expect(find.text('120.4 / 150 g'), findsOneWidget);
    expect(find.text('180 / 250 g'), findsOneWidget);
    expect(find.text('50 / 70 g'), findsOneWidget);
    expect(find.text('2 / 4'), findsOneWidget);
    expect(find.text('Next: Leg day · Thu, Dec 10'), findsOneWidget);
    expect(find.text('82.4 kg'), findsOneWidget);
    expect(find.text('−1.2 kg since Nov 7'), findsOneWidget);
    // Meals and workout of the day.
    expect(find.text('Oat bowl'), findsOneWidget);
    expect(find.text('Oats, Milk, Banana +2 more'), findsOneWidget);
    expect(find.text('Extras · 1 item · 80 kcal'), findsOneWidget);
    expect(find.text('Leg day'), findsOneWidget);
    expect(find.text('Back squat · 4 × 6 · 90 kg'), findsOneWidget);
    expect(find.text('Plank · 3 sets'), findsOneWidget);
    expect(find.text('+3 more'), findsOneWidget);
    // The first request lets the server pick the day.
    expect(_requestedDates(api), [null]);
  });

  testWidgets('noTargetShowsEatenOnly', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d, target: null));
    await _pump(t, api);

    expect(find.text('1,640'), findsOneWidget);
    expect(find.text('No target set'), findsOneWidget);
    expect(find.textContaining('left'), findsNothing);
    expect(find.textContaining('over'), findsNothing);
    expect(find.text('120.4 g'), findsOneWidget);
    expect(find.byKey(const Key('overview-kcal-ring')), findsNothing);
  });

  testWidgets('offTargetRingIsWarning', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        eatenKcal: 2500,
        target: {..._target, 'kcal': 2000},
      ),
    );
    await _pump(t, api);

    final ring = t.widget<CircularProgressIndicator>(
      find.byKey(const Key('overview-kcal-ring')),
    );
    expect(ring.color, AppTokens.warning);
    expect(find.text('500 over'), findsOneWidget);
  });

  testWidgets('onTargetRingIsSuccess', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        eatenKcal: 2100,
        target: {..._target, 'kcal': 2000},
      ),
    );
    await _pump(t, api);

    final ring = t.widget<CircularProgressIndicator>(
      find.byKey(const Key('overview-kcal-ring')),
    );
    expect(ring.color, AppTokens.success);
  });

  testWidgets('nothingLoggedAndRestDay', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        eatenKcal: 0,
        meals: const [],
        extras: const {'count': 0, 'kcal': 0},
        workouts: const [],
      ),
    );
    await _pump(t, api);

    expect(find.text('Nothing logged'), findsOneWidget);
    expect(find.text('Rest day'), findsOneWidget);
    expect(find.textContaining('Extras'), findsNothing);
  });

  testWidgets('noWeighInsYet', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d, weight: null));
    await _pump(t, api);

    expect(find.text('No weigh-ins yet'), findsOneWidget);
    expect(find.textContaining('kg since'), findsNothing);
  });

  testWidgets('weightWithoutComparisonHidesTheChange', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        weight: const {
          'kg': 82.4,
          'measuredOn': '2026-12-08',
          'changeKg': null,
          'comparedOn': null,
        },
      ),
    );
    await _pump(t, api);

    expect(find.text('82.4 kg'), findsOneWidget);
    expect(find.textContaining('kg since'), findsNothing);
  });

  testWidgets('tappingABarPicksTheDay', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d));
    await _pump(t, api);

    await t.tap(_bar('2026-12-08'));
    await t.pumpAndSettle();
    expect(_requestedDates(api), [null, '2026-12-08']);
    expect(find.text('Tuesday, December 8'), findsOneWidget);

    // Days after today cannot be picked.
    await t.tap(_bar('2026-12-10'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(_requestedDates(api), [null, '2026-12-08']);
  });

  testWidgets('barsHaveDayAndKcalLabels', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d));
    await _pump(t, api);

    expect(find.bySemanticsLabel('Tue, Dec 8: 2,000 kcal'), findsOneWidget);
    expect(find.bySemanticsLabel('Wed, Dec 9: 1,640 kcal'), findsOneWidget);
  });

  testWidgets('previousWeekThenNextIsDisabled', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d));
    await _pump(t, api);

    IconButton next() => t.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.chevron_right),
        matching: find.byType(IconButton),
      ),
    );
    expect(find.byTooltip('Next week'), findsOneWidget);
    expect(next().onPressed, isNull);

    await t.tap(find.byTooltip('Previous week'));
    await t.pumpAndSettle();
    expect(_requestedDates(api).last, '2026-12-06');
    expect(find.text('Week of 30 Nov – 6 Dec'), findsOneWidget);
    expect(find.text('Sunday, December 6'), findsOneWidget);
    expect(next().onPressed, isNotNull);

    await t.tap(find.byTooltip('Next week'));
    await t.pumpAndSettle();
    expect(_requestedDates(api).last, '2026-12-09');
    expect(find.text('Week of 7–13 Dec'), findsOneWidget);
    expect(next().onPressed, isNull);
  });

  testWidgets('thisWeekJumpsBackToToday', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d));
    await _pump(t, api);
    expect(find.text('This week'), findsNothing);

    await t.tap(find.byTooltip('Previous week'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Previous week'));
    await t.pumpAndSettle();
    await t.tap(find.text('This week'));
    await t.pumpAndSettle();

    expect(_requestedDates(api).last, '2026-12-09');
    expect(find.text('Wednesday, December 9'), findsOneWidget);
  });

  testWidgets('coachCardsAreReadOnly', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d, canAct: false));
    await _pump(t, api, isCoach: true);

    expect(find.byType(FilledButton), findsNothing);
    expect(find.text('Start'), findsNothing);
    expect(find.text('Skip'), findsNothing);

    await t.tap(find.text('Leg day'));
    await t.pumpAndSettle();
    expect(_location, '/coach/workouts/calendar/w1?clientPage=c1');
  });

  testWidgets('inProgressOnlyWorkoutHidesRestDay', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        workouts: const [],
        inProgress: _summary(status: 'IN_PROGRESS'),
      ),
    );
    await _pump(t, api);

    expect(find.text('Rest day'), findsNothing);
    expect(find.text('Workout'), findsOneWidget);
  });

  testWidgets('inProgressOnAnotherDayKeepsRestDay', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        workouts: const [],
        inProgress: _summary(status: 'IN_PROGRESS', date: '2026-12-08'),
      ),
    );
    await _pump(t, api);

    expect(find.text('Rest day'), findsOneWidget);
  });

  testWidgets('clientActionsGetTheirFlags', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        missed: [
          _workout(
            _summary(
              id: 'w0',
              name: 'Push day',
              date: '2026-12-05',
              missed: true,
            ),
          ),
        ],
      ),
    );
    final calls = <String>[];
    await _pump(
      t,
      api,
      actions: (w, {required isToday, required isMissed, required canAct}) {
        calls.add('${w.id} $isToday $isMissed $canAct');
        return [Text('act-${w.id}')];
      },
    );

    expect(find.text('act-w1'), findsOneWidget);
    expect(find.text('act-w0'), findsOneWidget);
    expect(find.text('Missed'), findsWidgets);
    expect(calls.toSet(), {'w1 true false true', 'w0 true true true'});

    // The client's card opens their workout.
    await t.tap(find.text('Leg day'));
    await t.pumpAndSettle();
    expect(_location, '/workouts/w1');
  });

  testWidgets('pastDayIsNotToday', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d));
    final calls = <bool>[];
    await _pump(
      t,
      api,
      actions: (w, {required isToday, required isMissed, required canAct}) {
        calls.add(isToday);
        return const [];
      },
    );
    expect(calls.last, isTrue);

    await t.tap(_bar('2026-12-08'));
    await t.pumpAndSettle();
    // The last build shows Tuesday's data.
    expect(find.text('Tuesday, December 8'), findsOneWidget);
    expect(calls.last, isFalse);
  });

  testWidgets('noPlanMealsUseMealTypeLabels', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        meals: const [
          {
            'name': null,
            'mealType': 'LUNCH',
            'foods': ['Rice'],
            'moreFoods': 0,
            'kcal': 300,
            'eaten': true,
          },
        ],
        extras: const {'count': 0, 'kcal': 0},
      ),
    );
    await _pump(t, api);

    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('300 kcal'), findsOneWidget);
  });

  testWidgets('openDayAndWeightLinksForTheClient', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d));
    await _pump(t, api);

    await t.tap(find.text('Open day'));
    await t.pumpAndSettle();
    expect(_location, '/meals?date=2026-12-09');

    _router.go('/');
    await t.pumpAndSettle();
    await t.tap(find.text('82.4 kg'));
    await t.pumpAndSettle();
    expect(_location, '/progress');
  });

  testWidgets('openDayAndWeightLinksForTheCoach', (t) async {
    final api = FakeApi();
    _serve(api, (d) => _overview(date: d, canAct: false));
    await _pump(t, api, isCoach: true);

    await t.tap(find.text('Open day'));
    await t.pumpAndSettle();
    expect(_location, '/coach/clients/c1/meals?date=2026-12-09');

    _router.go('/');
    await t.pumpAndSettle();
    await t.tap(find.text('82.4 kg'));
    await t.pumpAndSettle();
    expect(_location, '/coach/clients/c1/progress');
  });

  testWidgets('loadErrorShowsRetry', (t) async {
    final api = FakeApi();
    api.on('GET', _path, (_) => FakeResponse.problem(500, 'INTERNAL'));
    await _pump(t, api);

    expect(find.text("Couldn't load the overview"), findsOneWidget);
    _serve(api, (d) => _overview(date: d));
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();

    expect(find.text("Couldn't load the overview"), findsNothing);
    expect(find.text('1,640'), findsOneWidget);
  });

  testWidgets('keepsDataWhileTheNextDayLoads', (t) async {
    final api = FakeApi();
    final tuesday = Completer<FakeResponse>();
    api.on('GET', _path, (r) {
      final q = r.queryParameters['date'] as String?;
      if (q == '2026-12-08') return tuesday.future;
      return FakeResponse.json(200, _overview());
    });
    await _pump(t, api);

    await t.tap(_bar('2026-12-08'));
    await t.pump();
    await t.pump();
    expect(find.byType(LinearProgressIndicator), findsWidgets);
    expect(find.text('1,640'), findsOneWidget);

    tuesday.complete(
      FakeResponse.json(
        200,
        _overview(date: DateTime(2026, 12, 8), eatenKcal: 1900),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('1,900'), findsOneWidget);
    expect(find.byKey(const Key('overview-loading')), findsNothing);
  });

  testWidgets('staleResponseIsIgnored', (t) async {
    final api = FakeApi();
    final monday = Completer<FakeResponse>();
    final tuesday = Completer<FakeResponse>();
    api.on('GET', _path, (r) {
      final q = r.queryParameters['date'] as String?;
      if (q == '2026-12-07') return monday.future;
      if (q == '2026-12-08') return tuesday.future;
      return FakeResponse.json(200, _overview());
    });
    await _pump(t, api);

    await t.tap(_bar('2026-12-07'));
    await t.pump();
    await t.tap(_bar('2026-12-08'));
    await t.pump();

    tuesday.complete(
      FakeResponse.json(
        200,
        _overview(date: DateTime(2026, 12, 8), eatenKcal: 2222),
      ),
    );
    await t.pump();
    await t.pump();
    monday.complete(
      FakeResponse.json(
        200,
        _overview(date: DateTime(2026, 12, 7), eatenKcal: 1111),
      ),
    );
    await t.pumpAndSettle();

    expect(_requestedDates(api), [null, '2026-12-07', '2026-12-08']);
    expect(find.text('Tuesday, December 8'), findsOneWidget);
    expect(find.text('2,222'), findsOneWidget);
    expect(find.text('1,111'), findsNothing);
  });

  testWidgets('narrowLayoutDoesNotOverflow', (t) async {
    final api = FakeApi();
    _serve(
      api,
      (d) => _overview(
        date: d,
        meals: [
          {..._planMeal, 'name': 'A' * 60},
        ],
        workouts: [
          _workout(_summary(name: 'B' * 60)),
          _workout(_summary(id: 'w2')),
        ],
      ),
    );
    await _pump(t, api, size: const Size(390, 844));
    expect(t.takeException(), isNull);
  });
}
