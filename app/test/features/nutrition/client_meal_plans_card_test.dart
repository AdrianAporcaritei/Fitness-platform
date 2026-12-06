import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../client_profile/client_test_support.dart';
import 'diary_day_support.dart';
import 'client_meal_day_support.dart';

// The app's "today" in tests is Sunday 2026-10-11.
Map<String, dynamic> _plan(
  String id,
  String name,
  String start,
  String end, {
  String status = 'ACTIVE',
}) => {
  'id': id,
  'name': name,
  'templateId': 'mp1',
  'cycleDays': 7,
  'startDate': start,
  'endDate': end,
  'lengthDays': 28,
  'status': status,
  'endedAt': status == 'ENDED' ? '2026-10-08T08:00:00Z' : null,
  'createdAt': '2026-10-01T08:00:00Z',
};

final _upcoming = _plan('up', 'Bulk', '2026-10-18', '2026-11-14');
final _active = _plan('ac', 'Cut', '2026-10-05', '2026-11-01');
final _finished = _plan('fi', 'Done', '2026-09-01', '2026-09-28');
final _ended = _plan('en', 'Old', '2026-09-01', '2026-09-07', status: 'ENDED');

const _tall = Size(1000, 2800);

Future<FakeApi> _open(
  WidgetTester t, {
  List<Map<String, dynamic>> plans = const [],
  Map<String, dynamic>? summary,
  void Function(FakeApi api)? more,
}) => openClient(
  t,
  size: _tall,
  summary: summary,
  more: (api) {
    // Registered after the support default; the latest handler wins.
    api.on(
      'GET',
      '/clients/c1/meal-plans',
      (_) => FakeResponse.json(200, plans),
    );
    more?.call(api);
  },
);

