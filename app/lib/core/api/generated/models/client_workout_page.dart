// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'client_workout_summary.dart';

part 'client_workout_page.freezed.dart';
part 'client_workout_page.g.dart';

@Freezed()
abstract class ClientWorkoutPage with _$ClientWorkoutPage {
  const factory ClientWorkoutPage({
    required List<ClientWorkoutSummary> items,
    required int page,
    required int size,
    required int totalItems,
    required int totalPages,
  }) = _ClientWorkoutPage;
  
  factory ClientWorkoutPage.fromJson(Map<String, Object?> json) => _$ClientWorkoutPageFromJson(json);
}
