// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_code_list.freezed.dart';
part 'backup_code_list.g.dart';

@Freezed()
abstract class BackupCodeList with _$BackupCodeList {
  const factory BackupCodeList({
    /// Ten codes in the form XXXXX-XXXXX, each valid once.
    required List<String> backupCodes,
  }) = _BackupCodeList;
  
  factory BackupCodeList.fromJson(Map<String, Object?> json) => _$BackupCodeListFromJson(json);
}
