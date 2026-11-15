// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_item_kind.dart';

part 'meal_item_request.freezed.dart';
part 'meal_item_request.g.dart';

/// FOOD gives foodId plus exactly one of quantityG or portionCount. RECIPE gives recipeId plus servings. Fields of the other kind must be null.
@Freezed()
abstract class MealItemRequest with _$MealItemRequest {
  const factory MealItemRequest({
    required MealItemKind kind,
    String? foodId,

    /// Rounded to 1 decimal.
    num? quantityG,

    /// Number of the food's portions; rounded to 2 decimals. The food must have a portion.
    num? portionCount,
    String? recipeId,

    /// Rounded to 2 decimals.
    num? servings,
  }) = _MealItemRequest;
  
  factory MealItemRequest.fromJson(Map<String, Object?> json) => _$MealItemRequestFromJson(json);
}
