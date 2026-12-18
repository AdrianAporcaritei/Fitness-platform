// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_nutrition_day_review_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SetNutritionDayReviewRequest _$SetNutritionDayReviewRequestFromJson(
  Map<String, dynamic> json,
) => _SetNutritionDayReviewRequest(
  verdict: NutritionVerdict.fromJson(json['verdict'] as String),
  message: json['message'] as String?,
);

Map<String, dynamic> _$SetNutritionDayReviewRequestToJson(
  _SetNutritionDayReviewRequest instance,
) => <String, dynamic>{
  'verdict': instance.verdict.toJson(),
  'message': instance.message,
};
