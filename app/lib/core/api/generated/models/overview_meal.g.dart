// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_meal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OverviewMeal _$OverviewMealFromJson(Map<String, dynamic> json) =>
    _OverviewMeal(
      name: json['name'] as String?,
      mealType: MealType.fromJson(json['mealType'] as String),
      foods: (json['foods'] as List<dynamic>).map((e) => e as String).toList(),
      moreFoods: (json['moreFoods'] as num).toInt(),
      kcal: json['kcal'] as num,
      eaten: json['eaten'] as bool,
    );

Map<String, dynamic> _$OverviewMealToJson(_OverviewMeal instance) =>
    <String, dynamic>{
      'name': instance.name,
      'mealType': instance.mealType.toJson(),
      'foods': instance.foods,
      'moreFoods': instance.moreFoods,
      'kcal': instance.kcal,
      'eaten': instance.eaten,
    };
