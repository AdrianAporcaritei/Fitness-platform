// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal_item_ingredient_patch.freezed.dart';
part 'meal_item_ingredient_patch.g.dart';

/// Exactly one field.
@Freezed()
abstract class MealItemIngredientPatch with _$MealItemIngredientPatch {
  const factory MealItemIngredientPatch({
    /// Rounded to 1 decimal.
    num? quantityG,

    /// Rounded to 2 decimals. The food must have a portion.
    num? portionCount,
    bool? removed,
  }) = _MealItemIngredientPatch;
  
  factory MealItemIngredientPatch.fromJson(Map<String, Object?> json) => _$MealItemIngredientPatchFromJson(json);
}
