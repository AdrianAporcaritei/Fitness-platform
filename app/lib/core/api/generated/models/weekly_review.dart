// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'author.dart';

part 'weekly_review.freezed.dart';
part 'weekly_review.g.dart';

/// A coach's review of one calendar week (Monday to Sunday, by the client's date).
@Freezed()
abstract class WeeklyReview with _$WeeklyReview {
  const factory WeeklyReview({
    required String id,

    /// The Monday of the reviewed week.
    required DateTime weekStart,
    required int rating,
    required String message,
    required Author coach,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// True only when the caller is the author and the relationship is ACTIVE.
    required bool canEdit,
  }) = _WeeklyReview;
  
  factory WeeklyReview.fromJson(Map<String, Object?> json) => _$WeeklyReviewFromJson(json);
}
