// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiaryEntry _$DiaryEntryFromJson(Map<String, dynamic> json) => _DiaryEntry(
  id: json['id'] as String,
  mealType: MealType.fromJson(json['mealType'] as String),
  kind: MealItemKind.fromJson(json['kind'] as String),
  foodId: json['foodId'] as String?,
  recipeId: json['recipeId'] as String?,
  name: json['name'] as String,
  quantityG: json['quantityG'] as num?,
  portionCount: json['portionCount'] as num?,
  servings: json['servings'] as num?,
  nutrients: Nutrients.fromJson(json['nutrients'] as Map<String, dynamic>),
  editable: json['editable'] as bool,
  loggedAt: DateTime.parse(json['loggedAt'] as String),
);

Map<String, dynamic> _$DiaryEntryToJson(_DiaryEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'mealType': instance.mealType.toJson(),
      'kind': instance.kind.toJson(),
      'foodId': instance.foodId,
      'recipeId': instance.recipeId,
      'name': instance.name,
      'quantityG': instance.quantityG,
      'portionCount': instance.portionCount,
      'servings': instance.servings,
      'nutrients': instance.nutrients.toJson(),
      'editable': instance.editable,
      'loggedAt': instance.loggedAt.toIso8601String(),
    };
