// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipe_ingredient_request.freezed.dart';
part 'recipe_ingredient_request.g.dart';

/// Give exactly one of quantityG or portionCount.
@Freezed()
abstract class RecipeIngredientRequest with _$RecipeIngredientRequest {
  const factory RecipeIngredientRequest({
    required String foodId,

    /// Rounded to 1 decimal.
    num? quantityG,

    /// Number of the food's portions; rounded to 2 decimals. The food must have a portion.
    num? portionCount,
  }) = _RecipeIngredientRequest;
  
  factory RecipeIngredientRequest.fromJson(Map<String, Object?> json) => _$RecipeIngredientRequestFromJson(json);
}
