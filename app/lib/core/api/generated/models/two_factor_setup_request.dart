// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'two_factor_setup_request.freezed.dart';
part 'two_factor_setup_request.g.dart';

@Freezed()
abstract class TwoFactorSetupRequest with _$TwoFactorSetupRequest {
  const factory TwoFactorSetupRequest({
    /// The caller's own password.
    required String password,
  }) = _TwoFactorSetupRequest;
  
  factory TwoFactorSetupRequest.fromJson(Map<String, Object?> json) => _$TwoFactorSetupRequestFromJson(json);
}
