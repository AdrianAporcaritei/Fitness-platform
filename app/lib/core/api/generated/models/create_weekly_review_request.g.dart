// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_weekly_review_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateWeeklyReviewRequest _$CreateWeeklyReviewRequestFromJson(
  Map<String, dynamic> json,
) => _CreateWeeklyReviewRequest(
  weekStart: DateTime.parse(json['weekStart'] as String),
  rating: (json['rating'] as num).toInt(),
  message: json['message'] as String,
);

Map<String, dynamic> _$CreateWeeklyReviewRequestToJson(
  _CreateWeeklyReviewRequest instance,
) => <String, dynamic>{
  'weekStart': instance.weekStart.toIso8601String(),
  'rating': instance.rating,
  'message': instance.message,
};
