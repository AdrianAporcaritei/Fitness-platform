// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coach_dashboard.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CoachDashboard _$CoachDashboardFromJson(Map<String, dynamic> json) =>
    _CoachDashboard(
      clients: DashboardClients.fromJson(
        json['clients'] as Map<String, dynamic>,
      ),
      week: DashboardWeek.fromJson(json['week'] as Map<String, dynamic>),
      foodToday: DashboardFoodToday.fromJson(
        json['foodToday'] as Map<String, dynamic>,
      ),
      today: (json['today'] as List<dynamic>)
          .map((e) => TodayWorkout.fromJson(e as Map<String, dynamic>))
          .toList(),
      attention: (json['attention'] as List<dynamic>)
          .map((e) => AttentionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CoachDashboardToJson(_CoachDashboard instance) =>
    <String, dynamic>{
      'clients': instance.clients.toJson(),
      'week': instance.week.toJson(),
      'foodToday': instance.foodToday.toJson(),
      'today': instance.today.map((e) => e.toJson()).toList(),
      'attention': instance.attention.map((e) => e.toJson()).toList(),
    };
