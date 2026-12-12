// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum()
enum AttentionReasonType {
  @JsonValue('MISSED_WORKOUTS')
  missedWorkouts('MISSED_WORKOUTS'),
  @JsonValue('NO_FOOD_LOGGED')
  noFoodLogged('NO_FOOD_LOGGED'),
  @JsonValue('OFF_TARGET')
  offTarget('OFF_TARGET'),
  @JsonValue('NOTHING_SCHEDULED')
  nothingScheduled('NOTHING_SCHEDULED'),
  @JsonValue('INVITATION_EXPIRED')
  invitationExpired('INVITATION_EXPIRED'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const AttentionReasonType(this.json);

  factory AttentionReasonType.fromJson(String json) => values.firstWhere(
        (e) => e.json == json,
        orElse: () => $unknown,
      );

  final String? json;
  String toJson() {
    final value = json;
    if (value == null) {
      throw StateError('Cannot convert enum value with null JSON representation to String. '
          'This usually happens for \$unknown or @JsonValue(null) entries.');
    }
    return value as String;
  }

  @override
  String toString() => json?.toString() ?? super.toString();
  /// Returns all defined enum values excluding the $unknown value.
  static List<AttentionReasonType> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
