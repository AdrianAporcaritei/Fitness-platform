// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeeklyReview _$WeeklyReviewFromJson(Map<String, dynamic> json) =>
    _WeeklyReview(
      id: json['id'] as String,
      weekStart: DateTime.parse(json['weekStart'] as String),
      rating: (json['rating'] as num).toInt(),
      message: json['message'] as String,
      coach: Author.fromJson(json['coach'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      canEdit: json['canEdit'] as bool,
    );

Map<String, dynamic> _$WeeklyReviewToJson(_WeeklyReview instance) =>
    <String, dynamic>{
      'id': instance.id,
      'weekStart': instance.weekStart.toIso8601String(),
      'rating': instance.rating,
      'message': instance.message,
      'coach': instance.coach.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'canEdit': instance.canEdit,
    };
