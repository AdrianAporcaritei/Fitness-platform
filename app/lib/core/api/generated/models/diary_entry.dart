// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_item_kind.dart';
import 'meal_type.dart';
import 'nutrients.dart';

part 'diary_entry.freezed.dart';
part 'diary_entry.g.dart';

/// An extra food or recipe the client logged, with a nutrient snapshot taken at logging time.
@Freezed()
abstract class DiaryEntry with _$DiaryEntry {
  const factory DiaryEntry({
    required String id,
    required MealType mealType,
    required MealItemKind kind,

    /// Informative link; null for a recipe entry or after the food was deleted.
    required String? foodId,

    /// Informative link; null for a food entry or after the recipe was deleted.
    required String? recipeId,

    /// Name snapshot in the client's language at logging time.
    required String name,

    /// Grams (FOOD only).
    required num? quantityG,

    /// Portions (FOOD only, when entered as portions).
    required num? portionCount,

    /// Servings (RECIPE only).
    required num? servings,
    required Nutrients nutrients,

    /// False when the source is gone or no longer allowed, so the amount cannot change.
    required bool editable,
    required DateTime loggedAt,
  }) = _DiaryEntry;
  
  factory DiaryEntry.fromJson(Map<String, Object?> json) => _$DiaryEntryFromJson(json);
}
