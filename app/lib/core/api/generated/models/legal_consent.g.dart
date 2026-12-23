// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_consent.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LegalConsent _$LegalConsentFromJson(Map<String, dynamic> json) =>
    _LegalConsent(
      version: json['version'] as String,
      terms: json['terms'] as bool,
      healthData: json['healthData'] as bool,
    );

Map<String, dynamic> _$LegalConsentToJson(_LegalConsent instance) =>
    <String, dynamic>{
      'version': instance.version,
      'terms': instance.terms,
      'healthData': instance.healthData,
    };
