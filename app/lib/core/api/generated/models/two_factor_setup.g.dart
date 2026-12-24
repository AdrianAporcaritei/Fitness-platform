// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'two_factor_setup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TwoFactorSetup _$TwoFactorSetupFromJson(Map<String, dynamic> json) =>
    _TwoFactorSetup(
      secret: json['secret'] as String,
      otpauthUri: json['otpauthUri'] as String,
    );

Map<String, dynamic> _$TwoFactorSetupToJson(_TwoFactorSetup instance) =>
    <String, dynamic>{
      'secret': instance.secret,
      'otpauthUri': instance.otpauthUri,
    };
