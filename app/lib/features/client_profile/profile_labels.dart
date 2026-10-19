import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';

// One label per generated enum value; `$unknown` (a value this app version
// does not know) renders as empty.

String sexLabel(AppLocalizations l, Sex v) => switch (v) {
  Sex.male => l.sex_MALE,
  Sex.female => l.sex_FEMALE,
  Sex.$unknown => '',
};

String activityLevelLabel(AppLocalizations l, ActivityLevel v) => switch (v) {
  ActivityLevel.sedentary => l.activityLevel_SEDENTARY,
  ActivityLevel.light => l.activityLevel_LIGHT,
  ActivityLevel.moderate => l.activityLevel_MODERATE,
  ActivityLevel.active => l.activityLevel_ACTIVE,
  ActivityLevel.veryActive => l.activityLevel_VERY_ACTIVE,
  ActivityLevel.$unknown => '',
};

String bmrFormulaLabel(AppLocalizations l, BmrFormula v) => switch (v) {
  BmrFormula.mifflinStJeor => l.bmrFormula_MIFFLIN_ST_JEOR,
  BmrFormula.harrisBenedictOriginal => l.bmrFormula_HARRIS_BENEDICT_ORIGINAL,
  BmrFormula.harrisBenedictRevised => l.bmrFormula_HARRIS_BENEDICT_REVISED,
  BmrFormula.katchMcardle => l.bmrFormula_KATCH_MCARDLE,
  BmrFormula.cunningham => l.bmrFormula_CUNNINGHAM,
  BmrFormula.schofield => l.bmrFormula_SCHOFIELD,
  BmrFormula.oxford => l.bmrFormula_OXFORD,
  BmrFormula.$unknown => '',
};

String dietLabel(AppLocalizations l, DietaryPreference v) => switch (v) {
  DietaryPreference.vegetarian => l.diet_VEGETARIAN,
  DietaryPreference.vegan => l.diet_VEGAN,
  DietaryPreference.pescatarian => l.diet_PESCATARIAN,
  DietaryPreference.$unknown => '',
};

String healthNoteTypeLabel(AppLocalizations l, HealthNoteType v) => switch (v) {
  HealthNoteType.injury => l.healthNoteType_INJURY,
  HealthNoteType.limitation => l.healthNoteType_LIMITATION,
  HealthNoteType.other => l.healthNoteType_OTHER,
  HealthNoteType.$unknown => '',
};

String goalTypeLabel(AppLocalizations l, GoalType v) => switch (v) {
  GoalType.weightLoss => l.goalType_WEIGHT_LOSS,
  GoalType.muscleGain => l.goalType_MUSCLE_GAIN,
  GoalType.maintenance => l.goalType_MAINTENANCE,
  GoalType.performance => l.goalType_PERFORMANCE,
  GoalType.custom => l.goalType_CUSTOM,
  GoalType.$unknown => '',
};

String goalUnitLabel(AppLocalizations l, GoalUnit v) => switch (v) {
  GoalUnit.kg => l.goalUnit_KG,
  GoalUnit.cm => l.goalUnit_CM,
  GoalUnit.percent => l.goalUnit_PERCENT,
  GoalUnit.$unknown => '',
};

String goalStatusLabel(AppLocalizations l, GoalStatus v) => switch (v) {
  GoalStatus.active => l.goalStatus_ACTIVE,
  GoalStatus.achieved => l.goalStatus_ACHIEVED,
  GoalStatus.abandoned => l.goalStatus_ABANDONED,
  GoalStatus.$unknown => '',
};

String authorRoleLabel(AppLocalizations l, AuthorRole v) => switch (v) {
  AuthorRole.coach => l.roleCoach,
  AuthorRole.client => l.roleClient,
  AuthorRole.admin => l.roleAdmin,
  AuthorRole.$unknown => '',
};

/// "Ana Pop · Coach"; "Former user" when the author's account is gone.
String authorLabel(AppLocalizations l, Author? author) => author == null
    ? l.authorFormerUser
    : l.authorLine(
        '${author.firstName} ${author.lastName}',
        authorRoleLabel(l, author.role),
      );
