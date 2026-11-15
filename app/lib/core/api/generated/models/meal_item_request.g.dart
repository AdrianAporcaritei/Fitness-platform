// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_item_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MealItemRequest _$MealItemRequestFromJson(Map<String, dynamic> json) =>
    _MealItemRequest(
      kind: MealItemKind.fromJson(json['kind'] as String),
      foodId: json['foodId'] as String?,
      quantityG: json['quantityG'] as num?,
      portionCount: json['portionCount'] as num?,
      recipeId: json['recipeId'] as String?,
      servings: json['servings'] as num?,
    );

Map<String, dynamic> _$MealItemRequestToJson(_MealItemRequest instance) =>
    <String, dynamic>{
      'kind': instance.kind.toJson(),
      'foodId': instance.foodId,
      'quantityG': instance.quantityG,
      'portionCount': instance.portionCount,
      'recipeId': instance.recipeId,
      'servings': instance.servings,
    };
