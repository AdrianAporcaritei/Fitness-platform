// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_time.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LastTime _$LastTimeFromJson(Map<String, dynamic> json) => _LastTime(
  date: DateTime.parse(json['date'] as String),
  sets: (json['sets'] as List<dynamic>)
      .map((e) => LastTimeSet.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$LastTimeToJson(_LastTime instance) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'sets': instance.sets.map((e) => e.toJson()).toList(),
};
