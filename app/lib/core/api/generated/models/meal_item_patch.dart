// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal_item_patch.freezed.dart';
part 'meal_item_patch.g.dart';

/// Exactly one field. quantityG or portionCount for a FOOD item, servings for a RECIPE item, removed (client only, planned items only).
@Freezed()
abstract class MealItemPatch with _$MealItemPatch {
  const factory MealItemPatch({
    /// Rounded to 1 decimal.
    num? quantityG,

    /// Rounded to 2 decimals. The food must have a portion.
    num? portionCount,

    /// Rounded to 2 decimals.
    num? servings,
    bool? removed,
  }) = _MealItemPatch;
  
  factory MealItemPatch.fromJson(Map<String, Object?> json) => _$MealItemPatchFromJson(json);
}
