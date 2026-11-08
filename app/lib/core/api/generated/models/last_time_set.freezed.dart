// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'last_time_set.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LastTimeSet {

 int get reps; num? get weightKg; num? get rpe;
/// Create a copy of LastTimeSet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LastTimeSetCopyWith<LastTimeSet> get copyWith => _$LastTimeSetCopyWithImpl<LastTimeSet>(this as LastTimeSet, _$identity);

  /// Serializes this LastTimeSet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LastTimeSet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LastTimeSet&&(identical(other.reps, _this.reps) || other.reps == _this.reps)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.rpe, _this.rpe) || other.rpe == _this.rpe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LastTimeSet;
  return Object.hash(runtimeType,_this.reps,_this.weightKg,_this.rpe);
}

@override
String toString() {
  final _this = this as LastTimeSet;
  return 'LastTimeSet(reps: ${_this.reps}, weightKg: ${_this.weightKg}, rpe: ${_this.rpe})';
}


}

/// @nodoc
abstract mixin class $LastTimeSetCopyWith<$Res>  {
  factory $LastTimeSetCopyWith(LastTimeSet value, $Res Function(LastTimeSet) _then) = _$LastTimeSetCopyWithImpl;
@useResult
$Res call({
 int reps, num? weightKg, num? rpe
});




}
/// @nodoc
class _$LastTimeSetCopyWithImpl<$Res>
    implements $LastTimeSetCopyWith<$Res> {
  _$LastTimeSetCopyWithImpl(this._self, this._then);

  final LastTimeSet _self;
  final $Res Function(LastTimeSet) _then;

/// Create a copy of LastTimeSet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reps = null,Object? weightKg = freezed,Object? rpe = freezed,}) {
  return _then(LastTimeSet(
reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num?,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [LastTimeSet].
extension LastTimeSetPatterns on LastTimeSet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LastTimeSet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LastTimeSet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LastTimeSet value)  $default,){
final _that = this;
switch (_that) {
case _LastTimeSet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LastTimeSet value)?  $default,){
final _that = this;
switch (_that) {
case _LastTimeSet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int reps,  num? weightKg,  num? rpe)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LastTimeSet() when $default != null:
return $default(_that.reps,_that.weightKg,_that.rpe);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int reps,  num? weightKg,  num? rpe)  $default,) {final _that = this;
switch (_that) {
case _LastTimeSet():
return $default(_that.reps,_that.weightKg,_that.rpe);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int reps,  num? weightKg,  num? rpe)?  $default,) {final _that = this;
switch (_that) {
case _LastTimeSet() when $default != null:
return $default(_that.reps,_that.weightKg,_that.rpe);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LastTimeSet implements LastTimeSet {
  const _LastTimeSet({required this.reps, required this.weightKg, required this.rpe});
  factory _LastTimeSet.fromJson(Map<String, dynamic> json) => _$LastTimeSetFromJson(json);

@override final  int reps;
@override final  num? weightKg;
@override final  num? rpe;

/// Create a copy of LastTimeSet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LastTimeSetCopyWith<_LastTimeSet> get copyWith => __$LastTimeSetCopyWithImpl<_LastTimeSet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LastTimeSetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LastTimeSet&&(identical(other.reps, reps) || other.reps == reps)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.rpe, rpe) || other.rpe == rpe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reps,weightKg,rpe);
}

@override
String toString() {
    return 'LastTimeSet(reps: $reps, weightKg: $weightKg, rpe: $rpe)';
}


}

/// @nodoc
abstract mixin class _$LastTimeSetCopyWith<$Res> implements $LastTimeSetCopyWith<$Res> {
  factory _$LastTimeSetCopyWith(_LastTimeSet value, $Res Function(_LastTimeSet) _then) = __$LastTimeSetCopyWithImpl;
@override @useResult
$Res call({
 int reps, num? weightKg, num? rpe
});




}
/// @nodoc
class __$LastTimeSetCopyWithImpl<$Res>
    implements _$LastTimeSetCopyWith<$Res> {
  __$LastTimeSetCopyWithImpl(this._self, this._then);

  final _LastTimeSet _self;
  final $Res Function(_LastTimeSet) _then;

/// Create a copy of LastTimeSet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reps = null,Object? weightKg = freezed,Object? rpe = freezed,}) {
  return _then(_LastTimeSet(
reps: null == reps ? _self.reps : reps // ignore: cast_nullable_to_non_nullable
as int,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num?,rpe: freezed == rpe ? _self.rpe : rpe // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
