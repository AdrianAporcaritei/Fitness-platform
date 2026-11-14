// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'food_owner.dart';

part 'food.freezed.dart';
part 'food.g.dart';

@Freezed()
abstract class Food with _$Food {
  const factory Food({
    required String id,
    required String name,
    required num kcal100g,
    required num protein100g,
    required num carbs100g,
    required num fat100g,
    required num? fibre100g,
    required String? portionName,
    required num? portionG,
    required FoodOwner owner,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Food;
  
  factory Food.fromJson(Map<String, Object?> json) => _$FoodFromJson(json);
}
