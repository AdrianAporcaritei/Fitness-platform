// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'recipe_summary.dart';

part 'recipe_page.freezed.dart';
part 'recipe_page.g.dart';

@Freezed()
abstract class RecipePage with _$RecipePage {
  const factory RecipePage({
    required List<RecipeSummary> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _RecipePage;
  
  factory RecipePage.fromJson(Map<String, Object?> json) => _$RecipePageFromJson(json);
}