void main() {
  testWidgets('lists plans with range and status chip', (t) async {
    await _open(t, plans: [_upcoming, _active, _ended]);
    expect(find.text('Meal plans'), findsOneWidget);
    expect(find.text('Bulk'), findsOneWidget);
    expect(find.text('18 Oct 2026 – 14 Nov 2026'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Ended'), findsOneWidget);
  });

  testWidgets('empty state points to Nutrition', (t) async {
    await _open(t);
    expect(
      find.text('No meal plans yet. Assign one from Nutrition > Meal plans.'),
      findsOneWidget,
    );
  });

  testWidgets('View days opens the coach meals route', (t) async {
    await _open(
      t,
      more: (api) {
        api.on(
          'GET',
          '/clients/c1/meal-days',
          (_) => FakeResponse.json(
            200,
            mealDayRangeJson(today: '2026-10-11', dates: const []),
          ),
        );
        onDiaryRange(api, 'c1');
        api.on(
          'GET',
          '/clients/c1/diary/2026-10-11',
          (_) => FakeResponse.json(
            200,
            diaryDayJson(
              date: '2026-10-11',
              today: '2026-10-11',
              loggable: false,
            ),
          ),
        );
      },
    );
    await t.ensureVisible(find.text('View days'));
    await t.tap(find.text('View days'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/c1/meals');
  });

  testWidgets('menus offer End on active, Delete on upcoming, none on ended', (
    t,
  ) async {
    await _open(t, plans: [_upcoming, _active, _ended]);
    expect(find.byKey(const Key('meal-plan-menu-up')), findsOneWidget);
    expect(find.byKey(const Key('meal-plan-menu-ac')), findsOneWidget);
    expect(find.byKey(const Key('meal-plan-menu-en')), findsNothing);
    await t.tap(find.byKey(const Key('meal-plan-menu-ac')));
    await t.pumpAndSettle();
    expect(find.text('End'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('an active plan past its last day shows Ended without End', (
    t,
  ) async {
    await _open(t, plans: [_finished]);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Ended'), findsOneWidget);
    expect(find.text('Active'), findsNothing);
    expect(find.byKey(const Key('meal-plan-menu-fi')), findsNothing);
  });

  testWidgets('the range shows the year', (t) async {
    await _open(t, plans: [_plan('x', 'Long', '2026-12-20', '2027-01-16')]);
    expect(find.text('20 Dec 2026 – 16 Jan 2027'), findsOneWidget);
  });

  testWidgets('menus are hidden when the link is not writable', (t) async {
    await _open(
      t,
      plans: [_upcoming, _active],
      summary: clientSummaryJson(relationshipStatus: 'PAUSED', canWrite: false),
    );
    expect(find.byKey(const Key('meal-plan-menu-up')), findsNothing);
    expect(find.byKey(const Key('meal-plan-menu-ac')), findsNothing);
    expect(find.text('View days'), findsOneWidget);
  });

  testWidgets('End confirms, posts and reloads the plans', (t) async {
    var plans = [_active];
    final api = await _open(
      t,
      plans: plans,
      more: (api) {
        api.on(
          'GET',
          '/clients/c1/meal-plans',
          (_) => FakeResponse.json(200, plans),
        );
        api.on('POST', '/clients/c1/meal-plans/ac/end', (_) {
          plans = [
            _plan('ac', 'Cut', '2026-10-05', '2026-10-11', status: 'ENDED'),
          ];
          return FakeResponse.json(200, plans.first);
        });
      },
    );
    await t.tap(find.byKey(const Key('meal-plan-menu-ac')));
    await t.pumpAndSettle();
    await t.tap(find.text('End'));
    await t.pumpAndSettle();
    expect(find.textContaining('End "Cut" today?'), findsOneWidget);
    expect(
      api.requests.where(
        (r) => r.method == 'POST' && r.path.contains('meal-plans'),
      ),
      isEmpty,
      reason: 'nothing is sent before the confirmation',
    );
    await t.tap(find.widgetWithText(FilledButton, 'End'));
    await t.pumpAndSettle();
    expect(
      api.requests.where(
        (r) => r.method == 'POST' && r.path.endsWith('/meal-plans/ac/end'),
      ),
      hasLength(1),
    );
    expect(find.text('Ended'), findsOneWidget);
    expect(find.byKey(const Key('meal-plan-menu-ac')), findsNothing);
    expect(find.text('Plan ended'), findsOneWidget);
  });

  testWidgets('cancelling the confirmation sends nothing', (t) async {
    final api = await _open(t, plans: [_active]);
    await t.tap(find.byKey(const Key('meal-plan-menu-ac')));
    await t.pumpAndSettle();
    await t.tap(find.text('End'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(
      api.requests.where(
        (r) => r.method == 'POST' && r.path.contains('meal-plans'),
      ),
      isEmpty,
    );
  });

  testWidgets('Delete confirms, deletes and reloads', (t) async {
    var plans = [_upcoming];
    final api = await _open(
      t,
      plans: plans,
      more: (api) {
        api.on(
          'GET',
          '/clients/c1/meal-plans',
          (_) => FakeResponse.json(200, plans),
        );
        api.on('DELETE', '/clients/c1/meal-plans/up', (_) {
          plans = [];
          return FakeResponse.json(204, null);
        });
      },
    );
    await t.tap(find.byKey(const Key('meal-plan-menu-up')));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(api.requests.where((r) => r.method == 'DELETE'), hasLength(1));
    expect(find.text('Bulk'), findsNothing);
    expect(find.text('Plan deleted'), findsOneWidget);
  });

  testWidgets('a server error shows in a snackbar', (t) async {
    await _open(
      t,
      plans: [_upcoming],
      more: (api) => api.on(
        'DELETE',
        '/clients/c1/meal-plans/up',
        (_) => FakeResponse.problem(409, 'PLAN_STARTED'),
      ),
    );
    await t.tap(find.byKey(const Key('meal-plan-menu-up')));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(
      find.text('This plan has already started. End it instead.'),
      findsOneWidget,
    );
  });
}
