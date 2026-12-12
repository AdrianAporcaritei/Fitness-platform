// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coach_dashboard.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CoachDashboard {

 DashboardClients get clients; DashboardWeek get week; DashboardFoodToday get foodToday;/// The coach's workouts dated on each ACTIVE client's today, any status. By start time (untimed last), then client name, then creation order.
 List<TodayWorkout> get today;/// Items that need the coach, already sorted. Clients first, then invitations.
 List<AttentionItem> get attention;
/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoachDashboardCopyWith<CoachDashboard> get copyWith => _$CoachDashboardCopyWithImpl<CoachDashboard>(this as CoachDashboard, _$identity);

  /// Serializes this CoachDashboard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CoachDashboard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoachDashboard&&(identical(other.clients, _this.clients) || other.clients == _this.clients)&&(identical(other.week, _this.week) || other.week == _this.week)&&(identical(other.foodToday, _this.foodToday) || other.foodToday == _this.foodToday)&&const DeepCollectionEquality().equals(other.today, _this.today)&&const DeepCollectionEquality().equals(other.attention, _this.attention));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CoachDashboard;
  return Object.hash(runtimeType,_this.clients,_this.week,_this.foodToday,const DeepCollectionEquality().hash(_this.today),const DeepCollectionEquality().hash(_this.attention));
}

@override
String toString() {
  final _this = this as CoachDashboard;
  return 'CoachDashboard(clients: ${_this.clients}, week: ${_this.week}, foodToday: ${_this.foodToday}, today: ${_this.today}, attention: ${_this.attention})';
}


}

/// @nodoc
abstract mixin class $CoachDashboardCopyWith<$Res>  {
  factory $CoachDashboardCopyWith(CoachDashboard value, $Res Function(CoachDashboard) _then) = _$CoachDashboardCopyWithImpl;
@useResult
$Res call({
 DashboardClients clients, DashboardWeek week, DashboardFoodToday foodToday, List<TodayWorkout> today, List<AttentionItem> attention
});


$DashboardClientsCopyWith<$Res> get clients;$DashboardWeekCopyWith<$Res> get week;$DashboardFoodTodayCopyWith<$Res> get foodToday;

}
/// @nodoc
class _$CoachDashboardCopyWithImpl<$Res>
    implements $CoachDashboardCopyWith<$Res> {
  _$CoachDashboardCopyWithImpl(this._self, this._then);

  final CoachDashboard _self;
  final $Res Function(CoachDashboard) _then;

/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clients = null,Object? week = null,Object? foodToday = null,Object? today = null,Object? attention = null,}) {
  return _then(CoachDashboard(
clients: null == clients ? _self.clients : clients // ignore: cast_nullable_to_non_nullable
as DashboardClients,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as DashboardWeek,foodToday: null == foodToday ? _self.foodToday : foodToday // ignore: cast_nullable_to_non_nullable
as DashboardFoodToday,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as List<TodayWorkout>,attention: null == attention ? _self.attention : attention // ignore: cast_nullable_to_non_nullable
as List<AttentionItem>,
  ));
}
/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardClientsCopyWith<$Res> get clients {
  
  return $DashboardClientsCopyWith<$Res>(_self.clients, (value) {
    return _then(_self.copyWith(clients: value));
  });
}/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardWeekCopyWith<$Res> get week {
  
  return $DashboardWeekCopyWith<$Res>(_self.week, (value) {
    return _then(_self.copyWith(week: value));
  });
}/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardFoodTodayCopyWith<$Res> get foodToday {
  
  return $DashboardFoodTodayCopyWith<$Res>(_self.foodToday, (value) {
    return _then(_self.copyWith(foodToday: value));
  });
}
}


