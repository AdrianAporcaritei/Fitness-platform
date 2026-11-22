import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/nutrition/targets/nutrition_targets_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

/// Weight the fake calculation uses (kg).
const fakeWeightKg = 80;

/// What the server would answer for [r], with the server defaults
/// (−20 % / 1.8 / 0.8) for unset parameters: BMR 1780.0, TDEE 2759.0.
NutritionCalculation fakeCalculation(NutritionCalculationRequest r) {
  final pct = r.adjustmentPct ?? -20;
  final protein = r.proteinGPerKg ?? 1.8;
  final fat = r.fatGPerKg ?? 0.8;
  const tdee = 2759.0;
  final adjustment = (tdee * pct / 100).round();
  final kcal = tdee.round() + adjustment;
  final proteinG = (protein * fakeWeightKg).round();
  final fatG = (fat * fakeWeightKg).round();
  final json = nutritionCalculationJson(
    kcal: kcal,
    proteinG: proteinG,
    carbsG: ((kcal - 4 * proteinG - 9 * fatG) / 4).round(),
    fatG: fatG,
  );
  json['bmr'] = 1780.0;
  json['tdee'] = tdee;
  json['adjustmentKcal'] = adjustment;
  json['inputs'] = {
    ...json['inputs'] as Map<String, dynamic>,
    'weightKg': fakeWeightKg,
    'adjustmentPct': pct,
    'proteinGPerKg': protein,
    'fatGPerKg': fat,
  };
  return NutritionCalculation.fromJson(json);
}

/// Records every call; [onPreview] / [onCreate] replace the default answers.
class FakeTargetsRepo implements NutritionTargetsRepository {
  final previews = <NutritionCalculationRequest>[];
  final creates = <NutritionTargetRequest>[];
  Future<NutritionCalculation> Function(NutritionCalculationRequest r)?
  onPreview;
  Future<NutritionTarget> Function(NutritionTargetRequest r)? onCreate;

  @override
  Future<List<NutritionTarget>> list(String clientId) async => [];

  @override
  Future<NutritionCalculation> preview(
    String clientId,
    NutritionCalculationRequest body,
  ) {
    previews.add(body);
    return onPreview?.call(body) ?? Future.value(fakeCalculation(body));
  }

  @override
  Future<NutritionTarget> create(String clientId, NutritionTargetRequest body) {
    creates.add(body);
    return onCreate?.call(body) ??
        Future.value(NutritionTarget.fromJson(nutritionTargetJson()));
  }
}

/// What the dialog returned; [done] stays false while it is open.
class DialogOutcome {
  bool done = false;
  bool? value;
}

/// A page with an "open" button that runs [show] for client `c1`, already
/// tapped.
Future<DialogOutcome> pumpTargetDialog(
  WidgetTester t,
  FakeTargetsRepo repo,
  Future<bool> Function(BuildContext, String) show, {
  Size size = const Size(1000, 1200),
  String locale = 'en',
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final outcome = DialogOutcome();
  await t.pumpWidget(
    ProviderScope(
      overrides: [nutritionTargetsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => show(context, 'c1').then((v) {
                outcome
                  ..done = true
                  ..value = v;
              }),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
  return outcome;
}

/// The text of the field with [key].
String fieldText(WidgetTester t, String key) => t
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;
