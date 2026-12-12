// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_overview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientOverview {

/// The chosen day.
 DateTime get date;/// The client's today.
 DateTime get today;/// Monday of the chosen day's week.
 DateTime get weekStart;/// True when the viewer is the client and has an ACTIVE relationship with a coach.
 bool get canAct;/// Client viewer only, else null. The current coach's workout in progress, on any date.
 ClientWorkoutSummary? get inProgress; OverviewDay get day; OverviewWeek get week;/// Latest weigh-in on or before `date`; null when there is none.
 OverviewWeight? get weight;
/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientOverviewCopyWith<ClientOverview> get copyWith => _$ClientOverviewCopyWithImpl<ClientOverview>(this as ClientOverview, _$identity);

  /// Serializes this ClientOverview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientOverview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientOverview&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.weekStart, _this.weekStart) || other.weekStart == _this.weekStart)&&(identical(other.canAct, _this.canAct) || other.canAct == _this.canAct)&&(identical(other.inProgress, _this.inProgress) || other.inProgress == _this.inProgress)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.week, _this.week) || other.week == _this.week)&&(identical(other.weight, _this.weight) || other.weight == _this.weight));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientOverview;
  return Object.hash(runtimeType,_this.date,_this.today,_this.weekStart,_this.canAct,_this.inProgress,_this.day,_this.week,_this.weight);
}

@override
String toString() {
  final _this = this as ClientOverview;
  return 'ClientOverview(date: ${_this.date}, today: ${_this.today}, weekStart: ${_this.weekStart}, canAct: ${_this.canAct}, inProgress: ${_this.inProgress}, day: ${_this.day}, week: ${_this.week}, weight: ${_this.weight})';
}


}

/// @nodoc
abstract mixin class $ClientOverviewCopyWith<$Res>  {
  factory $ClientOverviewCopyWith(ClientOverview value, $Res Function(ClientOverview) _then) = _$ClientOverviewCopyWithImpl;
@useResult
$Res call({
 DateTime date, DateTime today, DateTime weekStart, bool canAct, ClientWorkoutSummary? inProgress, OverviewDay day, OverviewWeek week, OverviewWeight? weight
});


$ClientWorkoutSummaryCopyWith<$Res>? get inProgress;$OverviewDayCopyWith<$Res> get day;$OverviewWeekCopyWith<$Res> get week;$OverviewWeightCopyWith<$Res>? get weight;

}
/// @nodoc
class _$ClientOverviewCopyWithImpl<$Res>
    implements $ClientOverviewCopyWith<$Res> {
  _$ClientOverviewCopyWithImpl(this._self, this._then);

  final ClientOverview _self;
  final $Res Function(ClientOverview) _then;

/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? today = null,Object? weekStart = null,Object? canAct = null,Object? inProgress = freezed,Object? day = null,Object? week = null,Object? weight = freezed,}) {
  return _then(ClientOverview(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,canAct: null == canAct ? _self.canAct : canAct // ignore: cast_nullable_to_non_nullable
as bool,inProgress: freezed == inProgress ? _self.inProgress : inProgress // ignore: cast_nullable_to_non_nullable
as ClientWorkoutSummary?,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as OverviewDay,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as OverviewWeek,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as OverviewWeight?,
  ));
}
/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<$Res>? get inProgress {
    if (_self.inProgress == null) {
    return null;
  }

  return $ClientWorkoutSummaryCopyWith<$Res>(_self.inProgress!, (value) {
    return _then(_self.copyWith(inProgress: value));
  });
}/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewDayCopyWith<$Res> get day {
  
  return $OverviewDayCopyWith<$Res>(_self.day, (value) {
    return _then(_self.copyWith(day: value));
  });
}/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewWeekCopyWith<$Res> get week {
  
  return $OverviewWeekCopyWith<$Res>(_self.week, (value) {
    return _then(_self.copyWith(week: value));
  });
}/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewWeightCopyWith<$Res>? get weight {
    if (_self.weight == null) {
    return null;
  }

  return $OverviewWeightCopyWith<$Res>(_self.weight!, (value) {
    return _then(_self.copyWith(weight: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClientOverview].
extension ClientOverviewPatterns on ClientOverview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientOverview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientOverview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientOverview value)  $default,){
final _that = this;
switch (_that) {
case _ClientOverview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientOverview value)?  $default,){
final _that = this;
switch (_that) {
case _ClientOverview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  DateTime today,  DateTime weekStart,  bool canAct,  ClientWorkoutSummary? inProgress,  OverviewDay day,  OverviewWeek week,  OverviewWeight? weight)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientOverview() when $default != null:
return $default(_that.date,_that.today,_that.weekStart,_that.canAct,_that.inProgress,_that.day,_that.week,_that.weight);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  DateTime today,  DateTime weekStart,  bool canAct,  ClientWorkoutSummary? inProgress,  OverviewDay day,  OverviewWeek week,  OverviewWeight? weight)  $default,) {final _that = this;
switch (_that) {
case _ClientOverview():
return $default(_that.date,_that.today,_that.weekStart,_that.canAct,_that.inProgress,_that.day,_that.week,_that.weight);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  DateTime today,  DateTime weekStart,  bool canAct,  ClientWorkoutSummary? inProgress,  OverviewDay day,  OverviewWeek week,  OverviewWeight? weight)?  $default,) {final _that = this;
switch (_that) {
case _ClientOverview() when $default != null:
return $default(_that.date,_that.today,_that.weekStart,_that.canAct,_that.inProgress,_that.day,_that.week,_that.weight);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientOverview implements ClientOverview {
  const _ClientOverview({required this.date, required this.today, required this.weekStart, required this.canAct, required this.inProgress, required this.day, required this.week, required this.weight});
  factory _ClientOverview.fromJson(Map<String, dynamic> json) => _$ClientOverviewFromJson(json);

/// The chosen day.
@override final  DateTime date;
/// The client's today.
@override final  DateTime today;
/// Monday of the chosen day's week.
@override final  DateTime weekStart;
/// True when the viewer is the client and has an ACTIVE relationship with a coach.
@override final  bool canAct;
/// Client viewer only, else null. The current coach's workout in progress, on any date.
@override final  ClientWorkoutSummary? inProgress;
@override final  OverviewDay day;
@override final  OverviewWeek week;
/// Latest weigh-in on or before `date`; null when there is none.
@override final  OverviewWeight? weight;

/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientOverviewCopyWith<_ClientOverview> get copyWith => __$ClientOverviewCopyWithImpl<_ClientOverview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientOverviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientOverview&&(identical(other.date, date) || other.date == date)&&(identical(other.today, today) || other.today == today)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&(identical(other.canAct, canAct) || other.canAct == canAct)&&(identical(other.inProgress, inProgress) || other.inProgress == inProgress)&&(identical(other.day, day) || other.day == day)&&(identical(other.week, week) || other.week == week)&&(identical(other.weight, weight) || other.weight == weight));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,today,weekStart,canAct,inProgress,day,week,weight);
}

@override
String toString() {
    return 'ClientOverview(date: $date, today: $today, weekStart: $weekStart, canAct: $canAct, inProgress: $inProgress, day: $day, week: $week, weight: $weight)';
}


}

