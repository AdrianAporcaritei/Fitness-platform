// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'meal_type.dart';

part 'diary_entry_patch_request.freezed.dart';
part 'diary_entry_patch_request.g.dart';

/// At least one field. Amount fields must match the entry kind; `quantityG` and `portionCount` are mutually exclusive.
@Freezed()
abstract class DiaryEntryPatchRequest with _$DiaryEntryPatchRequest {
  const factory DiaryEntryPatchRequest({
    MealType? mealType,
    num? quantityG,
    num? portionCount,
    num? servings,
  }) = _DiaryEntryPatchRequest;
  
  factory DiaryEntryPatchRequest.fromJson(Map<String, Object?> json) => _$DiaryEntryPatchRequestFromJson(json);
}
