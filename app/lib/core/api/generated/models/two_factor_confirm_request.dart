// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'two_factor_confirm_request.freezed.dart';
part 'two_factor_confirm_request.g.dart';

@Freezed()
abstract class TwoFactorConfirmRequest with _$TwoFactorConfirmRequest {
  const factory TwoFactorConfirmRequest({
    /// The 6-digit code the authenticator app shows; spaces are ignored.
    required String code,

    /// Refresh token of the current session; that session is kept.
    required String refreshToken,
  }) = _TwoFactorConfirmRequest;
  
  factory TwoFactorConfirmRequest.fromJson(Map<String, Object?> json) => _$TwoFactorConfirmRequestFromJson(json);
}
