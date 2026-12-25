// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_workout.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TodayWorkout _$TodayWorkoutFromJson(Map<String, dynamic> json) =>
    _TodayWorkout(
      clientId: json['clientId'] as String,
      clientName: json['clientName'] as String,
      workout: ClientWorkoutSummary.fromJson(
        json['workout'] as Map<String, dynamic>,
      ),
      clientAvatar: json['clientAvatar'] as String?,
    );

Map<String, dynamic> _$TodayWorkoutToJson(_TodayWorkout instance) =>
    <String, dynamic>{
      'clientId': instance.clientId,
      'clientName': instance.clientName,
      'workout': instance.workout.toJson(),
      'clientAvatar': instance.clientAvatar,
    };
