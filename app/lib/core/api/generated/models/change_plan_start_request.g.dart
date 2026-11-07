// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_plan_start_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChangePlanStartRequest _$ChangePlanStartRequestFromJson(
  Map<String, dynamic> json,
) => _ChangePlanStartRequest(
  startDate: DateTime.parse(json['startDate'] as String),
);

Map<String, dynamic> _$ChangePlanStartRequestToJson(
  _ChangePlanStartRequest instance,
) => <String, dynamic>{'startDate': instance.startDate.toIso8601String()};
