import '../../../core/api/generated/export.dart' hide MealPlanPage;

/// Protein, carbs and fat as fractions (0-1) of their combined kcal
/// (protein x 4, carbs x 4, fat x 9). All zero when there are no macros.
typedef MacroShares = ({double protein, double carbs, double fat});

MacroShares macroShares(Nutrients t) {
  final p = t.proteinG.toDouble() * 4;
  final c = t.carbsG.toDouble() * 4;
  final f = t.fatG.toDouble() * 9;
  final total = p + c + f;
  if (total <= 0) return (protein: 0, carbs: 0, fat: 0);
  return (protein: p / total, carbs: c / total, fat: f / total);
}
