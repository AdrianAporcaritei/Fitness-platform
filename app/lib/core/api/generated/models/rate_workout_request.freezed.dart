// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rate_workout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RateWorkoutRequest {

 int get rating;
/// Create a copy of RateWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RateWorkoutRequestCopyWith<RateWorkoutRequest> get copyWith => _$RateWorkoutRequestCopyWithImpl<RateWorkoutRequest>(this as RateWorkoutRequest, _$identity);

  /// Serializes this RateWorkoutRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RateWorkoutRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RateWorkoutRequest&&(identical(other.rating, _this.rating) || other.rating == _this.rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RateWorkoutRequest;
  return Object.hash(runtimeType,_this.rating);
}

@override
String toString() {
  final _this = this as RateWorkoutRequest;
  return 'RateWorkoutRequest(rating: ${_this.rating})';
}


}

/// @nodoc
abstract mixin class $RateWorkoutRequestCopyWith<$Res>  {
  factory $RateWorkoutRequestCopyWith(RateWorkoutRequest value, $Res Function(RateWorkoutRequest) _then) = _$RateWorkoutRequestCopyWithImpl;
@useResult
$Res call({
 int rating
});




}
/// @nodoc
class _$RateWorkoutRequestCopyWithImpl<$Res>
    implements $RateWorkoutRequestCopyWith<$Res> {
  _$RateWorkoutRequestCopyWithImpl(this._self, this._then);

  final RateWorkoutRequest _self;
  final $Res Function(RateWorkoutRequest) _then;

/// Create a copy of RateWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rating = null,}) {
  return _then(RateWorkoutRequest(
rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RateWorkoutRequest].
extension RateWorkoutRequestPatterns on RateWorkoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RateWorkoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RateWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RateWorkoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _RateWorkoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RateWorkoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _RateWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int rating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RateWorkoutRequest() when $default != null:
return $default(_that.rating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int rating)  $default,) {final _that = this;
switch (_that) {
case _RateWorkoutRequest():
return $default(_that.rating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int rating)?  $default,) {final _that = this;
switch (_that) {
case _RateWorkoutRequest() when $default != null:
return $default(_that.rating);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RateWorkoutRequest implements RateWorkoutRequest {
  const _RateWorkoutRequest({required this.rating});
  factory _RateWorkoutRequest.fromJson(Map<String, dynamic> json) => _$RateWorkoutRequestFromJson(json);

@override final  int rating;

/// Create a copy of RateWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RateWorkoutRequestCopyWith<_RateWorkoutRequest> get copyWith => __$RateWorkoutRequestCopyWithImpl<_RateWorkoutRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RateWorkoutRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RateWorkoutRequest&&(identical(other.rating, rating) || other.rating == rating));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rating);
}

@override
String toString() {
    return 'RateWorkoutRequest(rating: $rating)';
}


}

/// @nodoc
abstract mixin class _$RateWorkoutRequestCopyWith<$Res> implements $RateWorkoutRequestCopyWith<$Res> {
  factory _$RateWorkoutRequestCopyWith(_RateWorkoutRequest value, $Res Function(_RateWorkoutRequest) _then) = __$RateWorkoutRequestCopyWithImpl;
@override @useResult
$Res call({
 int rating
});




}
/// @nodoc
class __$RateWorkoutRequestCopyWithImpl<$Res>
    implements _$RateWorkoutRequestCopyWith<$Res> {
  __$RateWorkoutRequestCopyWithImpl(this._self, this._then);

  final _RateWorkoutRequest _self;
  final $Res Function(_RateWorkoutRequest) _then;

/// Create a copy of RateWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rating = null,}) {
  return _then(_RateWorkoutRequest(
rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
