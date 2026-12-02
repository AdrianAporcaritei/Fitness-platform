// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_entry_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiaryEntryRequest _$DiaryEntryRequestFromJson(Map<String, dynamic> json) =>
    _DiaryEntryRequest(
      mealType: MealType.fromJson(json['mealType'] as String),
      foodId: json['foodId'] as String?,
      recipeId: json['recipeId'] as String?,
      quantityG: json['quantityG'] as num?,
      portionCount: json['portionCount'] as num?,
      servings: json['servings'] as num?,
    );

Map<String, dynamic> _$DiaryEntryRequestToJson(_DiaryEntryRequest instance) =>
    <String, dynamic>{
      'mealType': instance.mealType.toJson(),
      'foodId': instance.foodId,
      'recipeId': instance.recipeId,
      'quantityG': instance.quantityG,
      'portionCount': instance.portionCount,
      'servings': instance.servings,
    };
