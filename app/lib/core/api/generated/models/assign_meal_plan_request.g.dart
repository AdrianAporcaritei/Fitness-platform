// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assign_meal_plan_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AssignMealPlanRequest _$AssignMealPlanRequestFromJson(
  Map<String, dynamic> json,
) => _AssignMealPlanRequest(
  clientId: json['clientId'] as String,
  startDate: DateTime.parse(json['startDate'] as String),
  lengthDays: (json['lengthDays'] as num).toInt(),
);

Map<String, dynamic> _$AssignMealPlanRequestToJson(
  _AssignMealPlanRequest instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'startDate': instance.startDate.toIso8601String(),
  'lengthDays': instance.lengthDays,
};
