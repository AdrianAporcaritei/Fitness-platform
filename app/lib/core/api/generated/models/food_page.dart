// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'food.dart';

part 'food_page.freezed.dart';
part 'food_page.g.dart';

@Freezed()
abstract class FoodPage with _$FoodPage {
  const factory FoodPage({
    required List<Food> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _FoodPage;
  
  factory FoodPage.fromJson(Map<String, Object?> json) => _$FoodPageFromJson(json);
}
