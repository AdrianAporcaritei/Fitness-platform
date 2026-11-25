// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'bmr_formula.dart';
import 'nutrition_calculation_inputs.dart';

part 'nutrition_calculation.freezed.dart';
part 'nutrition_calculation.g.dart';

@Freezed()
abstract class NutritionCalculation with _$NutritionCalculation {
  const factory NutritionCalculation({
    required BmrFormula formula,
    required NutritionCalculationInputs inputs,

    /// kcal/day, one decimal.
    required num bmr,

    /// kcal/day, one decimal.
    required num tdee,
    required int adjustmentKcal,
    required int kcal,
    required num proteinG,
    required num carbsG,
    required num fatG,
  }) = _NutritionCalculation;
  
  factory NutritionCalculation.fromJson(Map<String, Object?> json) => _$NutritionCalculationFromJson(json);
}
