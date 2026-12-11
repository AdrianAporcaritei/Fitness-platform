// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_next_workout.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OverviewNextWorkout _$OverviewNextWorkoutFromJson(Map<String, dynamic> json) =>
    _OverviewNextWorkout(
      id: json['id'] as String,
      name: json['name'] as String,
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$OverviewNextWorkoutToJson(
  _OverviewNextWorkout instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'date': instance.date.toIso8601String(),
};
