// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'coach_signup_setting.freezed.dart';
part 'coach_signup_setting.g.dart';

@Freezed()
abstract class CoachSignupSetting with _$CoachSignupSetting {
  const factory CoachSignupSetting({
    /// Whether anyone may sign up as a coach.
    required bool enabled,
  }) = _CoachSignupSetting;
  
  factory CoachSignupSetting.fromJson(Map<String, Object?> json) => _$CoachSignupSettingFromJson(json);
}
