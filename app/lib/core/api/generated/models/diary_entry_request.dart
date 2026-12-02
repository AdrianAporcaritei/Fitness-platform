// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_type.dart';

part 'diary_entry_request.freezed.dart';
part 'diary_entry_request.g.dart';

/// Exactly one of `foodId` / `recipeId`. For a food, exactly one of `quantityG` (1-5000) / `portionCount` (0.25-50, only for foods with a portion size). For a recipe, `servings` (0.25-20) is required; `quantityG` and `portionCount` are not allowed.
@Freezed()
abstract class DiaryEntryRequest with _$DiaryEntryRequest {
  const factory DiaryEntryRequest({
    required MealType mealType,
    String? foodId,
    String? recipeId,
    num? quantityG,
    num? portionCount,
    num? servings,
  }) = _DiaryEntryRequest;
  
  factory DiaryEntryRequest.fromJson(Map<String, Object?> json) => _$DiaryEntryRequestFromJson(json);
}
