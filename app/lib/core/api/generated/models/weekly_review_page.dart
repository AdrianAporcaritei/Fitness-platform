// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'weekly_review.dart';

part 'weekly_review_page.freezed.dart';
part 'weekly_review_page.g.dart';

@Freezed()
abstract class WeeklyReviewPage with _$WeeklyReviewPage {
  const factory WeeklyReviewPage({
    required List<WeeklyReview> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,

    /// The Monday of the client's current week in their time zone.
    required DateTime currentWeekStart,

    /// The Monday of the week the current relationship started, in the client's time zone; null when the client has no current relationship.
    ///
    required DateTime? firstWeekStart,
  }) = _WeeklyReviewPage;
  
  factory WeeklyReviewPage.fromJson(Map<String, Object?> json) => _$WeeklyReviewPageFromJson(json);
}
