// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'food_request.freezed.dart';
part 'food_request.g.dart';

@Freezed()
abstract class FoodRequest with _$FoodRequest {
  const factory FoodRequest({
    required String name,

    /// Rounded to 1 decimal.
    required num kcal100g,

    /// Rounded to 1 decimal.
    required num protein100g,

    /// Rounded to 1 decimal.
    required num carbs100g,

    /// Rounded to 1 decimal. Protein + carbs + fat must not exceed 100.
    required num fat100g,

    /// Rounded to 1 decimal.
    num? fibre100g,

    /// Given together with portionG, or not at all.
    String? portionName,

    /// Rounded to 1 decimal. Given together with portionName, or not at all.
    num? portionG,
  }) = _FoodRequest;
  
  factory FoodRequest.fromJson(Map<String, Object?> json) => _$FoodRequestFromJson(json);
}
