// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'admin_relationship_status.dart';

part 'admin_current_coach.freezed.dart';
part 'admin_current_coach.g.dart';

@Freezed()
abstract class AdminCurrentCoach with _$AdminCurrentCoach {
  const factory AdminCurrentCoach({
    required String id,
    required String firstName,
    required String lastName,
    required AdminRelationshipStatus relationshipStatus,
  }) = _AdminCurrentCoach;
  
  factory AdminCurrentCoach.fromJson(Map<String, Object?> json) => _$AdminCurrentCoachFromJson(json);
}
