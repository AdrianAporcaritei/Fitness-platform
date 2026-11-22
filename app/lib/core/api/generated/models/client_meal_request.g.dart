// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_meal_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientMealRequest _$ClientMealRequestFromJson(Map<String, dynamic> json) =>
    _ClientMealRequest(
      mealType: MealType.fromJson(json['mealType'] as String),
      name: json['name'] as String?,
      timeOfDay: json['timeOfDay'] as String?,
    );

Map<String, dynamic> _$ClientMealRequestToJson(_ClientMealRequest instance) =>
    <String, dynamic>{
      'mealType': instance.mealType.toJson(),
      'name': instance.name,
      'timeOfDay': instance.timeOfDay,
    };
