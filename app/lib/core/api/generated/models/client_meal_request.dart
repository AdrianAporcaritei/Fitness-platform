// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_type.dart';

part 'client_meal_request.freezed.dart';
part 'client_meal_request.g.dart';

@Freezed()
abstract class ClientMealRequest with _$ClientMealRequest {
  const factory ClientMealRequest({
    required MealType mealType,

    /// Trimmed; blank is stored as null.
    String? name,

    /// HH:mm, the client's wall-clock time.
    String? timeOfDay,
  }) = _ClientMealRequest;
  
  factory ClientMealRequest.fromJson(Map<String, Object?> json) => _$ClientMealRequestFromJson(json);
}
