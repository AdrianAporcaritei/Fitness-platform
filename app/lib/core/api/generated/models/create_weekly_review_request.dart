// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_weekly_review_request.freezed.dart';
part 'create_weekly_review_request.g.dart';

@Freezed()
abstract class CreateWeeklyReviewRequest with _$CreateWeeklyReviewRequest {
  const factory CreateWeeklyReviewRequest({
    /// Must be a Monday, not after the client's current week, and not before the relationship's first week.
    required DateTime weekStart,
    required int rating,

    /// Trimmed; 1-2000 characters after trimming.
    required String message,
  }) = _CreateWeeklyReviewRequest;
  
  factory CreateWeeklyReviewRequest.fromJson(Map<String, Object?> json) => _$CreateWeeklyReviewRequestFromJson(json);
}
