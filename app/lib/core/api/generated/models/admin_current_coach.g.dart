// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_current_coach.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminCurrentCoach _$AdminCurrentCoachFromJson(Map<String, dynamic> json) =>
    _AdminCurrentCoach(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      relationshipStatus: AdminRelationshipStatus.fromJson(
        json['relationshipStatus'] as String,
      ),
    );

Map<String, dynamic> _$AdminCurrentCoachToJson(_AdminCurrentCoach instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'relationshipStatus': instance.relationshipStatus.toJson(),
    };
