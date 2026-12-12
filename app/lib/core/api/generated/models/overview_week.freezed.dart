// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overview_week.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OverviewWeek {

/// Always 7 items, Monday to Sunday.
 List<OverviewWeekDay> get days; int get workoutsCompleted;/// All workouts in the week, any status.
 int get workoutsScheduled;/// The first PLANNED workout from the client's today on, in any week; null when none.
 OverviewNextWorkout? get next;
/// Create a copy of OverviewWeek
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverviewWeekCopyWith<OverviewWeek> get copyWith => _$OverviewWeekCopyWithImpl<OverviewWeek>(this as OverviewWeek, _$identity);

  /// Serializes this OverviewWeek to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverviewWeek;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverviewWeek&&const DeepCollectionEquality().equals(other.days, _this.days)&&(identical(other.workoutsCompleted, _this.workoutsCompleted) || other.workoutsCompleted == _this.workoutsCompleted)&&(identical(other.workoutsScheduled, _this.workoutsScheduled) || other.workoutsScheduled == _this.workoutsScheduled)&&(identical(other.next, _this.next) || other.next == _this.next));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverviewWeek;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.days),_this.workoutsCompleted,_this.workoutsScheduled,_this.next);
}

@override
String toString() {
  final _this = this as OverviewWeek;
  return 'OverviewWeek(days: ${_this.days}, workoutsCompleted: ${_this.workoutsCompleted}, workoutsScheduled: ${_this.workoutsScheduled}, next: ${_this.next})';
}


}

/// @nodoc
abstract mixin class $OverviewWeekCopyWith<$Res>  {
  factory $OverviewWeekCopyWith(OverviewWeek value, $Res Function(OverviewWeek) _then) = _$OverviewWeekCopyWithImpl;
@useResult
$Res call({
 List<OverviewWeekDay> days, int workoutsCompleted, int workoutsScheduled, OverviewNextWorkout? next
});


$OverviewNextWorkoutCopyWith<$Res>? get next;

}
/// @nodoc
class _$OverviewWeekCopyWithImpl<$Res>
    implements $OverviewWeekCopyWith<$Res> {
  _$OverviewWeekCopyWithImpl(this._self, this._then);

  final OverviewWeek _self;
  final $Res Function(OverviewWeek) _then;

/// Create a copy of OverviewWeek
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? days = null,Object? workoutsCompleted = null,Object? workoutsScheduled = null,Object? next = freezed,}) {
  return _then(OverviewWeek(
days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<OverviewWeekDay>,workoutsCompleted: null == workoutsCompleted ? _self.workoutsCompleted : workoutsCompleted // ignore: cast_nullable_to_non_nullable
as int,workoutsScheduled: null == workoutsScheduled ? _self.workoutsScheduled : workoutsScheduled // ignore: cast_nullable_to_non_nullable
as int,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as OverviewNextWorkout?,
  ));
}
/// Create a copy of OverviewWeek
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewNextWorkoutCopyWith<$Res>? get next {
    if (_self.next == null) {
    return null;
  }

  return $OverviewNextWorkoutCopyWith<$Res>(_self.next!, (value) {
    return _then(_self.copyWith(next: value));
  });
}
}


