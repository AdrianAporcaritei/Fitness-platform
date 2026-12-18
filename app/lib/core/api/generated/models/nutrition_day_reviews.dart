// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'nutrition_day_review.dart';

part 'nutrition_day_reviews.freezed.dart';
part 'nutrition_day_reviews.g.dart';

@Freezed()
abstract class NutritionDayReviews with _$NutritionDayReviews {
  const factory NutritionDayReviews({
    required DateTime date,

    /// Every coach's feedback for the day, oldest `createdAt` first.
    required List<NutritionDayReview> items,

    /// True only for a COACH with write access (ACTIVE) when the day is not in the future and not before the current relationship started.
    ///
    required bool canWrite,
  }) = _NutritionDayReviews;
  
  factory NutritionDayReviews.fromJson(Map<String, Object?> json) => _$NutritionDayReviewsFromJson(json);
}
