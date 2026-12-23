// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'legal_consent.freezed.dart';
part 'legal_consent.g.dart';

@Freezed()
abstract class LegalConsent with _$LegalConsent {
  const factory LegalConsent({
    /// Version (a date) of the terms and privacy policy the user was shown.
    required String version,

    /// Accepts the terms, has read the privacy policy and is at least 18. Must be true.
    required bool terms,

    /// Explicit consent to the processing of health data. Must be true for a CLIENT; ignored for a COACH.
    required bool healthData,
  }) = _LegalConsent;
  
  factory LegalConsent.fromJson(Map<String, Object?> json) => _$LegalConsentFromJson(json);
}
