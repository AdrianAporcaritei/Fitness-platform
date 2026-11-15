// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'recipe_ingredient_request.dart';
import 'recipe_visibility.dart';

part 'recipe_request.freezed.dart';
part 'recipe_request.g.dart';

@Freezed()
abstract class RecipeRequest with _$RecipeRequest {
  const factory RecipeRequest({
    required String title,
    required int servings,
    required RecipeVisibility visibility,
    required List<RecipeIngredientRequest> ingredients,
    String? description,
    String? instructions,
    int? prepMinutes,
    int? cookMinutes,
  }) = _RecipeRequest;
  
  factory RecipeRequest.fromJson(Map<String, Object?> json) => _$RecipeRequestFromJson(json);
}
