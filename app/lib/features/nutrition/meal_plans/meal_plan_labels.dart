import '../../../core/api/generated/export.dart';
import '../../../core/l10n/app_localizations.dart';

String mealTypeLabel(AppLocalizations l, MealType t) => switch (t) {
  MealType.breakfast => l.mealTypeBreakfast,
  MealType.lunch => l.mealTypeLunch,
  MealType.dinner => l.mealTypeDinner,
  MealType.snack => l.mealTypeSnack,
  MealType.$unknown => '',
};

/// "7 days" / "1 zi".
String mealPlanDaysLabel(AppLocalizations l, int n) => l.mealPlanDaysCount(n);
