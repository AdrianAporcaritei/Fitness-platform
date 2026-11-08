// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'finish_workout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FinishWorkoutRequest {

 int? get perceivedExertion; int? get rating; String? get comment;
/// Create a copy of FinishWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinishWorkoutRequestCopyWith<FinishWorkoutRequest> get copyWith => _$FinishWorkoutRequestCopyWithImpl<FinishWorkoutRequest>(this as FinishWorkoutRequest, _$identity);

  /// Serializes this FinishWorkoutRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FinishWorkoutRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinishWorkoutRequest&&(identical(other.perceivedExertion, _this.perceivedExertion) || other.perceivedExertion == _this.perceivedExertion)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.comment, _this.comment) || other.comment == _this.comment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FinishWorkoutRequest;
  return Object.hash(runtimeType,_this.perceivedExertion,_this.rating,_this.comment);
}

@override
String toString() {
  final _this = this as FinishWorkoutRequest;
  return 'FinishWorkoutRequest(perceivedExertion: ${_this.perceivedExertion}, rating: ${_this.rating}, comment: ${_this.comment})';
}


}

/// @nodoc
abstract mixin class $FinishWorkoutRequestCopyWith<$Res>  {
  factory $FinishWorkoutRequestCopyWith(FinishWorkoutRequest value, $Res Function(FinishWorkoutRequest) _then) = _$FinishWorkoutRequestCopyWithImpl;
@useResult
$Res call({
 int? perceivedExertion, int? rating, String? comment
});




}
/// @nodoc
class _$FinishWorkoutRequestCopyWithImpl<$Res>
    implements $FinishWorkoutRequestCopyWith<$Res> {
  _$FinishWorkoutRequestCopyWithImpl(this._self, this._then);

  final FinishWorkoutRequest _self;
  final $Res Function(FinishWorkoutRequest) _then;

/// Create a copy of FinishWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? perceivedExertion = freezed,Object? rating = freezed,Object? comment = freezed,}) {
  return _then(FinishWorkoutRequest(
perceivedExertion: freezed == perceivedExertion ? _self.perceivedExertion : perceivedExertion // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FinishWorkoutRequest].
extension FinishWorkoutRequestPatterns on FinishWorkoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinishWorkoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinishWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinishWorkoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _FinishWorkoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinishWorkoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _FinishWorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? perceivedExertion,  int? rating,  String? comment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinishWorkoutRequest() when $default != null:
return $default(_that.perceivedExertion,_that.rating,_that.comment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? perceivedExertion,  int? rating,  String? comment)  $default,) {final _that = this;
switch (_that) {
case _FinishWorkoutRequest():
return $default(_that.perceivedExertion,_that.rating,_that.comment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? perceivedExertion,  int? rating,  String? comment)?  $default,) {final _that = this;
switch (_that) {
case _FinishWorkoutRequest() when $default != null:
return $default(_that.perceivedExertion,_that.rating,_that.comment);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinishWorkoutRequest implements FinishWorkoutRequest {
  const _FinishWorkoutRequest({this.perceivedExertion, this.rating, this.comment});
  factory _FinishWorkoutRequest.fromJson(Map<String, dynamic> json) => _$FinishWorkoutRequestFromJson(json);

@override final  int? perceivedExertion;
@override final  int? rating;
@override final  String? comment;

/// Create a copy of FinishWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinishWorkoutRequestCopyWith<_FinishWorkoutRequest> get copyWith => __$FinishWorkoutRequestCopyWithImpl<_FinishWorkoutRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinishWorkoutRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinishWorkoutRequest&&(identical(other.perceivedExertion, perceivedExertion) || other.perceivedExertion == perceivedExertion)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.comment, comment) || other.comment == comment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,perceivedExertion,rating,comment);
}

@override
String toString() {
    return 'FinishWorkoutRequest(perceivedExertion: $perceivedExertion, rating: $rating, comment: $comment)';
}


}

/// @nodoc
abstract mixin class _$FinishWorkoutRequestCopyWith<$Res> implements $FinishWorkoutRequestCopyWith<$Res> {
  factory _$FinishWorkoutRequestCopyWith(_FinishWorkoutRequest value, $Res Function(_FinishWorkoutRequest) _then) = __$FinishWorkoutRequestCopyWithImpl;
@override @useResult
$Res call({
 int? perceivedExertion, int? rating, String? comment
});




}
/// @nodoc
class __$FinishWorkoutRequestCopyWithImpl<$Res>
    implements _$FinishWorkoutRequestCopyWith<$Res> {
  __$FinishWorkoutRequestCopyWithImpl(this._self, this._then);

  final _FinishWorkoutRequest _self;
  final $Res Function(_FinishWorkoutRequest) _then;

/// Create a copy of FinishWorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? perceivedExertion = freezed,Object? rating = freezed,Object? comment = freezed,}) {
  return _then(_FinishWorkoutRequest(
perceivedExertion: freezed == perceivedExertion ? _self.perceivedExertion : perceivedExertion // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
