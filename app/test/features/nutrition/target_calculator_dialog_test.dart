import 'dart:async';

import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/errors/api_error.dart';
import 'package:ana_fit_lab/features/nutrition/targets/target_calculator_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'target_dialog_support.dart';

Future<DialogOutcome> _open(
  WidgetTester t,
  FakeTargetsRepo repo, {
  Size size = const Size(1000, 1200),
}) => pumpTargetDialog(t, repo, showTargetCalculatorDialog, size: size);

/// The dialog's own surface (the [Dialog] widget itself spans the screen).
Finder get _dialogSurface => find
    .descendant(of: find.byType(Dialog), matching: find.byType(Material))
    .first;

bool _saveEnabled(WidgetTester t) =>
    t.widget<FilledButton>(_save).onPressed != null;

Finder get _save => find.byKey(const Key('target-save'));

void main() {
  testWidgets('opensWithServerDefaults', (t) async {
    final repo = FakeTargetsRepo();
    await _open(t, repo);
    expect(repo.previews, [const NutritionCalculationRequest()]);
    expect(fieldText(t, 'target-adjustment'), '-20');
    expect(fieldText(t, 'target-protein-per-kg'), '1.8');
    expect(fieldText(t, 'target-fat-per-kg'), '0.8');
    expect(find.text('1780.0 kcal'), findsOneWidget);
    expect(find.text('2759.0 kcal'), findsOneWidget);
    expect(find.text('-552 kcal'), findsOneWidget);
    expect(find.text('2207 kcal'), findsOneWidget);
    expect(fieldText(t, 'target-kcal'), '2207');
    expect(fieldText(t, 'target-protein'), '144');
    expect(fieldText(t, 'target-fat'), '64');
    expect(fieldText(t, 'target-carbs'), '264');
    // The formula and the inputs it used.
    expect(find.textContaining('Mifflin-St Jeor'), findsOneWidget);
    expect(find.textContaining('80 kg'), findsOneWidget);
    expect(find.textContaining('2 Nov 2026'), findsOneWidget);
    expect(find.textContaining('172.5 cm'), findsOneWidget);
    expect(find.textContaining('36'), findsWidgets);
    expect(find.textContaining('Body fat'), findsNothing);
  });

  testWidgets('bodyFatShownWhenUsed', (t) async {
    final repo = FakeTargetsRepo()
      ..onPreview = (r) async {
        final c = fakeCalculation(r);
        return c.copyWith(
          formula: BmrFormula.katchMcardle,
          inputs: c.inputs.copyWith(
            bodyFatPct: 18.5,
            bodyFatMeasuredOn: DateTime(2026, 10, 30),
          ),
        );
      };
    await _open(t, repo);
    expect(find.textContaining('Katch-McArdle'), findsOneWidget);
    expect(find.textContaining('18.5 %'), findsOneWidget);
    expect(find.textContaining('30 Oct 2026'), findsOneWidget);
  });

  testWidgets('debouncesPreview', (t) async {
    final repo = FakeTargetsRepo();
    await _open(t, repo);
    await t.enterText(find.byKey(const Key('target-adjustment')), '-15');
    await t.pump(const Duration(milliseconds: 300));
    await t.enterText(find.byKey(const Key('target-adjustment')), '-10');
    await t.pump(const Duration(milliseconds: 300));
    expect(repo.previews, hasLength(1));
    // Waiting for the debounce: Save is off.
    expect(_saveEnabled(t), isFalse);
    await t.pump(const Duration(milliseconds: 100));
    expect(repo.previews, hasLength(2));
    expect(
      repo.previews.last,
      const NutritionCalculationRequest(
        adjustmentPct: -10,
        proteinGPerKg: 1.8,
        fatGPerKg: 0.8,
      ),
    );
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(repo.previews, hasLength(2));
    // 2759 − 276
    expect(find.text('2483 kcal'), findsOneWidget);
  });

  testWidgets('staleResponseIgnored', (t) async {
    final repo = FakeTargetsRepo();
    await _open(t, repo);
    final pending = <Completer<NutritionCalculation>>[];
    repo.onPreview = (_) {
      final c = Completer<NutritionCalculation>();
      pending.add(c);
      return c.future;
    };
    await t.enterText(find.byKey(const Key('target-adjustment')), '-15');
    await t.pump(const Duration(milliseconds: 400));
    await t.enterText(find.byKey(const Key('target-adjustment')), '-10');
    await t.pump(const Duration(milliseconds: 400));
    expect(pending, hasLength(2));
    // Requests in flight: Save is off.
    expect(_saveEnabled(t), isFalse);
    pending[1].complete(fakeCalculation(repo.previews[2]));
    await t.pump();
    pending[0].complete(fakeCalculation(repo.previews[1]));
    await t.pumpAndSettle();
    expect(find.text('2483 kcal'), findsOneWidget);
    expect(fieldText(t, 'target-kcal'), '2483');
  });

  testWidgets('manualEditSwitchesLabel', (t) async {
    final repo = FakeTargetsRepo();
    await _open(t, repo);
    expect(find.text('Saved as set manually'), findsNothing);
    await t.enterText(find.byKey(const Key('target-kcal')), '2000');
    await t.pump();
    expect(find.text('Saved as set manually'), findsOneWidget);
    await t.enterText(find.byKey(const Key('target-adjustment')), '-10');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('2483 kcal'), findsOneWidget);
    expect(fieldText(t, 'target-kcal'), '2000');
    await t.tap(find.text('Reset to calculated'));
    await t.pump();
    expect(fieldText(t, 'target-kcal'), '2483');
    expect(find.text('Saved as set manually'), findsNothing);
  });

  testWidgets('saveSendsBody', (t) async {
    final repo = FakeTargetsRepo();
    final outcome = await _open(t, repo);
    await t.enterText(find.byKey(const Key('target-protein')), '150');
    await t.pump();
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(repo.creates, [
      const NutritionTargetRequest(
        kcal: 2207,
        proteinG: 150,
        carbsG: 264,
        fatG: 64,
        calculation: NutritionCalculationRequest(
          adjustmentPct: -20,
          proteinGPerKg: 1.8,
          fatGPerKg: 0.8,
        ),
      ),
    ]);
    expect(outcome.done, isTrue);
    expect(outcome.value, isTrue);
    expect(find.byKey(const Key('target-calculator')), findsNothing);
  });

  testWidgets('cancelReturnsFalse', (t) async {
    final repo = FakeTargetsRepo();
    final outcome = await _open(t, repo);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(outcome.value, isFalse);
    expect(repo.creates, isEmpty);
  });

  testWidgets('missingWeightMessage', (t) async {
    final repo = FakeTargetsRepo()
      ..onPreview = (_) async =>
          throw const ApiError(status: 409, code: 'WEIGHT_REQUIRED');
    await _open(t, repo);
    expect(
      find.text("Add a measurement with the client's weight first."),
      findsOneWidget,
    );
    expect(find.text('Add a measurement in Progress'), findsOneWidget);
    expect(find.text("Change it in the client's profile"), findsNothing);
    expect(t.widget<FilledButton>(_save).onPressed, isNull);
  });

  testWidgets('missingProfileMessage', (t) async {
    final repo = FakeTargetsRepo()
      ..onPreview = (_) async =>
          throw const ApiError(status: 409, code: 'BODY_FAT_REQUIRED');
    await _open(t, repo);
    expect(
      find.textContaining('This formula needs body fat %'),
      findsOneWidget,
    );
    expect(find.text("Change it in the client's profile"), findsOneWidget);
    expect(t.widget<FilledButton>(_save).onPressed, isNull);
  });

  testWidgets('failedPreviewDisablesSave', (t) async {
    final repo = FakeTargetsRepo();
    await _open(t, repo);
    expect(_saveEnabled(t), isTrue);
    repo.onPreview = (_) async => throw const ApiError(
      status: 400,
      code: 'VALIDATION_FAILED',
      fieldErrors: [FieldError('kcal', 'MACROS_EXCEED_KCAL')],
    );
    await t.enterText(find.byKey(const Key('target-protein-per-kg')), '4');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    expect(
      find.text(
        'Protein and fat already exceed these kcal. Lower them or raise the kcal.',
      ),
      findsOneWidget,
    );
    expect(_saveEnabled(t), isFalse);
    // The reason stays on screen (inline, with Retry), not only in a SnackBar.
    await t.pump(const Duration(seconds: 10));
    expect(find.byType(SnackBar), findsNothing);
    expect(
      find.text(
        'Protein and fat already exceed these kcal. Lower them or raise the kcal.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('target-retry')), findsOneWidget);
    expect(_saveEnabled(t), isFalse);
    // The next successful preview enables it again.
    repo.onPreview = null;
    await t.enterText(find.byKey(const Key('target-protein-per-kg')), '2');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    expect(_saveEnabled(t), isTrue);
  });

  testWidgets('networkFailureAfterResultStaysVisible', (t) async {
    final repo = FakeTargetsRepo();
    await _open(t, repo);
    repo.onPreview = (_) async => throw const ApiError(code: 'NETWORK');
    await t.enterText(find.byKey(const Key('target-protein-per-kg')), '3');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    await t.pump(const Duration(seconds: 10));
    expect(find.byKey(const Key('target-retry')), findsOneWidget);
    expect(_saveEnabled(t), isFalse);
    repo.onPreview = null;
    await t.tap(find.byKey(const Key('target-retry')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('target-retry')), findsNothing);
    expect(_saveEnabled(t), isTrue);
  });

  testWidgets('openingErrorRetries', (t) async {
    final repo = FakeTargetsRepo()
      ..onPreview = (_) async => throw const ApiError(code: 'NETWORK');
    await _open(t, repo);
    expect(_saveEnabled(t), isFalse);
    expect(fieldText(t, 'target-adjustment'), '');
    repo.onPreview = null;
    await t.tap(find.byKey(const Key('target-retry')));
    await t.pumpAndSettle();
    expect(repo.previews, [
      const NutritionCalculationRequest(),
      const NutritionCalculationRequest(),
    ]);
    // The first successful preview prefills the parameters.
    expect(fieldText(t, 'target-adjustment'), '-20');
    expect(fieldText(t, 'target-protein-per-kg'), '1.8');
    expect(fieldText(t, 'target-fat-per-kg'), '0.8');
    expect(fieldText(t, 'target-kcal'), '2207');
    expect(find.byKey(const Key('target-retry')), findsNothing);
    expect(_saveEnabled(t), isTrue);
  });

  testWidgets('previewErrorStaysOpen', (t) async {
    final repo = FakeTargetsRepo();
    await _open(t, repo);
    repo.onPreview = (_) async =>
        throw const ApiError(status: 404, code: 'CLIENT_NOT_FOUND');
    await t.enterText(find.byKey(const Key('target-adjustment')), '-10');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    expect(
      find.text('This client is no longer linked to you.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('target-calculator')), findsOneWidget);
  });

  testWidgets('saveErrorStaysOpen', (t) async {
    final repo = FakeTargetsRepo()
      ..onCreate = (_) async =>
          throw const ApiError(status: 404, code: 'CLIENT_NOT_FOUND');
    final outcome = await _open(t, repo);
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(
      find.text('This client is no longer linked to you.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('target-calculator')), findsOneWidget);
    expect(outcome.done, isFalse);
    expect(t.widget<FilledButton>(_save).onPressed, isNotNull);
  });

  testWidgets('narrowIsFullscreen', (t) async {
    await _open(t, FakeTargetsRepo(), size: const Size(390, 844));
    expect(t.getSize(_dialogSurface), const Size(390, 844));
  });

  testWidgets('wideIsDialog', (t) async {
    await _open(t, FakeTargetsRepo());
    expect(t.getSize(_dialogSurface).width, 560);
  });
}
