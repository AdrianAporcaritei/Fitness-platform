import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/errors/api_error.dart';
import 'package:ana_fit_lab/core/errors/error_messages.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/targets/nutrition_target_card.dart';
import 'package:ana_fit_lab/features/nutrition/targets/nutrition_targets_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_api.dart';
import '../../support/fixtures.dart';
import '../client_profile/client_test_support.dart';

const _tall = Size(1000, 2400);

/// The card alone, fed from [targets], for the role-specific cases.
Future<void> pumpNutritionCard(
  WidgetTester t, {
  required bool isCoach,
  required bool canWrite,
  required List<Map<String, dynamic>> targets,
}) async {
  t.view.physicalSize = _tall;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final parsed = [for (final j in targets) NutritionTarget.fromJson(j)];
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        nutritionTargetsProvider('c1').overrideWith((_) async => parsed),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: NutritionTargetCard(
              clientId: 'c1',
              isCoach: isCoach,
              canWrite: canWrite,
            ),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder get _chip => find.byKey(const Key('nutritionTargetChip'));

void main() {
  testWidgets('coachWithTargetShowsCurrentAndHistory', (t) async {
    await openClient(
      t,
      size: _tall,
      targets: [
        nutritionTargetJson(validFrom: '2026-11-22'),
        for (var i = 1; i < 7; i++)
          nutritionTargetJson(
            id: 't$i',
            validFrom: '2026-10-${10 + i}',
            validTo: '2026-10-${11 + i}',
            kcal: 1900 + i,
          ),
      ],
    );
    expect(find.text('Nutrition target'), findsOneWidget);
    expect(find.text('2100 kcal'), findsWidgets);
    expect(find.textContaining('P 150 g · C 200 g · F 70 g'), findsWidgets);
    expect(find.text('since 22 Nov 2026'), findsOneWidget);
    expect(
      find.descendant(of: _chip, matching: find.text('Calculated')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('nutritionTargetRow')), findsNWidgets(5));
    await t.ensureVisible(find.text('Show all'));
    await t.pumpAndSettle();
    await t.tap(find.text('Show all'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('nutritionTargetRow')), findsNWidgets(6));
    expect(find.text('Show all'), findsNothing);
  });

  testWidgets('singleTargetHasNoHistory', (t) async {
    await openClient(t, size: _tall, targets: [nutritionTargetJson()]);
    expect(find.text('History'), findsNothing);
    expect(find.byKey(const Key('nutritionTargetRow')), findsNothing);
    expect(find.text('Show all'), findsNothing);
  });

  testWidgets('manualChip', (t) async {
    await openClient(
      t,
      size: _tall,
      targets: [nutritionTargetJson(origin: 'MANUAL_OVERRIDE')],
    );
    expect(
      find.descendant(of: _chip, matching: find.text('Set manually')),
      findsOneWidget,
    );
  });

  testWidgets('coachActiveHasActions', (t) async {
    await openClient(t, size: _tall, targets: [nutritionTargetJson()]);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Set manually'), findsOneWidget);
  });

  testWidgets('manualSaveReloadsCard', (t) async {
    var saved = false;
    final api = await openClient(
      t,
      size: _tall,
      more: (api) {
        api.on(
          'GET',
          '/clients/c1/nutrition-targets',
          (_) => FakeResponse.json(200, [
            if (saved)
              nutritionTargetJson(kcal: 1900, origin: 'MANUAL_OVERRIDE'),
          ]),
        );
        api.on('POST', '/clients/c1/nutrition-targets', (_) {
          saved = true;
          return FakeResponse.json(201, nutritionTargetJson(kcal: 1900));
        });
      },
    );
    expect(find.text('No nutrition target yet.'), findsOneWidget);
    await t.tap(find.widgetWithText(OutlinedButton, 'Set manually'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('manual-kcal')), '1900');
    await t.enterText(find.byKey(const Key('manual-protein')), '150');
    await t.enterText(find.byKey(const Key('manual-carbs')), '200');
    await t.enterText(find.byKey(const Key('manual-fat')), '70');
    await t.tap(find.byKey(const Key('manual-save')));
    await t.pumpAndSettle();
    expect(api.count('POST', '/clients/c1/nutrition-targets'), 1);
    expect(find.text('1900 kcal'), findsOneWidget);
  });

  testWidgets('pausedCoachHasNoActions', (t) async {
    await openClient(
      t,
      size: _tall,
      summary: clientSummaryJson(relationshipStatus: 'PAUSED', canWrite: false),
      targets: [nutritionTargetJson()],
    );
    expect(find.text('2100 kcal'), findsWidgets);
    expect(find.text('Calculate'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Set manually'), findsNothing);
  });

  testWidgets('coachEmptyState', (t) async {
    await openClient(t, size: _tall);
    expect(find.text('No nutrition target yet.'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Set manually'), findsOneWidget);
  });

  testWidgets('clientSeesCurrentOnly', (t) async {
    await pumpNutritionCard(
      t,
      isCoach: false,
      canWrite: false,
      targets: [
        nutritionTargetJson(),
        nutritionTargetJson(id: 't2', validFrom: '2026-10-01'),
      ],
    );
    expect(find.text('2100 kcal'), findsOneWidget);
    expect(find.byKey(const Key('nutritionTargetRow')), findsNothing);
    expect(find.text('Calculate'), findsNothing);
    expect(find.text('Show all'), findsNothing);
  });

  testWidgets('clientWithoutTargetRendersNothing', (t) async {
    await pumpNutritionCard(t, isCoach: false, canWrite: false, targets: []);
    expect(find.text('Nutrition target'), findsNothing);
    expect(find.text('No nutrition target yet.'), findsNothing);
  });

  testWidgets('romanianDecimalComma', (t) async {
    await openClient(
      t,
      size: _tall,
      locale: 'ro',
      targets: [nutritionTargetJson(proteinG: 120.5)],
    );
    expect(find.textContaining('120,5 g'), findsWidgets);
  });

  group('errorMessages', () {
    const codes = {
      'PROFILE_REQUIRED': (
        "Fill in the client's profile first (birth date, sex, height, activity).",
        'Completează mai întâi profilul clientului (data nașterii, sexul, înălțimea, activitatea).',
      ),
      'WEIGHT_REQUIRED': (
        "Add a measurement with the client's weight first.",
        'Adaugă mai întâi o măsurătoare cu greutatea clientului.',
      ),
      'BODY_FAT_REQUIRED': (
        'This formula needs body fat %. Add it in a measurement or choose another formula.',
        'Această formulă are nevoie de procentul de grăsime. Adaugă-l într-o măsurătoare sau alege altă formulă.',
      ),
      'MACROS_EXCEED_KCAL': (
        'Protein and fat already exceed these kcal. Lower them or raise the kcal.',
        'Proteinele și grăsimile depășesc deja aceste kcal. Scade-le sau mărește caloriile.',
      ),
    };
    final en = lookupAppLocalizations(const Locale('en'));
    final ro = lookupAppLocalizations(const Locale('ro'));
    for (final e in codes.entries) {
      test(e.key, () {
        expect(knownErrorCodes, contains(e.key));
        expect(errorMessage(en, ApiError(code: e.key)), e.value.$1);
        expect(errorMessage(ro, ApiError(code: e.key)), e.value.$2);
      });
    }
  });
}
