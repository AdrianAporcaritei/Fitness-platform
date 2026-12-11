// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_overview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClientOverview _$ClientOverviewFromJson(Map<String, dynamic> json) =>
    _ClientOverview(
      date: DateTime.parse(json['date'] as String),
      today: DateTime.parse(json['today'] as String),
      weekStart: DateTime.parse(json['weekStart'] as String),
      canAct: json['canAct'] as bool,
      inProgress: json['inProgress'] == null
          ? null
          : ClientWorkoutSummary.fromJson(
              json['inProgress'] as Map<String, dynamic>,
            ),
      day: OverviewDay.fromJson(json['day'] as Map<String, dynamic>),
      week: OverviewWeek.fromJson(json['week'] as Map<String, dynamic>),
      weight: json['weight'] == null
          ? null
          : OverviewWeight.fromJson(json['weight'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ClientOverviewToJson(_ClientOverview instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'today': instance.today.toIso8601String(),
      'weekStart': instance.weekStart.toIso8601String(),
      'canAct': instance.canAct,
      'inProgress': instance.inProgress?.toJson(),
      'day': instance.day.toJson(),
      'week': instance.week.toJson(),
      'weight': instance.weight?.toJson(),
    };
