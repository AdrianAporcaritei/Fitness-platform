// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'log_set_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LogSetRequest {

 bool get done;/// Required when done is true.
 int? get actualReps; num? get actualWeightKg;/// In steps of 0.5.
 num? get actualRpe;
/// Create a copy of LogSetRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LogSetRequestCopyWith<LogSetRequest> get copyWith => _$LogSetRequestCopyWithImpl<LogSetRequest>(this as LogSetRequest, _$identity);

  /// Serializes this LogSetRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LogSetRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LogSetRequest&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.actualReps, _this.actualReps) || other.actualReps == _this.actualReps)&&(identical(other.actualWeightKg, _this.actualWeightKg) || other.actualWeightKg == _this.actualWeightKg)&&(identical(other.actualRpe, _this.actualRpe) || other.actualRpe == _this.actualRpe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LogSetRequest;
  return Object.hash(runtimeType,_this.done,_this.actualReps,_this.actualWeightKg,_this.actualRpe);
}

@override
String toString() {
  final _this = this as LogSetRequest;
  return 'LogSetRequest(done: ${_this.done}, actualReps: ${_this.actualReps}, actualWeightKg: ${_this.actualWeightKg}, actualRpe: ${_this.actualRpe})';
}


}

/// @nodoc
abstract mixin class $LogSetRequestCopyWith<$Res>  {
  factory $LogSetRequestCopyWith(LogSetRequest value, $Res Function(LogSetRequest) _then) = _$LogSetRequestCopyWithImpl;
@useResult
$Res call({
 bool done, int? actualReps, num? actualWeightKg, num? actualRpe
});




}
/// @nodoc
class _$LogSetRequestCopyWithImpl<$Res>
    implements $LogSetRequestCopyWith<$Res> {
  _$LogSetRequestCopyWithImpl(this._self, this._then);

  final LogSetRequest _self;
  final $Res Function(LogSetRequest) _then;

/// Create a copy of LogSetRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? done = null,Object? actualReps = freezed,Object? actualWeightKg = freezed,Object? actualRpe = freezed,}) {
  return _then(LogSetRequest(
done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,actualReps: freezed == actualReps ? _self.actualReps : actualReps // ignore: cast_nullable_to_non_nullable
as int?,actualWeightKg: freezed == actualWeightKg ? _self.actualWeightKg : actualWeightKg // ignore: cast_nullable_to_non_nullable
as num?,actualRpe: freezed == actualRpe ? _self.actualRpe : actualRpe // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [LogSetRequest].
extension LogSetRequestPatterns on LogSetRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LogSetRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LogSetRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LogSetRequest value)  $default,){
final _that = this;
switch (_that) {
case _LogSetRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LogSetRequest value)?  $default,){
final _that = this;
switch (_that) {
case _LogSetRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool done,  int? actualReps,  num? actualWeightKg,  num? actualRpe)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LogSetRequest() when $default != null:
return $default(_that.done,_that.actualReps,_that.actualWeightKg,_that.actualRpe);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool done,  int? actualReps,  num? actualWeightKg,  num? actualRpe)  $default,) {final _that = this;
switch (_that) {
case _LogSetRequest():
return $default(_that.done,_that.actualReps,_that.actualWeightKg,_that.actualRpe);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool done,  int? actualReps,  num? actualWeightKg,  num? actualRpe)?  $default,) {final _that = this;
switch (_that) {
case _LogSetRequest() when $default != null:
return $default(_that.done,_that.actualReps,_that.actualWeightKg,_that.actualRpe);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LogSetRequest implements LogSetRequest {
  const _LogSetRequest({required this.done, this.actualReps, this.actualWeightKg, this.actualRpe});
  factory _LogSetRequest.fromJson(Map<String, dynamic> json) => _$LogSetRequestFromJson(json);

@override final  bool done;
/// Required when done is true.
@override final  int? actualReps;
@override final  num? actualWeightKg;
/// In steps of 0.5.
@override final  num? actualRpe;

/// Create a copy of LogSetRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LogSetRequestCopyWith<_LogSetRequest> get copyWith => __$LogSetRequestCopyWithImpl<_LogSetRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LogSetRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LogSetRequest&&(identical(other.done, done) || other.done == done)&&(identical(other.actualReps, actualReps) || other.actualReps == actualReps)&&(identical(other.actualWeightKg, actualWeightKg) || other.actualWeightKg == actualWeightKg)&&(identical(other.actualRpe, actualRpe) || other.actualRpe == actualRpe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,done,actualReps,actualWeightKg,actualRpe);
}

@override
String toString() {
    return 'LogSetRequest(done: $done, actualReps: $actualReps, actualWeightKg: $actualWeightKg, actualRpe: $actualRpe)';
}


}

/// @nodoc
abstract mixin class _$LogSetRequestCopyWith<$Res> implements $LogSetRequestCopyWith<$Res> {
  factory _$LogSetRequestCopyWith(_LogSetRequest value, $Res Function(_LogSetRequest) _then) = __$LogSetRequestCopyWithImpl;
@override @useResult
$Res call({
 bool done, int? actualReps, num? actualWeightKg, num? actualRpe
});




}
/// @nodoc
class __$LogSetRequestCopyWithImpl<$Res>
    implements _$LogSetRequestCopyWith<$Res> {
  __$LogSetRequestCopyWithImpl(this._self, this._then);

  final _LogSetRequest _self;
  final $Res Function(_LogSetRequest) _then;

/// Create a copy of LogSetRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? done = null,Object? actualReps = freezed,Object? actualWeightKg = freezed,Object? actualRpe = freezed,}) {
  return _then(_LogSetRequest(
done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,actualReps: freezed == actualReps ? _self.actualReps : actualReps // ignore: cast_nullable_to_non_nullable
as int?,actualWeightKg: freezed == actualWeightKg ? _self.actualWeightKg : actualWeightKg // ignore: cast_nullable_to_non_nullable
as num?,actualRpe: freezed == actualRpe ? _self.actualRpe : actualRpe // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
