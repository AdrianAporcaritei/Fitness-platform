// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'recipe_ingredient.dart';
import 'recipe_language.dart';
import 'recipe_visibility.dart';

part 'recipe.freezed.dart';
part 'recipe.g.dart';

@Freezed()
abstract class Recipe with _$Recipe {
  const factory Recipe({
    required String id,
    required String title,
    required RecipeLanguage language,
    required String? description,
    required String? instructions,
    required int servings,
    required int? prepMinutes,
    required int? cookMinutes,
    required RecipeVisibility visibility,

    /// Per serving.
    required num kcal,
    required num proteinG,
    required num carbsG,
    required num fatG,
    required num fibreG,
    required List<RecipeIngredient> ingredients,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Recipe;
  
  factory Recipe.fromJson(Map<String, Object?> json) => _$RecipeFromJson(json);
}
