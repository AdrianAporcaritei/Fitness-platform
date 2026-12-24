// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'two_factor_status.freezed.dart';
part 'two_factor_status.g.dart';

@Freezed()
abstract class TwoFactorStatus with _$TwoFactorStatus {
  const factory TwoFactorStatus({
    required bool enabled,

    /// Unused backup codes; 0 while two-factor login is off.
    required int backupCodesLeft,
  }) = _TwoFactorStatus;
  
  factory TwoFactorStatus.fromJson(Map<String, Object?> json) => _$TwoFactorStatusFromJson(json);
}
