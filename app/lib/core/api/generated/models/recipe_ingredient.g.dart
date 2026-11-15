// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_ingredient.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecipeIngredient _$RecipeIngredientFromJson(Map<String, dynamic> json) =>
    _RecipeIngredient(
      id: json['id'] as String,
      foodId: json['foodId'] as String,
      foodName: json['foodName'] as String,
      foodOwner: FoodOwner.fromJson(json['foodOwner'] as String),
      foodDeleted: json['foodDeleted'] as bool,
      portionName: json['portionName'] as String?,
      portionG: json['portionG'] as num?,
      quantityG: json['quantityG'] as num,
      portionCount: json['portionCount'] as num?,
      kcal: json['kcal'] as num,
      proteinG: json['proteinG'] as num,
      carbsG: json['carbsG'] as num,
      fatG: json['fatG'] as num,
      fibreG: json['fibreG'] as num,
    );

Map<String, dynamic> _$RecipeIngredientToJson(_RecipeIngredient instance) =>
    <String, dynamic>{
      'id': instance.id,
      'foodId': instance.foodId,
      'foodName': instance.foodName,
      'foodOwner': instance.foodOwner.toJson(),
      'foodDeleted': instance.foodDeleted,
      'portionName': instance.portionName,
      'portionG': instance.portionG,
      'quantityG': instance.quantityG,
      'portionCount': instance.portionCount,
      'kcal': instance.kcal,
      'proteinG': instance.proteinG,
      'carbsG': instance.carbsG,
      'fatG': instance.fatG,
      'fibreG': instance.fibreG,
    };
