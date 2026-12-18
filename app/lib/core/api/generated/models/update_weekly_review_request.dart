// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_weekly_review_request.freezed.dart';
part 'update_weekly_review_request.g.dart';

@Freezed()
abstract class UpdateWeeklyReviewRequest with _$UpdateWeeklyReviewRequest {
  const factory UpdateWeeklyReviewRequest({
    required int rating,

    /// Trimmed; 1-2000 characters after trimming.
    required String message,
  }) = _UpdateWeeklyReviewRequest;
  
  factory UpdateWeeklyReviewRequest.fromJson(Map<String, Object?> json) => _$UpdateWeeklyReviewRequestFromJson(json);
}
