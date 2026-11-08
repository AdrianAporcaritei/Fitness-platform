// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'skip_workout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SkipWorkoutRequest {

 String? get reason;
/// Create a copy of SkipWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SkipWorkoutRequestCopyWith<SkipWorkoutRequest> get copyWith => _$SkipWorkoutRequestCopyWithImpl<SkipWorkoutRequest>(this as SkipWorkoutRequest, _$identity);

  /// Serializes this SkipWorkoutRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SkipWorkoutRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SkipWorkoutRequest&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SkipWorkoutRequest;
  return Object.hash(runtimeType,_this.reason);
}

@override
String toString() {
  final _this = this as SkipWorkoutRequest;
  return 'SkipWorkoutRequest(reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $SkipWorkoutRequestCopyWith<$Res>  {
  factory $SkipWorkoutRequestCopyWith(SkipWorkoutRequest value, $Res Function(SkipWorkoutRequest) _then) = _$SkipWorkoutRequestCopyWithImpl;
@useResult
$Res call({
 String? reason
});




}
/// @nodoc
class _$SkipWorkoutRequestCopyWithImpl<$Res>
    implements $SkipWorkoutRequestCopyWith<$Res> {
  _$SkipWorkoutRequestCopyWithImpl(this._self, this._then);

  final SkipWorkoutRequest _self;
  final $Res Function(SkipWorkoutRequest) _then;

/// Create a copy of SkipWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = freezed,}) {
  return _then(SkipWorkoutRequest(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SkipWorkoutRequest].
extension SkipWorkoutRequestPatterns on SkipWorkoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SkipWorkoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SkipWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SkipWorkoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _SkipWorkoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SkipWorkoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SkipWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SkipWorkoutRequest() when $default != null:
return $default(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? reason)  $default,) {final _that = this;
switch (_that) {
case _SkipWorkoutRequest():
return $default(_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? reason)?  $default,) {final _that = this;
switch (_that) {
case _SkipWorkoutRequest() when $default != null:
return $default(_that.reason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SkipWorkoutRequest implements SkipWorkoutRequest {
  const _SkipWorkoutRequest({this.reason});
  factory _SkipWorkoutRequest.fromJson(Map<String, dynamic> json) => _$SkipWorkoutRequestFromJson(json);

@override final  String? reason;

/// Create a copy of SkipWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SkipWorkoutRequestCopyWith<_SkipWorkoutRequest> get copyWith => __$SkipWorkoutRequestCopyWithImpl<_SkipWorkoutRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SkipWorkoutRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SkipWorkoutRequest&&(identical(other.reason, reason) || other.reason == reason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'SkipWorkoutRequest(reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$SkipWorkoutRequestCopyWith<$Res> implements $SkipWorkoutRequestCopyWith<$Res> {
  factory _$SkipWorkoutRequestCopyWith(_SkipWorkoutRequest value, $Res Function(_SkipWorkoutRequest) _then) = __$SkipWorkoutRequestCopyWithImpl;
@override @useResult
$Res call({
 String? reason
});




}
/// @nodoc
class __$SkipWorkoutRequestCopyWithImpl<$Res>
    implements _$SkipWorkoutRequestCopyWith<$Res> {
  __$SkipWorkoutRequestCopyWithImpl(this._self, this._then);

  final _SkipWorkoutRequest _self;
  final $Res Function(_SkipWorkoutRequest) _then;

/// Create a copy of SkipWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = freezed,}) {
  return _then(_SkipWorkoutRequest(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
