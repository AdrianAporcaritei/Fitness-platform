// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'admin_current_coach.dart';
import 'admin_user_role.dart';
import 'admin_user_status.dart';

part 'admin_user.freezed.dart';
part 'admin_user.g.dart';

/// Account data only. It never holds health data or content.
@Freezed()
abstract class AdminUser with _$AdminUser {
  const factory AdminUser({
    required String id,
    required String email,
    required String firstName,
    required String lastName,
    required AdminUserRole role,
    required AdminUserStatus status,

    /// ro or en.
    required String locale,

    /// When the account signed up.
    required DateTime createdAt,
    DateTime? emailVerifiedAt,

    /// The later of the last login and the last session renewal.
    DateTime? lastActiveAt,

    /// Coach accounts only; the number of ACTIVE and PAUSED clients.
    int? clientCount,

    /// Client accounts only; null without an ACTIVE or PAUSED relationship.
    AdminCurrentCoach? currentCoach,
  }) = _AdminUser;
  
  factory AdminUser.fromJson(Map<String, Object?> json) => _$AdminUserFromJson(json);
}
