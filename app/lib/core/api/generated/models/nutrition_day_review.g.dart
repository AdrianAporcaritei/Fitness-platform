// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_day_review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NutritionDayReview _$NutritionDayReviewFromJson(Map<String, dynamic> json) =>
    _NutritionDayReview(
      id: json['id'] as String,
      day: DateTime.parse(json['day'] as String),
      verdict: NutritionVerdict.fromJson(json['verdict'] as String),
      message: json['message'] as String?,
      coach: Author.fromJson(json['coach'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      canEdit: json['canEdit'] as bool,
    );

Map<String, dynamic> _$NutritionDayReviewToJson(_NutritionDayReview instance) =>
    <String, dynamic>{
      'id': instance.id,
      'day': instance.day.toIso8601String(),
      'verdict': instance.verdict.toJson(),
      'message': instance.message,
      'coach': instance.coach.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'canEdit': instance.canEdit,
    };
