// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'activity_level.dart';
import 'bmr_formula.dart';
import 'dietary_preference.dart';
import 'sex.dart';

part 'save_client_profile_request.freezed.dart';
part 'save_client_profile_request.g.dart';

@Freezed()
abstract class SaveClientProfileRequest with _$SaveClientProfileRequest {
  const factory SaveClientProfileRequest({
    /// Age must be 14-100 full years, counted from today in the client's own timezone.
    required DateTime birthDate,
    required Sex sex,
    required num heightCm,
    required ActivityLevel activityLevel,
    DietaryPreference? dietaryPreference,
    BmrFormula? bmrFormula,
  }) = _SaveClientProfileRequest;
  
  factory SaveClientProfileRequest.fromJson(Map<String, Object?> json) => _$SaveClientProfileRequestFromJson(json);
}
