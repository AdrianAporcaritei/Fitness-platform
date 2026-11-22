import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/errors/api_error.dart';
import 'package:ana_fit_lab/features/nutrition/targets/manual_target_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'target_dialog_support.dart';

Future<DialogOutcome> _open(
  WidgetTester t,
  FakeTargetsRepo repo, {
  String locale = 'en',
}) => pumpTargetDialog(t, repo, showManualTargetDialog, locale: locale);

Future<void> _fill(
  WidgetTester t, {
  String kcal = '2100',
  String protein = '150',
  String carbs = '200',
  String fat = '70',
}) async {
  await t.enterText(find.byKey(const Key('manual-kcal')), kcal);
  await t.enterText(find.byKey(const Key('manual-protein')), protein);
  await t.enterText(find.byKey(const Key('manual-carbs')), carbs);
  await t.enterText(find.byKey(const Key('manual-fat')), fat);
}

Finder get _save => find.byKey(const Key('manual-save'));

void main() {
  testWidgets('validatesRanges', (t) async {
    final repo = FakeTargetsRepo();
    final outcome = await _open(t, repo);
    await _fill(t, kcal: '799', protein: '1000.1', carbs: '12.25', fat: '');
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(
      find.text('This value is out of the allowed range.'),
      findsNWidgets(3),
    );
    expect(find.text('Required'), findsOneWidget);
    expect(repo.creates, isEmpty);
    expect(outcome.done, isFalse);
  });

  testWidgets('savesWithoutCalculation', (t) async {
    final repo = FakeTargetsRepo();
    final outcome = await _open(t, repo);
    await _fill(t);
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(repo.creates, [
      const NutritionTargetRequest(
        kcal: 2100,
        proteinG: 150,
        carbsG: 200,
        fatG: 70,
      ),
    ]);
    expect(repo.creates.single.calculation, isNull);
    expect(outcome.value, isTrue);
  });

  testWidgets('romanianAcceptsComma', (t) async {
    final repo = FakeTargetsRepo();
    await _open(t, repo, locale: 'ro');
    await _fill(t, protein: '120,5');
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(repo.creates.single.proteinG, 120.5);
  });

  testWidgets('saveErrorStaysOpen', (t) async {
    final repo = FakeTargetsRepo()
      ..onCreate = (_) async =>
          throw const ApiError(status: 404, code: 'CLIENT_NOT_FOUND');
    final outcome = await _open(t, repo);
    await _fill(t);
    await t.tap(_save);
    await t.pumpAndSettle();
    expect(
      find.text('This client is no longer linked to you.'),
      findsOneWidget,
    );
    expect(outcome.done, isFalse);
  });

  testWidgets('cancelReturnsFalse', (t) async {
    final outcome = await _open(t, FakeTargetsRepo());
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(outcome.value, isFalse);
  });
}
