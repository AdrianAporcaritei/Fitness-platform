// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_week.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashboardWeek {

/// COMPLETED workouts among the scheduled ones.
 int get workoutsCompleted;/// All the coach's workouts dated in the week, any status.
 int get workoutsScheduled;
/// Create a copy of DashboardWeek
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardWeekCopyWith<DashboardWeek> get copyWith => _$DashboardWeekCopyWithImpl<DashboardWeek>(this as DashboardWeek, _$identity);

  /// Serializes this DashboardWeek to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardWeek;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardWeek&&(identical(other.workoutsCompleted, _this.workoutsCompleted) || other.workoutsCompleted == _this.workoutsCompleted)&&(identical(other.workoutsScheduled, _this.workoutsScheduled) || other.workoutsScheduled == _this.workoutsScheduled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardWeek;
  return Object.hash(runtimeType,_this.workoutsCompleted,_this.workoutsScheduled);
}

@override
String toString() {
  final _this = this as DashboardWeek;
  return 'DashboardWeek(workoutsCompleted: ${_this.workoutsCompleted}, workoutsScheduled: ${_this.workoutsScheduled})';
}


}

/// @nodoc
abstract mixin class $DashboardWeekCopyWith<$Res>  {
  factory $DashboardWeekCopyWith(DashboardWeek value, $Res Function(DashboardWeek) _then) = _$DashboardWeekCopyWithImpl;
@useResult
$Res call({
 int workoutsCompleted, int workoutsScheduled
});




}
/// @nodoc
class _$DashboardWeekCopyWithImpl<$Res>
    implements $DashboardWeekCopyWith<$Res> {
  _$DashboardWeekCopyWithImpl(this._self, this._then);

  final DashboardWeek _self;
  final $Res Function(DashboardWeek) _then;

/// Create a copy of DashboardWeek
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? workoutsCompleted = null,Object? workoutsScheduled = null,}) {
  return _then(DashboardWeek(
workoutsCompleted: null == workoutsCompleted ? _self.workoutsCompleted : workoutsCompleted // ignore: cast_nullable_to_non_nullable
as int,workoutsScheduled: null == workoutsScheduled ? _self.workoutsScheduled : workoutsScheduled // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardWeek].
extension DashboardWeekPatterns on DashboardWeek {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardWeek value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardWeek() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardWeek value)  $default,){
final _that = this;
switch (_that) {
case _DashboardWeek():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardWeek value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardWeek() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int workoutsCompleted,  int workoutsScheduled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardWeek() when $default != null:
return $default(_that.workoutsCompleted,_that.workoutsScheduled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int workoutsCompleted,  int workoutsScheduled)  $default,) {final _that = this;
switch (_that) {
case _DashboardWeek():
return $default(_that.workoutsCompleted,_that.workoutsScheduled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int workoutsCompleted,  int workoutsScheduled)?  $default,) {final _that = this;
switch (_that) {
case _DashboardWeek() when $default != null:
return $default(_that.workoutsCompleted,_that.workoutsScheduled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardWeek implements DashboardWeek {
  const _DashboardWeek({required this.workoutsCompleted, required this.workoutsScheduled});
  factory _DashboardWeek.fromJson(Map<String, dynamic> json) => _$DashboardWeekFromJson(json);

/// COMPLETED workouts among the scheduled ones.
@override final  int workoutsCompleted;
/// All the coach's workouts dated in the week, any status.
@override final  int workoutsScheduled;

/// Create a copy of DashboardWeek
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardWeekCopyWith<_DashboardWeek> get copyWith => __$DashboardWeekCopyWithImpl<_DashboardWeek>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardWeekToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardWeek&&(identical(other.workoutsCompleted, workoutsCompleted) || other.workoutsCompleted == workoutsCompleted)&&(identical(other.workoutsScheduled, workoutsScheduled) || other.workoutsScheduled == workoutsScheduled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,workoutsCompleted,workoutsScheduled);
}

@override
String toString() {
    return 'DashboardWeek(workoutsCompleted: $workoutsCompleted, workoutsScheduled: $workoutsScheduled)';
}


}

/// @nodoc
abstract mixin class _$DashboardWeekCopyWith<$Res> implements $DashboardWeekCopyWith<$Res> {
  factory _$DashboardWeekCopyWith(_DashboardWeek value, $Res Function(_DashboardWeek) _then) = __$DashboardWeekCopyWithImpl;
@override @useResult
$Res call({
 int workoutsCompleted, int workoutsScheduled
});




}
/// @nodoc
class __$DashboardWeekCopyWithImpl<$Res>
    implements _$DashboardWeekCopyWith<$Res> {
  __$DashboardWeekCopyWithImpl(this._self, this._then);

  final _DashboardWeek _self;
  final $Res Function(_DashboardWeek) _then;

/// Create a copy of DashboardWeek
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? workoutsCompleted = null,Object? workoutsScheduled = null,}) {
  return _then(_DashboardWeek(
workoutsCompleted: null == workoutsCompleted ? _self.workoutsCompleted : workoutsCompleted // ignore: cast_nullable_to_non_nullable
as int,workoutsScheduled: null == workoutsScheduled ? _self.workoutsScheduled : workoutsScheduled // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
