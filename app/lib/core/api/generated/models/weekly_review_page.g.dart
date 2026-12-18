// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_review_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WeeklyReviewPage _$WeeklyReviewPageFromJson(Map<String, dynamic> json) =>
    _WeeklyReviewPage(
      items: (json['items'] as List<dynamic>)
          .map((e) => WeeklyReview.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      totalItems: (json['totalItems'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      currentWeekStart: DateTime.parse(json['currentWeekStart'] as String),
      firstWeekStart: json['firstWeekStart'] == null
          ? null
          : DateTime.parse(json['firstWeekStart'] as String),
    );

Map<String, dynamic> _$WeeklyReviewPageToJson(_WeeklyReviewPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'page': instance.page,
      'size': instance.size,
      'totalItems': instance.totalItems,
      'totalPages': instance.totalPages,
      'currentWeekStart': instance.currentWeekStart.toIso8601String(),
      'firstWeekStart': instance.firstWeekStart?.toIso8601String(),
    };
