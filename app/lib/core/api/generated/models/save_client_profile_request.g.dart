// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_client_profile_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SaveClientProfileRequest _$SaveClientProfileRequestFromJson(
  Map<String, dynamic> json,
) => _SaveClientProfileRequest(
  birthDate: DateTime.parse(json['birthDate'] as String),
  sex: Sex.fromJson(json['sex'] as String),
  heightCm: json['heightCm'] as num,
  activityLevel: ActivityLevel.fromJson(json['activityLevel'] as String),
  dietaryPreference: json['dietaryPreference'] == null
      ? null
      : DietaryPreference.fromJson(json['dietaryPreference'] as String),
  bmrFormula: json['bmrFormula'] == null
      ? null
      : BmrFormula.fromJson(json['bmrFormula'] as String),
);

Map<String, dynamic> _$SaveClientProfileRequestToJson(
  _SaveClientProfileRequest instance,
) => <String, dynamic>{
  'birthDate': instance.birthDate.toIso8601String(),
  'sex': instance.sex.toJson(),
  'heightCm': instance.heightCm,
  'activityLevel': instance.activityLevel.toJson(),
  'dietaryPreference': instance.dietaryPreference?.toJson(),
  'bmrFormula': instance.bmrFormula?.toJson(),
};
