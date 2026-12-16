// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_weekly_review_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateWeeklyReviewRequest _$UpdateWeeklyReviewRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateWeeklyReviewRequest(
  rating: (json['rating'] as num).toInt(),
  message: json['message'] as String,
);

Map<String, dynamic> _$UpdateWeeklyReviewRequestToJson(
  _UpdateWeeklyReviewRequest instance,
) => <String, dynamic>{'rating': instance.rating, 'message': instance.message};
