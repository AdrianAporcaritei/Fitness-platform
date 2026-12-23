// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminUser _$AdminUserFromJson(Map<String, dynamic> json) => _AdminUser(
  id: json['id'] as String,
  email: json['email'] as String,
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  role: AdminUserRole.fromJson(json['role'] as String),
  status: AdminUserStatus.fromJson(json['status'] as String),
  locale: json['locale'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  emailVerifiedAt: json['emailVerifiedAt'] == null
      ? null
      : DateTime.parse(json['emailVerifiedAt'] as String),
  lastActiveAt: json['lastActiveAt'] == null
      ? null
      : DateTime.parse(json['lastActiveAt'] as String),
  clientCount: (json['clientCount'] as num?)?.toInt(),
  currentCoach: json['currentCoach'] == null
      ? null
      : AdminCurrentCoach.fromJson(
          json['currentCoach'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$AdminUserToJson(_AdminUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'role': instance.role.toJson(),
      'status': instance.status.toJson(),
      'locale': instance.locale,
      'createdAt': instance.createdAt.toIso8601String(),
      'emailVerifiedAt': instance.emailVerifiedAt?.toIso8601String(),
      'lastActiveAt': instance.lastActiveAt?.toIso8601String(),
      'clientCount': instance.clientCount,
      'currentCoach': instance.currentCoach?.toJson(),
    };
