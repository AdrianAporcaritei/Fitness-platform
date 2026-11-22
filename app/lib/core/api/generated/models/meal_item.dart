// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'food_owner.dart';
import 'meal_item_ingredient.dart';
import 'meal_item_kind.dart';
import 'nutrients.dart';

part 'meal_item.freezed.dart';
part 'meal_item.g.dart';

/// The food fields are null for a RECIPE item and the recipe fields are null for a FOOD item.
@Freezed()
abstract class MealItem with _$MealItem {
  const factory MealItem({
    required String id,
    required MealItemKind kind,
    required String? foodId,

    /// In the request's language.
    required String? foodName,
    required FoodOwner? foodOwner,
    required bool? foodDeleted,

    /// The food's current portion.
    required String? portionName,

    /// The food's current portion.
    required num? portionG,
    required num? quantityG,

    /// Set when the item was entered in portions.
    required num? portionCount,
    required String? recipeId,

    /// As written.
    required String? recipeTitle,
    required bool? recipeDeleted,
    required num? servings,

    /// The planned grams; null when the client added the item (and always null in templates).
    required num? originalQuantityG,

    /// The planned portions; null when the client added the item.
    required num? originalPortionCount,

    /// The planned servings; null when the client added the item.
    required num? originalServings,
    required bool addedByClient,

    /// The client removed this planned item; it no longer counts toward the totals.
    required bool removed,
    required Nutrients nutrients,

    /// The copied recipe ingredients; empty for a FOOD item.
    required List<MealItemIngredient> ingredients,
  }) = _MealItem;
  
  factory MealItem.fromJson(Map<String, Object?> json) => _$MealItemFromJson(json);
}
