// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_plan_workout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AddPlanWorkoutRequest _$AddPlanWorkoutRequestFromJson(
  Map<String, dynamic> json,
) => _AddPlanWorkoutRequest(
  libraryWorkoutId: json['libraryWorkoutId'] as String,
  dayIndex: (json['dayIndex'] as num).toInt(),
);

Map<String, dynamic> _$AddPlanWorkoutRequestToJson(
  _AddPlanWorkoutRequest instance,
) => <String, dynamic>{
  'libraryWorkoutId': instance.libraryWorkoutId,
  'dayIndex': instance.dayIndex,
};
