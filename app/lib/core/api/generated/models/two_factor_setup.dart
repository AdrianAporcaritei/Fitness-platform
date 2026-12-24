// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'two_factor_setup.freezed.dart';
part 'two_factor_setup.g.dart';

@Freezed()
abstract class TwoFactorSetup with _$TwoFactorSetup {
  const factory TwoFactorSetup({
    /// The key in Base32, for typing into an authenticator app.
    required String secret,

    /// The content of the QR code. It contains the key.
    required String otpauthUri,
  }) = _TwoFactorSetup;
  
  factory TwoFactorSetup.fromJson(Map<String, Object?> json) => _$TwoFactorSetupFromJson(json);
}
