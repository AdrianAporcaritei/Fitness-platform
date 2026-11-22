// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'nutrition_calculation_request.freezed.dart';
part 'nutrition_calculation_request.g.dart';

/// Calculation parameters. Absent values use the defaults described on the preview endpoint.
@Freezed()
abstract class NutritionCalculationRequest with _$NutritionCalculationRequest {
  const factory NutritionCalculationRequest({
    int? adjustmentPct,
    num? proteinGPerKg,
    num? fatGPerKg,
  }) = _NutritionCalculationRequest;
  
  factory NutritionCalculationRequest.fromJson(Map<String, Object?> json) => _$NutritionCalculationRequestFromJson(json);
}
