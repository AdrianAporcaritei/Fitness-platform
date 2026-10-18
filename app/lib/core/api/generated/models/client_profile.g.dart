// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientProfile _$ClientProfileFromJson(Map<String, dynamic> json) =>
    _ClientProfile(
      birthDate: DateTime.parse(json['birthDate'] as String),
      sex: Sex.fromJson(json['sex'] as String),
      heightCm: json['heightCm'] as num,
      activityLevel: ActivityLevel.fromJson(json['activityLevel'] as String),
      bmrFormula: BmrFormula.fromJson(json['bmrFormula'] as String),
      dietaryPreference: json['dietaryPreference'] == null
          ? null
          : DietaryPreference.fromJson(json['dietaryPreference'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ClientProfileToJson(_ClientProfile instance) =>
    <String, dynamic>{
      'birthDate': instance.birthDate.toIso8601String(),
      'sex': instance.sex.toJson(),
      'heightCm': instance.heightCm,
      'activityLevel': instance.activityLevel.toJson(),
      'bmrFormula': instance.bmrFormula.toJson(),
      'dietaryPreference': instance.dietaryPreference?.toJson(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
