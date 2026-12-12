// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exercise_line.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExerciseLine {

/// The exercise's name (exercise.name, not translated).
 String get name;/// Planned sets; for a COMPLETED workout the logged sets.
 int get sets;/// Set only when every set shares the same reps.
 int? get reps;/// Set only when every set shares the same weight.
 num? get kg;
/// Create a copy of ExerciseLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExerciseLineCopyWith<ExerciseLine> get copyWith => _$ExerciseLineCopyWithImpl<ExerciseLine>(this as ExerciseLine, _$identity);

  /// Serializes this ExerciseLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExerciseLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExerciseLine&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sets, _this.sets) || other.sets == _this.sets)&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.kg, _this.kg) || other.kg == _this.kg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExerciseLine;
  return Object.hash(runtimeType,_this.name,_this.sets,_this.reps,_this.kg);
}

@override
String toString() {
  final _this = this as ExerciseLine;
  return 'ExerciseLine(name: ${_this.name}, sets: ${_this.sets}, reps: ${_this.reps}, kg: ${_this.kg})';
}


}

/// @nodoc
abstract mixin class $ExerciseLineCopyWith<$Res>  {
  factory $ExerciseLineCopyWith(ExerciseLine value, $Res Function(ExerciseLine) _then) = _$ExerciseLineCopyWithImpl;
@useResult
$Res call({
 String name, int sets, int? reps, num? kg
});




}
/// @nodoc
class _$ExerciseLineCopyWithImpl<$Res>
    implements $ExerciseLineCopyWith<$Res> {
  _$ExerciseLineCopyWithImpl(this._self, this._then);

  final ExerciseLine _self;
  final $Res Function(ExerciseLine) _then;

/// Create a copy of ExerciseLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? sets = null,Object? reps = freezed,Object? kg = freezed,}) {
  return _then(ExerciseLine(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,kg: freezed == kg ? _self.kg : kg // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExerciseLine].
extension ExerciseLinePatterns on ExerciseLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExerciseLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExerciseLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExerciseLine value)  $default,){
final _that = this;
switch (_that) {
case _ExerciseLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExerciseLine value)?  $default,){
final _that = this;
switch (_that) {
case _ExerciseLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int sets,  int? reps,  num? kg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExerciseLine() when $default != null:
return $default(_that.name,_that.sets,_that.reps,_that.kg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int sets,  int? reps,  num? kg)  $default,) {final _that = this;
switch (_that) {
case _ExerciseLine():
return $default(_that.name,_that.sets,_that.reps,_that.kg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int sets,  int? reps,  num? kg)?  $default,) {final _that = this;
switch (_that) {
case _ExerciseLine() when $default != null:
return $default(_that.name,_that.sets,_that.reps,_that.kg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExerciseLine implements ExerciseLine {
  const _ExerciseLine({required this.name, required this.sets, required this.reps, required this.kg});
  factory _ExerciseLine.fromJson(Map<String, dynamic> json) => _$ExerciseLineFromJson(json);

/// The exercise's name (exercise.name, not translated).
@override final  String name;
/// Planned sets; for a COMPLETED workout the logged sets.
@override final  int sets;
/// Set only when every set shares the same reps.
@override final  int? reps;
/// Set only when every set shares the same weight.
@override final  num? kg;

/// Create a copy of ExerciseLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExerciseLineCopyWith<_ExerciseLine> get copyWith => __$ExerciseLineCopyWithImpl<_ExerciseLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExerciseLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExerciseLine&&(identical(other.name, name) || other.name == name)&&(identical(other.sets, sets) || other.sets == sets)&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.kg, kg) || other.kg == kg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,sets,reps,kg);
}

@override
String toString() {
    return 'ExerciseLine(name: $name, sets: $sets, reps: $reps, kg: $kg)';
}


}

/// @nodoc
abstract mixin class _$ExerciseLineCopyWith<$Res> implements $ExerciseLineCopyWith<$Res> {
  factory _$ExerciseLineCopyWith(_ExerciseLine value, $Res Function(_ExerciseLine) _then) = __$ExerciseLineCopyWithImpl;
@override @useResult
$Res call({
 String name, int sets, int? reps, num? kg
});




}
/// @nodoc
class __$ExerciseLineCopyWithImpl<$Res>
    implements _$ExerciseLineCopyWith<$Res> {
  __$ExerciseLineCopyWithImpl(this._self, this._then);

  final _ExerciseLine _self;
  final $Res Function(_ExerciseLine) _then;

/// Create a copy of ExerciseLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? sets = null,Object? reps = freezed,Object? kg = freezed,}) {
  return _then(_ExerciseLine(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as int,reps: freezed == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int?,kg: freezed == kg ? _self.kg : kg // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
