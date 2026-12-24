// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_code_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupCodeList _$BackupCodeListFromJson(Map<String, dynamic> json) =>
    _BackupCodeList(
      backupCodes: (json['backupCodes'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$BackupCodeListToJson(_BackupCodeList instance) =>
    <String, dynamic>{'backupCodes': instance.backupCodes};
