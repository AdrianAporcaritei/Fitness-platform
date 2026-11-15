// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'food_owner.dart';

part 'recipe_ingredient.freezed.dart';
part 'recipe_ingredient.g.dart';

@Freezed()
abstract class RecipeIngredient with _$RecipeIngredient {
  const factory RecipeIngredient({
    required String id,
    required String foodId,

    /// In the request's language.
    required String foodName,
    required FoodOwner foodOwner,
    required bool foodDeleted,

    /// The food's current portion.
    required String? portionName,

    /// The food's current portion.
    required num? portionG,
    required num quantityG,

    /// Set when the ingredient was entered in portions.
    required num? portionCount,

    /// For this amount.
    required num kcal,
    required num proteinG,
    required num carbsG,
    required num fatG,
    required num fibreG,
  }) = _RecipeIngredient;
  
  factory RecipeIngredient.fromJson(Map<String, Object?> json) => _$RecipeIngredientFromJson(json);
}
