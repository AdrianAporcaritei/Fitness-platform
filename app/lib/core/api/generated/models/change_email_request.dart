// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'change_email_request.freezed.dart';
part 'change_email_request.g.dart';

@Freezed()
abstract class ChangeEmailRequest with _$ChangeEmailRequest {
  const factory ChangeEmailRequest({
    required String newEmail,
    required String currentPassword,
  }) = _ChangeEmailRequest;
  
  factory ChangeEmailRequest.fromJson(Map<String, Object?> json) => _$ChangeEmailRequestFromJson(json);
}
