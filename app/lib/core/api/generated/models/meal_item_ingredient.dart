// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'food_owner.dart';
import 'nutrients.dart';

part 'meal_item_ingredient.freezed.dart';
part 'meal_item_ingredient.g.dart';

/// One ingredient of a RECIPE item, copied from the recipe when the day was saved.
@Freezed()
abstract class MealItemIngredient with _$MealItemIngredient {
  const factory MealItemIngredient({
    required String id,
    required String foodId,

    /// In the request's language.
    required String foodName,
    required FoodOwner foodOwner,
    required bool foodDeleted,
    required num quantityG,

    /// Set when the ingredient was entered in portions.
    required num? portionCount,

    /// The planned grams; null when the client added the ingredient (and always null in templates).
    required num? originalQuantityG,
    required bool addedByClient,

    /// The client removed this planned ingredient; it no longer counts toward the item's values.
    required bool removed,
    required Nutrients nutrients,
  }) = _MealItemIngredient;
  
  factory MealItemIngredient.fromJson(Map<String, Object?> json) => _$MealItemIngredientFromJson(json);
}
