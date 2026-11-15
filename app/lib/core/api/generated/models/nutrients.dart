// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'nutrients.freezed.dart';
part 'nutrients.g.dart';

@Freezed()
abstract class Nutrients with _$Nutrients {
  const factory Nutrients({
    required num kcal,
    required num proteinG,
    required num carbsG,
    required num fatG,
    required num fibreG,
  }) = _Nutrients;
  
  factory Nutrients.fromJson(Map<String, Object?> json) => _$NutrientsFromJson(json);
}
