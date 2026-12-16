// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_day_reviews.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NutritionDayReviews _$NutritionDayReviewsFromJson(Map<String, dynamic> json) =>
    _NutritionDayReviews(
      date: DateTime.parse(json['date'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => NutritionDayReview.fromJson(e as Map<String, dynamic>))
          .toList(),
      canWrite: json['canWrite'] as bool,
    );

Map<String, dynamic> _$NutritionDayReviewsToJson(
  _NutritionDayReviews instance,
) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'items': instance.items.map((e) => e.toJson()).toList(),
  'canWrite': instance.canWrite,
};
