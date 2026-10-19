// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'activity_level.dart';
import 'bmr_formula.dart';
import 'dietary_preference.dart';
import 'sex.dart';

part 'client_profile.freezed.dart';
part 'client_profile.g.dart';

@Freezed()
abstract class ClientProfile with _$ClientProfile {
  const factory ClientProfile({
    required DateTime birthDate,
    required Sex sex,
    required num heightCm,
    required ActivityLevel activityLevel,
    required BmrFormula bmrFormula,
    required DietaryPreference? dietaryPreference,
    required DateTime updatedAt,
  }) = _ClientProfile;
  
  factory ClientProfile.fromJson(Map<String, Object?> json) => _$ClientProfileFromJson(json);
}
