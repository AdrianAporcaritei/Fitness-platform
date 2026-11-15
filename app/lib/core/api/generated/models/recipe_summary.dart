// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'recipe_visibility.dart';

part 'recipe_summary.freezed.dart';
part 'recipe_summary.g.dart';

@Freezed()
abstract class RecipeSummary with _$RecipeSummary {
  const factory RecipeSummary({
    required String id,
    required String title,
    required int servings,
    required RecipeVisibility visibility,

    /// Per serving.
    required num kcal,
    required num proteinG,
    required num carbsG,
    required num fatG,
    required num fibreG,
    required DateTime updatedAt,
  }) = _RecipeSummary;
  
  factory RecipeSummary.fromJson(Map<String, Object?> json) => _$RecipeSummaryFromJson(json);
}