/// Adds pattern-matching-related methods to [CoachDashboard].
extension CoachDashboardPatterns on CoachDashboard {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoachDashboard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoachDashboard() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoachDashboard value)  $default,){
final _that = this;
switch (_that) {
case _CoachDashboard():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoachDashboard value)?  $default,){
final _that = this;
switch (_that) {
case _CoachDashboard() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DashboardClients clients,  DashboardWeek week,  DashboardFoodToday foodToday,  List<TodayWorkout> today,  List<AttentionItem> attention)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CoachDashboard() when $default != null:
return $default(_that.clients,_that.week,_that.foodToday,_that.today,_that.attention);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DashboardClients clients,  DashboardWeek week,  DashboardFoodToday foodToday,  List<TodayWorkout> today,  List<AttentionItem> attention)  $default,) {final _that = this;
switch (_that) {
case _CoachDashboard():
return $default(_that.clients,_that.week,_that.foodToday,_that.today,_that.attention);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DashboardClients clients,  DashboardWeek week,  DashboardFoodToday foodToday,  List<TodayWorkout> today,  List<AttentionItem> attention)?  $default,) {final _that = this;
switch (_that) {
case _CoachDashboard() when $default != null:
return $default(_that.clients,_that.week,_that.foodToday,_that.today,_that.attention);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CoachDashboard implements CoachDashboard {
  const _CoachDashboard({required this.clients, required this.week, required this.foodToday, required  List<TodayWorkout> today, required  List<AttentionItem> attention}): _today = today,_attention = attention;
  factory _CoachDashboard.fromJson(Map<String, dynamic> json) => _$CoachDashboardFromJson(json);

@override final  DashboardClients clients;
@override final  DashboardWeek week;
@override final  DashboardFoodToday foodToday;
/// The coach's workouts dated on each ACTIVE client's today, any status. By start time (untimed last), then client name, then creation order.
 final  List<TodayWorkout> _today;
/// The coach's workouts dated on each ACTIVE client's today, any status. By start time (untimed last), then client name, then creation order.
@override List<TodayWorkout> get today {
  if (_today is EqualUnmodifiableListView) return _today;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_today);
}

/// Items that need the coach, already sorted. Clients first, then invitations.
 final  List<AttentionItem> _attention;
/// Items that need the coach, already sorted. Clients first, then invitations.
@override List<AttentionItem> get attention {
  if (_attention is EqualUnmodifiableListView) return _attention;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attention);
}


/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoachDashboardCopyWith<_CoachDashboard> get copyWith => __$CoachDashboardCopyWithImpl<_CoachDashboard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CoachDashboardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoachDashboard&&(identical(other.clients, clients) || other.clients == clients)&&(identical(other.week, week) || other.week == week)&&(identical(other.foodToday, foodToday) || other.foodToday == foodToday)&&const DeepCollectionEquality().equals(other.today, _today)&&const DeepCollectionEquality().equals(other.attention, _attention));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clients,week,foodToday,const DeepCollectionEquality().hash(_today),const DeepCollectionEquality().hash(_attention));
}

@override
String toString() {
    return 'CoachDashboard(clients: $clients, week: $week, foodToday: $foodToday, today: $today, attention: $attention)';
}


}

/// @nodoc
abstract mixin class _$CoachDashboardCopyWith<$Res> implements $CoachDashboardCopyWith<$Res> {
  factory _$CoachDashboardCopyWith(_CoachDashboard value, $Res Function(_CoachDashboard) _then) = __$CoachDashboardCopyWithImpl;
@override @useResult
$Res call({
 DashboardClients clients, DashboardWeek week, DashboardFoodToday foodToday, List<TodayWorkout> today, List<AttentionItem> attention
});


@override $DashboardClientsCopyWith<$Res> get clients;@override $DashboardWeekCopyWith<$Res> get week;@override $DashboardFoodTodayCopyWith<$Res> get foodToday;

}
/// @nodoc
class __$CoachDashboardCopyWithImpl<$Res>
    implements _$CoachDashboardCopyWith<$Res> {
  __$CoachDashboardCopyWithImpl(this._self, this._then);

  final _CoachDashboard _self;
  final $Res Function(_CoachDashboard) _then;

/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clients = null,Object? week = null,Object? foodToday = null,Object? today = null,Object? attention = null,}) {
  return _then(_CoachDashboard(
clients: null == clients ? _self.clients : clients // ignore: cast_nullable_to_non_nullable
as DashboardClients,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as DashboardWeek,foodToday: null == foodToday ? _self.foodToday : foodToday // ignore: cast_nullable_to_non_nullable
as DashboardFoodToday,today: null == today ? _self._today : today // ignore: cast_nullable_to_non_nullable
as List<TodayWorkout>,attention: null == attention ? _self._attention : attention // ignore: cast_nullable_to_non_nullable
as List<AttentionItem>,
  ));
}

/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardClientsCopyWith<$Res> get clients {
  
  return $DashboardClientsCopyWith<$Res>(_self.clients, (value) {
    return _then(_self.copyWith(clients: value));
  });
}/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardWeekCopyWith<$Res> get week {
  
  return $DashboardWeekCopyWith<$Res>(_self.week, (value) {
    return _then(_self.copyWith(week: value));
  });
}/// Create a copy of CoachDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardFoodTodayCopyWith<$Res> get foodToday {
  
  return $DashboardFoodTodayCopyWith<$Res>(_self.foodToday, (value) {
    return _then(_self.copyWith(foodToday: value));
  });
}
}

// dart format on
