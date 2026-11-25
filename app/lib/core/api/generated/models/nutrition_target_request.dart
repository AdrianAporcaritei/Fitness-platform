// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'nutrition_calculation_request.dart';

part 'nutrition_target_request.freezed.dart';
part 'nutrition_target_request.g.dart';

@Freezed()
abstract class NutritionTargetRequest with _$NutritionTargetRequest {
  const factory NutritionTargetRequest({
    required int kcal,
    required num proteinG,
    required num carbsG,
    required num fatG,
    NutritionCalculationRequest? calculation,
  }) = _NutritionTargetRequest;
  
  factory NutritionTargetRequest.fromJson(Map<String, Object?> json) => _$NutritionTargetRequestFromJson(json);
}
