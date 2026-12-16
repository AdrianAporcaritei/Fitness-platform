// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'nutrition_verdict.dart';

part 'set_nutrition_day_review_request.freezed.dart';
part 'set_nutrition_day_review_request.g.dart';

@Freezed()
abstract class SetNutritionDayReviewRequest with _$SetNutritionDayReviewRequest {
  const factory SetNutritionDayReviewRequest({
    required NutritionVerdict verdict,

    /// Trimmed; blank is stored as null; at most 2000 characters after trimming.
    String? message,
  }) = _SetNutritionDayReviewRequest;
  
  factory SetNutritionDayReviewRequest.fromJson(Map<String, Object?> json) => _$SetNutritionDayReviewRequestFromJson(json);
}
