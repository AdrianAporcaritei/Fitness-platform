// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_item.dart';
import 'meal_type.dart';
import 'nutrients.dart';

part 'meal.freezed.dart';
part 'meal.g.dart';

@Freezed()
abstract class Meal with _$Meal {
  const factory Meal({
    required String id,
    required MealType mealType,
    required String? name,

    /// HH:mm.
    required String? timeOfDay,

    /// Set only on client plan copies; null on templates and when not ticked.
    required DateTime? eatenAt,
    required List<MealItem> items,
    required Nutrients totals,
  }) = _Meal;
  
  factory Meal.fromJson(Map<String, Object?> json) => _$MealFromJson(json);
}
