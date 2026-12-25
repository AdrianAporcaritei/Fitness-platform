// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_response_locale.dart';
import 'user_response_role.dart';
import 'user_response_status.dart';

part 'user_response.freezed.dart';
part 'user_response.g.dart';

@Freezed()
abstract class UserResponse with _$UserResponse {
  const factory UserResponse({
    required String id,
    required String email,
    required UserResponseRole role,
    required UserResponseStatus status,
    required String firstName,
    required String lastName,
    required UserResponseLocale locale,

    /// IANA time zone name.
    required String timezone,

    /// The current legal texts are not accepted yet; see POST /me/consents. Always false for an ADMIN.
    required bool consentRequired,

    /// Key of a built-in avatar; null shows initials.
    String? avatar,

    /// New email waiting for confirmation from its own address; null when there is none.
    String? pendingEmail,
  }) = _UserResponse;
  
  factory UserResponse.fromJson(Map<String, Object?> json) => _$UserResponseFromJson(json);
}
