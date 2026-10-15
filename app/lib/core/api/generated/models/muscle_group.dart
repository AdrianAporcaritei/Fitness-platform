// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum()
enum MuscleGroup {
  @JsonValue('CHEST')
  chest('CHEST'),
  @JsonValue('BACK')
  back('BACK'),
  @JsonValue('SHOULDERS')
  shoulders('SHOULDERS'),
  @JsonValue('BICEPS')
  biceps('BICEPS'),
  @JsonValue('TRICEPS')
  triceps('TRICEPS'),
  @JsonValue('FOREARMS')
  forearms('FOREARMS'),
  @JsonValue('ABS')
  abs('ABS'),
  @JsonValue('OBLIQUES')
  obliques('OBLIQUES'),
  @JsonValue('GLUTES')
  glutes('GLUTES'),
  @JsonValue('QUADRICEPS')
  quadriceps('QUADRICEPS'),
  @JsonValue('HAMSTRINGS')
  hamstrings('HAMSTRINGS'),
  @JsonValue('CALVES')
  calves('CALVES'),
  @JsonValue('ADDUCTORS')
  adductors('ADDUCTORS'),
  @JsonValue('ABDUCTORS')
  abductors('ABDUCTORS'),
  @JsonValue('FULL_BODY')
  fullBody('FULL_BODY'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const MuscleGroup(this.json);

  factory MuscleGroup.fromJson(String json) => values.firstWhere(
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
  static List<MuscleGroup> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
