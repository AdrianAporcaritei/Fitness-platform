// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overview_next_workout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OverviewNextWorkout {

 String get id; String get name; DateTime get date;
/// Create a copy of OverviewNextWorkout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverviewNextWorkoutCopyWith<OverviewNextWorkout> get copyWith => _$OverviewNextWorkoutCopyWithImpl<OverviewNextWorkout>(this as OverviewNextWorkout, _$identity);

  /// Serializes this OverviewNextWorkout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverviewNextWorkout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverviewNextWorkout&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.date, _this.date) || other.date == _this.date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverviewNextWorkout;
  return Object.hash(runtimeType,_this.id,_this.name,_this.date);
}

@override
String toString() {
  final _this = this as OverviewNextWorkout;
  return 'OverviewNextWorkout(id: ${_this.id}, name: ${_this.name}, date: ${_this.date})';
}


}

/// @nodoc
abstract mixin class $OverviewNextWorkoutCopyWith<$Res>  {
  factory $OverviewNextWorkoutCopyWith(OverviewNextWorkout value, $Res Function(OverviewNextWorkout) _then) = _$OverviewNextWorkoutCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime date
});




}
/// @nodoc
class _$OverviewNextWorkoutCopyWithImpl<$Res>
    implements $OverviewNextWorkoutCopyWith<$Res> {
  _$OverviewNextWorkoutCopyWithImpl(this._self, this._then);

  final OverviewNextWorkout _self;
  final $Res Function(OverviewNextWorkout) _then;

/// Create a copy of OverviewNextWorkout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? date = null,}) {
  return _then(OverviewNextWorkout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [OverviewNextWorkout].
extension OverviewNextWorkoutPatterns on OverviewNextWorkout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverviewNextWorkout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverviewNextWorkout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverviewNextWorkout value)  $default,){
final _that = this;
switch (_that) {
case _OverviewNextWorkout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverviewNextWorkout value)?  $default,){
final _that = this;
switch (_that) {
case _OverviewNextWorkout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DateTime date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverviewNextWorkout() when $default != null:
return $default(_that.id,_that.name,_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DateTime date)  $default,) {final _that = this;
switch (_that) {
case _OverviewNextWorkout():
return $default(_that.id,_that.name,_that.date);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DateTime date)?  $default,) {final _that = this;
switch (_that) {
case _OverviewNextWorkout() when $default != null:
return $default(_that.id,_that.name,_that.date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverviewNextWorkout implements OverviewNextWorkout {
  const _OverviewNextWorkout({required this.id, required this.name, required this.date});
  factory _OverviewNextWorkout.fromJson(Map<String, dynamic> json) => _$OverviewNextWorkoutFromJson(json);

@override final  String id;
@override final  String name;
@override final  DateTime date;

/// Create a copy of OverviewNextWorkout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverviewNextWorkoutCopyWith<_OverviewNextWorkout> get copyWith => __$OverviewNextWorkoutCopyWithImpl<_OverviewNextWorkout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverviewNextWorkoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverviewNextWorkout&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,date);
}

@override
String toString() {
    return 'OverviewNextWorkout(id: $id, name: $name, date: $date)';
}


}

/// @nodoc
abstract mixin class _$OverviewNextWorkoutCopyWith<$Res> implements $OverviewNextWorkoutCopyWith<$Res> {
  factory _$OverviewNextWorkoutCopyWith(_OverviewNextWorkout value, $Res Function(_OverviewNextWorkout) _then) = __$OverviewNextWorkoutCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime date
});




}
/// @nodoc
class __$OverviewNextWorkoutCopyWithImpl<$Res>
    implements _$OverviewNextWorkoutCopyWith<$Res> {
  __$OverviewNextWorkoutCopyWithImpl(this._self, this._then);

  final _OverviewNextWorkout _self;
  final $Res Function(_OverviewNextWorkout) _then;

/// Create a copy of OverviewNextWorkout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? date = null,}) {
  return _then(_OverviewNextWorkout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
