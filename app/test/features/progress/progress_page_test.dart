import 'dart:async';

import 'package:ana_fit_lab/features/client_profile/client_profile_page.dart';
import 'package:ana_fit_lab/features/progress/progress_metrics.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/client_app.dart';
import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import 'progress_test_support.dart';

const _own = '/clients/11111111-1111-1111-1111-111111111111';

ChoiceChip _chip(WidgetTester t, String label) =>
    t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));

void main() {
  testWidgets('emptyState', (t) async {
    await openProgress(t);
    await t.tap(find.text('All'));
    await t.pumpAndSettle();
    expect(find.text('No measurements yet'), findsOneWidget);
    expect(find.text('No measurements in this period'), findsNothing);
    expect(find.text('Add measurement'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('emptyRangeSaysPeriod', (t) async {
    await openProgress(t);
    expect(find.text('No measurements in this period'), findsOneWidget);
    await t.tap(find.text('3M'));
    await t.pumpAndSettle();
    expect(find.text('No measurements in this period'), findsOneWidget);
    expect(find.text('No measurements yet'), findsNothing);
  });

  testWidgets('rangeChangeKeepsChips', (t) async {
    final held = Completer<FakeResponse>();
    await openProgress(
      t,
      list: (r) => r.queryParameters['from'] == '2025-10-11'
          ? held.future
          : FakeResponse.json(200, measurementListJson([measurementJson()])),
    );
    await t.tap(find.text('1Y'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(find.widgetWithText(ChoiceChip, 'Weight'), findsOneWidget);
    expect(find.byType(SegmentedButton<ProgressRange>), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    held.complete(
      FakeResponse.json(
        200,
        measurementListJson([measurementJson(weightKg: 70)]),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('70 kg'), findsWidgets);
  });

  testWidgets('addHiddenWithoutWrite', (t) async {
    await openProgress(
      t,
      summary: clientSummaryJson(relationshipStatus: 'PAUSED', canWrite: false),
      items: [measurementJson(canEdit: false)],
    );
    expect(find.text('Add measurement'), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsNothing);
  });

  testWidgets('chipsDisabledWithoutData', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(id: 'm2', measuredOn: '2026-10-05', weightKg: 72),
        measurementJson(id: 'm1', measuredOn: '2026-09-01', weightKg: 74),
      ],
    );
    expect(_chip(t, 'Waist').onSelected, isNull);
    expect(_chip(t, 'Weight').onSelected, isNotNull);
    expect(_chip(t, 'Weight').selected, isTrue);
  });

  testWidgets('firstMetricWithDataIsDefault', (t) async {
    await openProgress(
      t,
      items: [measurementJson(weightKg: null, waistCm: 80)],
    );
    expect(_chip(t, 'Weight').onSelected, isNull);
    expect(_chip(t, 'Waist').selected, isTrue);
    expect(find.text('80 cm'), findsOneWidget);
  });

  testWidgets('rangeChangeReloads', (t) async {
    final api = await openProgress(t, items: [measurementJson()]);
    expect(listQueries(api).map((q) => q['from']), ['2026-04-11']);
    await t.tap(find.text('1Y'));
    await t.pumpAndSettle();
    expect(listQueries(api).map((q) => q['from']), [
      '2026-04-11',
      '2025-10-11',
    ]);
    await t.tap(find.text('All'));
    await t.pumpAndSettle();
    expect(listQueries(api).last['from'], isNull);
  });

  testWidgets('summaryShowsChange', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(id: 'm2', measuredOn: '2026-11-02', weightKg: 72.4),
        measurementJson(id: 'm1', measuredOn: '2026-09-01', weightKg: 74.0),
      ],
    );
    final change = find.textContaining('−1.6 kg');
    expect(change, findsOneWidget);
    expect(t.widget<Text>(change).data, contains('6 months'));
  });

  testWidgets('positiveChangeHasPlus', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(
          id: 'm2',
          measuredOn: '2026-10-02',
          weightKg: null,
          waistCm: 80.5,
        ),
        measurementJson(
          id: 'm1',
          measuredOn: '2026-09-01',
          weightKg: null,
          waistCm: 80,
        ),
      ],
    );
    expect(find.text('+0.5 cm in 6 months'), findsOneWidget);
  });

  testWidgets('needTwoPoints', (t) async {
    await openProgress(t, items: [measurementJson()]);
    expect(
      find.text('Add one more measurement to see a chart'),
      findsOneWidget,
    );
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('chartRendersPoints', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(id: 'm3', measuredOn: '2026-10-05', weightKg: 72),
        measurementJson(id: 'm2', measuredOn: '2026-09-20', weightKg: 73),
        measurementJson(id: 'm1', measuredOn: '2026-09-01', weightKg: 74),
      ],
    );
    final chart = t.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.lineBarsData.single.spots, hasLength(3));
    expect(find.text('Add one more measurement to see a chart'), findsNothing);
  });

  testWidgets('chartFollowsSelectedMetric', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(id: 'm2', measuredOn: '2026-10-05', waistCm: 80),
        measurementJson(id: 'm1', measuredOn: '2026-09-01', weightKg: 74),
      ],
    );
    await t.tap(find.widgetWithText(ChoiceChip, 'Waist'));
    await t.pumpAndSettle();
    expect(_chip(t, 'Waist').selected, isTrue);
    expect(find.byType(LineChart), findsNothing);
    expect(find.text('80 cm'), findsOneWidget);
  });

  testWidgets('historyJoinsValues', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(
          weightKg: 72.4,
          bodyFatPct: 18.5,
          waistCm: 80,
          notes: 'Morning, fasted',
        ),
      ],
    );
    expect(find.text('72.4 kg · 18.5 % · Waist 80 cm'), findsOneWidget);
    expect(find.text('by Ana'), findsOneWidget);
    expect(find.text('Morning, fasted'), findsOneWidget);
    expect(find.text('Nov 2, 2026'), findsOneWidget);
  });

  testWidgets('menuOnlyWhenCanEdit', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(id: 'm2', measuredOn: '2026-10-05', canEdit: true),
        measurementJson(id: 'm1', measuredOn: '2026-09-01', canEdit: false),
      ],
    );
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
  });

  testWidgets('deleteConfirms', (t) async {
    var deleted = false;
    final api = await openProgress(
      t,
      list: (_) => FakeResponse.json(
        200,
        measurementListJson(deleted ? [] : [measurementJson()]),
      ),
      more: (api) => api.on('DELETE', '/clients/c1/measurements/m1', (_) {
        deleted = true;
        return FakeResponse.empty(204);
      }),
    );
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete this measurement?'), findsOneWidget);
    // Cancel first: nothing is sent.
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/clients/c1/measurements/m1'), 0);

    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(api.count('DELETE', '/clients/c1/measurements/m1'), 1);
    expect(listQueries(api), hasLength(2));
    expect(find.text('No measurements in this period'), findsOneWidget);
  });

  testWidgets('deleteFailureShowsSnackbar', (t) async {
    await openProgress(
      t,
      items: [measurementJson()],
      more: (api) => api.on(
        'DELETE',
        '/clients/c1/measurements/m1',
        (_) => FakeResponse.problem(403, 'NOT_AUTHOR'),
      ),
    );
    await t.tap(find.byIcon(Icons.more_vert));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await t.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('deletedAuthorLabel', (t) async {
    await openProgress(t, items: [measurementJson(recordedBy: null)]);
    expect(find.text('by a deleted account'), findsOneWidget);
  });

  testWidgets('romanianFormatsDecimalComma', (t) async {
    await openProgress(t, locale: 'ro', items: [measurementJson()]);
    expect(find.text('72,4 kg'), findsWidgets);
    expect(find.text('72.4 kg'), findsNothing);
  });

  testWidgets('loadErrorRetries', (t) async {
    var fail = true;
    final api = await openProgress(
      t,
      list: (_) => fail
          ? FakeResponse.problem(500, 'INTERNAL_ERROR')
          : FakeResponse.json(200, measurementListJson([measurementJson()])),
    );
    expect(find.text('Retry'), findsOneWidget);
    fail = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(listQueries(api), hasLength(2));
    expect(find.text('72.4 kg'), findsWidgets);
  });

  testWidgets('coachBackArrow', (t) async {
    await openProgress(t);
    await t.tap(find.byIcon(Icons.arrow_back));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/c1');
    expect(find.byType(ClientProfilePage), findsOneWidget);
  });

  testWidgets('clientSeesOwnEntriesByYou', (t) async {
    await pumpClientApp(
      t,
      location: '/progress',
      setup: (api) {
        api.on(
          'GET',
          _own,
          (_) => FakeResponse.json(
            200,
            clientSummaryJson(relationshipStatus: null),
          ),
        );
        api.on(
          'GET',
          '$_own/measurements',
          (_) => FakeResponse.json(
            200,
            measurementListJson([
              measurementJson(
                recordedBy: authorJson(
                  id: '11111111-1111-1111-1111-111111111111',
                  role: 'CLIENT',
                ),
              ),
            ]),
          ),
        );
      },
    );
    expect(find.text('by you'), findsOneWidget);
    expect(find.text('Add measurement'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });

  testWidgets('historyShowsBodyComposition', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(
          weightKg: 72.4,
          bodyFatPct: 18.5,
          fatMassKg: 13.4,
          musclePct: 41.2,
          muscleMassKg: 30.5,
        ),
      ],
    );
    expect(
      find.text(
        '72.4 kg · 18.5 % · Fat mass 13.4 kg · Muscle mass 41.2 % · Muscle mass 30.5 kg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('chartOffersBodyCompositionMetrics', (t) async {
    await openProgress(
      t,
      items: [
        measurementJson(id: 'm2', measuredOn: '2026-10-05', muscleMassKg: 31),
        measurementJson(id: 'm1', measuredOn: '2026-09-01', weightKg: 74),
      ],
    );
    expect(find.widgetWithText(ChoiceChip, 'Fat mass'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Muscle mass (%)'), findsOneWidget);
    await t.tap(find.widgetWithText(ChoiceChip, 'Muscle mass (kg)'));
    await t.pumpAndSettle();
    expect(_chip(t, 'Muscle mass (kg)').selected, isTrue);
    expect(find.text('31 kg'), findsOneWidget);
  });
}
