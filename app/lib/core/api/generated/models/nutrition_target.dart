// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author.dart';
import 'nutrition_calculation.dart';
import 'nutrition_target_origin.dart';

part 'nutrition_target.freezed.dart';
part 'nutrition_target.g.dart';

@Freezed()
abstract class NutritionTarget with _$NutritionTarget {
  const factory NutritionTarget({
    required String id,
    required DateTime validFrom,
    required int kcal,
    required num proteinG,
    required num carbsG,
    required num fatG,
    required NutritionTargetOrigin origin,
    required DateTime createdAt,

    /// Null while the target is in force.
    DateTime? validTo,

    /// The coach who set it; null after their account was deleted.
    Author? setBy,

    /// Null for a hand-typed target.
    NutritionCalculation? calculation,
  }) = _NutritionTarget;
  
  factory NutritionTarget.fromJson(Map<String, Object?> json) => _$NutritionTargetFromJson(json);
}
