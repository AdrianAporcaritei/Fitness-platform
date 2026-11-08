// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finish_workout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FinishWorkoutRequest _$FinishWorkoutRequestFromJson(
  Map<String, dynamic> json,
) => _FinishWorkoutRequest(
  perceivedExertion: (json['perceivedExertion'] as num?)?.toInt(),
  rating: (json['rating'] as num?)?.toInt(),
  comment: json['comment'] as String?,
);

Map<String, dynamic> _$FinishWorkoutRequestToJson(
  _FinishWorkoutRequest instance,
) => <String, dynamic>{
  'perceivedExertion': instance.perceivedExertion,
  'rating': instance.rating,
  'comment': instance.comment,
};