/// @nodoc
abstract mixin class _$ClientOverviewCopyWith<$Res> implements $ClientOverviewCopyWith<$Res> {
  factory _$ClientOverviewCopyWith(_ClientOverview value, $Res Function(_ClientOverview) _then) = __$ClientOverviewCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, DateTime today, DateTime weekStart, bool canAct, ClientWorkoutSummary? inProgress, OverviewDay day, OverviewWeek week, OverviewWeight? weight
});


@override $ClientWorkoutSummaryCopyWith<$Res>? get inProgress;@override $OverviewDayCopyWith<$Res> get day;@override $OverviewWeekCopyWith<$Res> get week;@override $OverviewWeightCopyWith<$Res>? get weight;

}
/// @nodoc
class __$ClientOverviewCopyWithImpl<$Res>
    implements _$ClientOverviewCopyWith<$Res> {
  __$ClientOverviewCopyWithImpl(this._self, this._then);

  final _ClientOverview _self;
  final $Res Function(_ClientOverview) _then;

/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? today = null,Object? weekStart = null,Object? canAct = null,Object? inProgress = freezed,Object? day = null,Object? week = null,Object? weight = freezed,}) {
  return _then(_ClientOverview(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,canAct: null == canAct ? _self.canAct : canAct // ignore: cast_nullable_to_non_nullable
as bool,inProgress: freezed == inProgress ? _self.inProgress : inProgress // ignore: cast_nullable_to_non_nullable
as ClientWorkoutSummary?,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as OverviewDay,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as OverviewWeek,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as OverviewWeight?,
  ));
}

/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<$Res>? get inProgress {
    if (_self.inProgress == null) {
    return null;
  }

  return $ClientWorkoutSummaryCopyWith<$Res>(_self.inProgress!, (value) {
    return _then(_self.copyWith(inProgress: value));
  });
}/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewDayCopyWith<$Res> get day {
  
  return $OverviewDayCopyWith<$Res>(_self.day, (value) {
    return _then(_self.copyWith(day: value));
  });
}/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewWeekCopyWith<$Res> get week {
  
  return $OverviewWeekCopyWith<$Res>(_self.week, (value) {
    return _then(_self.copyWith(week: value));
  });
}/// Create a copy of ClientOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewWeightCopyWith<$Res>? get weight {
    if (_self.weight == null) {
    return null;
  }

  return $OverviewWeightCopyWith<$Res>(_self.weight!, (value) {
    return _then(_self.copyWith(weight: value));
  });
}
}

// dart format on
