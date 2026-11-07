// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assign_workout_plan_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AssignWorkoutPlanRequest _$AssignWorkoutPlanRequestFromJson(
  Map<String, dynamic> json,
) => _AssignWorkoutPlanRequest(
  clientId: json['clientId'] as String,
  startDate: DateTime.parse(json['startDate'] as String),
);

Map<String, dynamic> _$AssignWorkoutPlanRequestToJson(
  _AssignWorkoutPlanRequest instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'startDate': instance.startDate.toIso8601String(),
};
