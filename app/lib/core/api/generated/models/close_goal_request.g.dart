// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'close_goal_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CloseGoalRequest _$CloseGoalRequestFromJson(Map<String, dynamic> json) =>
    _CloseGoalRequest(status: GoalStatus.fromJson(json['status'] as String));

Map<String, dynamic> _$CloseGoalRequestToJson(_CloseGoalRequest instance) =>
    <String, dynamic>{'status': instance.status.toJson()};
