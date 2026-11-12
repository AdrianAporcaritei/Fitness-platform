import 'package:ana_fit_lab/features/progress/progress_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../../support/test_app.dart';
import '../client_profile/client_test_support.dart';

const _tall = Size(1000, 2400);

Finder get _card => find.byType(ProgressCard);

void main() {
  testWidgets('cardEmpty', (t) async {
    await openClient(t, size: _tall);
    expect(find.text('No measurements yet'), findsOneWidget);
    expect(find.text('Add measurement'), findsOneWidget);
    expect(find.text('View progress'), findsOneWidget);
  });

  testWidgets('cardLatestAndChange', (t) async {
    await openClient(
      t,
      size: _tall,
      measurements: [
        measurementJson(
          id: 'm2',
          measuredOn: '2026-11-03',
          weightKg: 72.4,
          createdAt: '2026-11-03T08:00:00Z',
        ),
        measurementJson(
          id: 'm1',
          measuredOn: '2026-01-12',
          weightKg: 76.6,
          createdAt: '2026-01-12T08:00:00Z',
        ),
      ],
    );
    expect(find.text('72.4 kg · 3 Nov'), findsOneWidget);
    expect(find.text('−4.2 kg since 12 Jan'), findsOneWidget);
  });

  testWidgets('cardWithoutWeights', (t) async {
    await openClient(
      t,
      size: _tall,
      measurements: [
        measurementJson(weightKg: null, waistCm: 80, measuredOn: '2026-11-03'),
      ],
    );
    expect(find.text('Last measurement: 3 Nov'), findsOneWidget);
    expect(find.textContaining(' kg'), findsNothing);
  });

  testWidgets('cardHidesAddForPausedCoach', (t) async {
    await openClient(
      t,
      size: _tall,
      summary: clientSummaryJson(relationshipStatus: 'PAUSED', canWrite: false),
    );
    expect(find.text('Add measurement'), findsNothing);
    expect(find.text('View progress'), findsOneWidget);
  });

  testWidgets('viewGoesToProgress for a coach', (t) async {
    await openClient(t, size: _tall);
    await t.ensureVisible(find.text('View progress'));
    await t.tap(find.text('View progress'));
    await t.pumpAndSettle();
    expect(currentLocation(t), '/coach/clients/c1/progress');
  });

  testWidgets('addRefreshesCard', (t) async {
    var items = <Map<String, dynamic>>[];
    await openClient(
      t,
      size: _tall,
      measurementsHandler: (_) =>
          FakeResponse.json(200, measurementListJson(items)),
      more: (api) => api.on('POST', '/clients/c1/measurements', (_) {
        items = [measurementJson(weightKg: 70.5, measuredOn: '2026-10-10')];
        return FakeResponse.json(201, items.first);
      }),
    );
    await t.ensureVisible(find.text('Add measurement'));
    await t.tap(find.text('Add measurement'));
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextFormField, 'Weight (kg)'),
      '70.5',
    );
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(find.text('70.5 kg · 10 Oct'), findsOneWidget);
    expect(_card, findsOneWidget);
  });
}
