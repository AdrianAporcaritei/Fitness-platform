// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'two_factor_action_request.freezed.dart';
part 'two_factor_action_request.g.dart';

@Freezed()
abstract class TwoFactorActionRequest with _$TwoFactorActionRequest {
  const factory TwoFactorActionRequest({
    /// The caller's own password.
    required String password,

    /// A 6-digit code from the authenticator app (spaces are ignored), or an unused backup code (any case, spaces and dashes ignored).
    required String code,
  }) = _TwoFactorActionRequest;
  
  factory TwoFactorActionRequest.fromJson(Map<String, Object?> json) => _$TwoFactorActionRequestFromJson(json);
}