/// Adds pattern-matching-related methods to [OverviewWeek].
extension OverviewWeekPatterns on OverviewWeek {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverviewWeek value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverviewWeek() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverviewWeek value)  $default,){
final _that = this;
switch (_that) {
case _OverviewWeek():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverviewWeek value)?  $default,){
final _that = this;
switch (_that) {
case _OverviewWeek() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OverviewWeekDay> days,  int workoutsCompleted,  int workoutsScheduled,  OverviewNextWorkout? next)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverviewWeek() when $default != null:
return $default(_that.days,_that.workoutsCompleted,_that.workoutsScheduled,_that.next);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OverviewWeekDay> days,  int workoutsCompleted,  int workoutsScheduled,  OverviewNextWorkout? next)  $default,) {final _that = this;
switch (_that) {
case _OverviewWeek():
return $default(_that.days,_that.workoutsCompleted,_that.workoutsScheduled,_that.next);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OverviewWeekDay> days,  int workoutsCompleted,  int workoutsScheduled,  OverviewNextWorkout? next)?  $default,) {final _that = this;
switch (_that) {
case _OverviewWeek() when $default != null:
return $default(_that.days,_that.workoutsCompleted,_that.workoutsScheduled,_that.next);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverviewWeek implements OverviewWeek {
  const _OverviewWeek({required  List<OverviewWeekDay> days, required this.workoutsCompleted, required this.workoutsScheduled, required this.next}): _days = days;
  factory _OverviewWeek.fromJson(Map<String, dynamic> json) => _$OverviewWeekFromJson(json);

/// Always 7 items, Monday to Sunday.
 final  List<OverviewWeekDay> _days;
/// Always 7 items, Monday to Sunday.
@override List<OverviewWeekDay> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

@override final  int workoutsCompleted;
/// All workouts in the week, any status.
@override final  int workoutsScheduled;
/// The first PLANNED workout from the client's today on, in any week; null when none.
@override final  OverviewNextWorkout? next;

/// Create a copy of OverviewWeek
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverviewWeekCopyWith<_OverviewWeek> get copyWith => __$OverviewWeekCopyWithImpl<_OverviewWeek>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverviewWeekToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverviewWeek&&const DeepCollectionEquality().equals(other.days, _days)&&(identical(other.workoutsCompleted, workoutsCompleted) || other.workoutsCompleted == workoutsCompleted)&&(identical(other.workoutsScheduled, workoutsScheduled) || other.workoutsScheduled == workoutsScheduled)&&(identical(other.next, next) || other.next == next));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_days),workoutsCompleted,workoutsScheduled,next);
}

@override
String toString() {
    return 'OverviewWeek(days: $days, workoutsCompleted: $workoutsCompleted, workoutsScheduled: $workoutsScheduled, next: $next)';
}


}

/// @nodoc
abstract mixin class _$OverviewWeekCopyWith<$Res> implements $OverviewWeekCopyWith<$Res> {
  factory _$OverviewWeekCopyWith(_OverviewWeek value, $Res Function(_OverviewWeek) _then) = __$OverviewWeekCopyWithImpl;
@override @useResult
$Res call({
 List<OverviewWeekDay> days, int workoutsCompleted, int workoutsScheduled, OverviewNextWorkout? next
});


@override $OverviewNextWorkoutCopyWith<$Res>? get next;

}
/// @nodoc
class __$OverviewWeekCopyWithImpl<$Res>
    implements _$OverviewWeekCopyWith<$Res> {
  __$OverviewWeekCopyWithImpl(this._self, this._then);

  final _OverviewWeek _self;
  final $Res Function(_OverviewWeek) _then;

/// Create a copy of OverviewWeek
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? days = null,Object? workoutsCompleted = null,Object? workoutsScheduled = null,Object? next = freezed,}) {
  return _then(_OverviewWeek(
days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<OverviewWeekDay>,workoutsCompleted: null == workoutsCompleted ? _self.workoutsCompleted : workoutsCompleted // ignore: cast_nullable_to_non_nullable
as int,workoutsScheduled: null == workoutsScheduled ? _self.workoutsScheduled : workoutsScheduled // ignore: cast_nullable_to_non_nullable
as int,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as OverviewNextWorkout?,
  ));
}

/// Create a copy of OverviewWeek
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewNextWorkoutCopyWith<$Res>? get next {
    if (_self.next == null) {
    return null;
  }

  return $OverviewNextWorkoutCopyWith<$Res>(_self.next!, (value) {
    return _then(_self.copyWith(next: value));
  });
}
}

// dart format on
