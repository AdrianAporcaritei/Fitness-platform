// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum()
enum BmrFormula {
  @JsonValue('MIFFLIN_ST_JEOR')
  mifflinStJeor('MIFFLIN_ST_JEOR'),
  @JsonValue('HARRIS_BENEDICT_ORIGINAL')
  harrisBenedictOriginal('HARRIS_BENEDICT_ORIGINAL'),
  @JsonValue('HARRIS_BENEDICT_REVISED')
  harrisBenedictRevised('HARRIS_BENEDICT_REVISED'),
  @JsonValue('KATCH_MCARDLE')
  katchMcardle('KATCH_MCARDLE'),
  @JsonValue('CUNNINGHAM')
  cunningham('CUNNINGHAM'),
  @JsonValue('SCHOFIELD')
  schofield('SCHOFIELD'),
  @JsonValue('OXFORD')
  oxford('OXFORD'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const BmrFormula(this.json);

  factory BmrFormula.fromJson(String json) => values.firstWhere(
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
  static List<BmrFormula> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
