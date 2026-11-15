// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// OWN = the caller's food, COACH = the client's coach's food, CLIENT = the client's food (seen by their coach), LIBRARY = a built-in food (read-only, name in the caller's language).
@JsonEnum()
enum FoodOwner {
  @JsonValue('OWN')
  own('OWN'),
  @JsonValue('COACH')
  coach('COACH'),
  @JsonValue('CLIENT')
  client('CLIENT'),
  /// The name has been replaced because it contains a keyword. Original name: `LIBRARY`.
  @JsonValue('LIBRARY')
  valueLibrary('LIBRARY'),
  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const FoodOwner(this.json);

  factory FoodOwner.fromJson(String json) => values.firstWhere(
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
  static List<FoodOwner> get $valuesDefined => values.where((value) => value != $unknown).toList();
}
