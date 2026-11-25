// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'activity_level.dart';
import 'sex.dart';

part 'nutrition_calculation_inputs.freezed.dart';
part 'nutrition_calculation_inputs.g.dart';

/// The values a calculation used.
@Freezed()
abstract class NutritionCalculationInputs with _$NutritionCalculationInputs {
  const factory NutritionCalculationInputs({
    required num weightKg,
    required DateTime weightMeasuredOn,
    required num heightCm,
    required int ageYears,
    required Sex sex,
    required ActivityLevel activityLevel,
    required int adjustmentPct,
    required num proteinGPerKg,
    required num fatGPerKg,

    /// Null when the formula does not use body fat.
    num? bodyFatPct,
    DateTime? bodyFatMeasuredOn,
  }) = _NutritionCalculationInputs;
  
  factory NutritionCalculationInputs.fromJson(Map<String, Object?> json) => _$NutritionCalculationInputsFromJson(json);
}
