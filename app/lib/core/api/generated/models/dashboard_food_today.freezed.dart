// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_food_today.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashboardFoodToday {

/// ACTIVE clients with a target today who logged food today.
 int get logged;/// ACTIVE clients with a nutrition target in force today.
 int get withTarget;
/// Create a copy of DashboardFoodToday
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardFoodTodayCopyWith<DashboardFoodToday> get copyWith => _$DashboardFoodTodayCopyWithImpl<DashboardFoodToday>(this as DashboardFoodToday, _$identity);

  /// Serializes this DashboardFoodToday to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardFoodToday;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardFoodToday&&(identical(other.logged, _this.logged) || other.logged == _this.logged)&&(identical(other.withTarget, _this.withTarget) || other.withTarget == _this.withTarget));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardFoodToday;
  return Object.hash(runtimeType,_this.logged,_this.withTarget);
}

@override
String toString() {
  final _this = this as DashboardFoodToday;
  return 'DashboardFoodToday(logged: ${_this.logged}, withTarget: ${_this.withTarget})';
}


}

/// @nodoc
abstract mixin class $DashboardFoodTodayCopyWith<$Res>  {
  factory $DashboardFoodTodayCopyWith(DashboardFoodToday value, $Res Function(DashboardFoodToday) _then) = _$DashboardFoodTodayCopyWithImpl;
@useResult
$Res call({
 int logged, int withTarget
});




}
/// @nodoc
class _$DashboardFoodTodayCopyWithImpl<$Res>
    implements $DashboardFoodTodayCopyWith<$Res> {
  _$DashboardFoodTodayCopyWithImpl(this._self, this._then);

  final DashboardFoodToday _self;
  final $Res Function(DashboardFoodToday) _then;

/// Create a copy of DashboardFoodToday
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? logged = null,Object? withTarget = null,}) {
  return _then(DashboardFoodToday(
logged: null == logged ? _self.logged : logged // ignore: cast_nullable_to_non_nullable
as int,withTarget: null == withTarget ? _self.withTarget : withTarget // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardFoodToday].
extension DashboardFoodTodayPatterns on DashboardFoodToday {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardFoodToday value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardFoodToday() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardFoodToday value)  $default,){
final _that = this;
switch (_that) {
case _DashboardFoodToday():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardFoodToday value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardFoodToday() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int logged,  int withTarget)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardFoodToday() when $default != null:
return $default(_that.logged,_that.withTarget);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int logged,  int withTarget)  $default,) {final _that = this;
switch (_that) {
case _DashboardFoodToday():
return $default(_that.logged,_that.withTarget);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int logged,  int withTarget)?  $default,) {final _that = this;
switch (_that) {
case _DashboardFoodToday() when $default != null:
return $default(_that.logged,_that.withTarget);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardFoodToday implements DashboardFoodToday {
  const _DashboardFoodToday({required this.logged, required this.withTarget});
  factory _DashboardFoodToday.fromJson(Map<String, dynamic> json) => _$DashboardFoodTodayFromJson(json);

/// ACTIVE clients with a target today who logged food today.
@override final  int logged;
/// ACTIVE clients with a nutrition target in force today.
@override final  int withTarget;

/// Create a copy of DashboardFoodToday
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardFoodTodayCopyWith<_DashboardFoodToday> get copyWith => __$DashboardFoodTodayCopyWithImpl<_DashboardFoodToday>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardFoodTodayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardFoodToday&&(identical(other.logged, logged) || other.logged == logged)&&(identical(other.withTarget, withTarget) || other.withTarget == withTarget));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,logged,withTarget);
}

@override
String toString() {
    return 'DashboardFoodToday(logged: $logged, withTarget: $withTarget)';
}


}

/// @nodoc
abstract mixin class _$DashboardFoodTodayCopyWith<$Res> implements $DashboardFoodTodayCopyWith<$Res> {
  factory _$DashboardFoodTodayCopyWith(_DashboardFoodToday value, $Res Function(_DashboardFoodToday) _then) = __$DashboardFoodTodayCopyWithImpl;
@override @useResult
$Res call({
 int logged, int withTarget
});




}
/// @nodoc
class __$DashboardFoodTodayCopyWithImpl<$Res>
    implements _$DashboardFoodTodayCopyWith<$Res> {
  __$DashboardFoodTodayCopyWithImpl(this._self, this._then);

  final _DashboardFoodToday _self;
  final $Res Function(_DashboardFoodToday) _then;

/// Create a copy of DashboardFoodToday
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? logged = null,Object? withTarget = null,}) {
  return _then(_DashboardFoodToday(
logged: null == logged ? _self.logged : logged // ignore: cast_nullable_to_non_nullable
as int,withTarget: null == withTarget ? _self.withTarget : withTarget // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
