import 'package:ana_fit_lab/core/api/generated/export.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:ana_fit_lab/features/client_profile/profile_labels.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locale in const ['en', 'ro']) {
    final l = lookupAppLocalizations(Locale(locale));
    test('every enum value has a label ($locale)', () {
      final labels = <String>[
        for (final v in Sex.$valuesDefined) sexLabel(l, v),
        for (final v in ActivityLevel.$valuesDefined) activityLevelLabel(l, v),
        for (final v in BmrFormula.$valuesDefined) bmrFormulaLabel(l, v),
        for (final v in DietaryPreference.$valuesDefined) dietLabel(l, v),
        for (final v in HealthNoteType.$valuesDefined)
          healthNoteTypeLabel(l, v),
        for (final v in GoalType.$valuesDefined) goalTypeLabel(l, v),
        for (final v in GoalUnit.$valuesDefined) goalUnitLabel(l, v),
        for (final v in GoalStatus.$valuesDefined) goalStatusLabel(l, v),
      ];
      expect(labels.length, 2 + 5 + 7 + 3 + 3 + 5 + 3 + 3);
      expect(labels, everyElement(isNotEmpty));
    });
  }

  test('BMR formula and unit labels', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ro = lookupAppLocalizations(const Locale('ro'));
    expect(
      bmrFormulaLabel(en, BmrFormula.harrisBenedictRevised),
      'Harris-Benedict (revised)',
    );
    expect(
      bmrFormulaLabel(ro, BmrFormula.harrisBenedictRevised),
      'Harris-Benedict (revizuită)',
    );
    expect(goalUnitLabel(en, GoalUnit.percent), '%');
  });
}
