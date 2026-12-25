// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientSummary _$ClientSummaryFromJson(Map<String, dynamic> json) =>
    _ClientSummary(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String,
      relationshipStatus: json['relationshipStatus'] == null
          ? null
          : ClientSummaryRelationshipStatus.fromJson(
              json['relationshipStatus'] as String?,
            ),
      canWrite: json['canWrite'] as bool,
      avatar: json['avatar'] as String?,
    );

Map<String, dynamic> _$ClientSummaryToJson(_ClientSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'email': instance.email,
      'relationshipStatus': instance.relationshipStatus?.toJson(),
      'canWrite': instance.canWrite,
      'avatar': instance.avatar,
    };
