// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author.dart';
import 'nutrition_verdict.dart';

part 'nutrition_day_review.freezed.dart';
part 'nutrition_day_review.g.dart';

/// A coach's feedback on what the client ate on one day (the client's calendar date).
@Freezed()
abstract class NutritionDayReview with _$NutritionDayReview {
  const factory NutritionDayReview({
    required String id,
    required DateTime day,
    required NutritionVerdict verdict,
    required String? message,
    required Author coach,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// True only when the caller is the author, a COACH, and the relationship is ACTIVE.
    required bool canEdit,
  }) = _NutritionDayReview;
  
  factory NutritionDayReview.fromJson(Map<String, Object?> json) => _$NutritionDayReviewFromJson(json);
}
