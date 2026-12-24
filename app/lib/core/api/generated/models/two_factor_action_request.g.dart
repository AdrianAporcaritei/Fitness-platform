// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'two_factor_action_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TwoFactorActionRequest _$TwoFactorActionRequestFromJson(
  Map<String, dynamic> json,
) => _TwoFactorActionRequest(
  password: json['password'] as String,
  code: json['code'] as String,
);

Map<String, dynamic> _$TwoFactorActionRequestToJson(
  _TwoFactorActionRequest instance,
) => <String, dynamic>{'password': instance.password, 'code': instance.code};
