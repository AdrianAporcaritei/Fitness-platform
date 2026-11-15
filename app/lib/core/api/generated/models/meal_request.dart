// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_item_request.dart';
import 'meal_type.dart';

part 'meal_request.freezed.dart';
part 'meal_request.g.dart';

@Freezed()
abstract class MealRequest with _$MealRequest {
  const factory MealRequest({
    required MealType mealType,

    /// In order; a meal may have no items.
    required List<MealItemRequest> items,

    /// Trimmed; blank is stored as null.
    String? name,

    /// HH:mm, the client's wall-clock time.
    String? timeOfDay,
  }) = _MealRequest;
  
  factory MealRequest.fromJson(Map<String, Object?> json) => _$MealRequestFromJson(json);
}
