// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'meal_eaten_request.freezed.dart';
part 'meal_eaten_request.g.dart';

@Freezed()
abstract class MealEatenRequest with _$MealEatenRequest {
  const factory MealEatenRequest({
    required bool eaten,
  }) = _MealEatenRequest;
  
  factory MealEatenRequest.fromJson(Map<String, Object?> json) => _$MealEatenRequestFromJson(json);
}
