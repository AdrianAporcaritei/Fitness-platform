// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal_item_ingredient_add.freezed.dart';
part 'meal_item_ingredient_add.g.dart';

/// A food plus exactly one of quantityG or portionCount.
@Freezed()
abstract class MealItemIngredientAdd with _$MealItemIngredientAdd {
  const factory MealItemIngredientAdd({
    required String foodId,

    /// Rounded to 1 decimal.
    num? quantityG,

    /// Rounded to 2 decimals. The food must have a portion.
    num? portionCount,
  }) = _MealItemIngredientAdd;
  
  factory MealItemIngredientAdd.fromJson(Map<String, Object?> json) => _$MealItemIngredientAddFromJson(json);
}
