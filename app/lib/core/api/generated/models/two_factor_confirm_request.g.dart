// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'two_factor_confirm_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TwoFactorConfirmRequest _$TwoFactorConfirmRequestFromJson(
  Map<String, dynamic> json,
) => _TwoFactorConfirmRequest(
  code: json['code'] as String,
  refreshToken: json['refreshToken'] as String,
);

Map<String, dynamic> _$TwoFactorConfirmRequestToJson(
  _TwoFactorConfirmRequest instance,
) => <String, dynamic>{
  'code': instance.code,
  'refreshToken': instance.refreshToken,
};
