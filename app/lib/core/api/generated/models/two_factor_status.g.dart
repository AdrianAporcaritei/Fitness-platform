// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'two_factor_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TwoFactorStatus _$TwoFactorStatusFromJson(Map<String, dynamic> json) =>
    _TwoFactorStatus(
      enabled: json['enabled'] as bool,
      backupCodesLeft: (json['backupCodesLeft'] as num).toInt(),
    );

Map<String, dynamic> _$TwoFactorStatusToJson(_TwoFactorStatus instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'backupCodesLeft': instance.backupCodesLeft,
    };
