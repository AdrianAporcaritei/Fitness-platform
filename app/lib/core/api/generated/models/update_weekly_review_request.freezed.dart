// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_weekly_review_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateWeeklyReviewRequest {

 int get rating;/// Trimmed; 1-2000 characters after trimming.
 String get message;
/// Create a copy of UpdateWeeklyReviewRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateWeeklyReviewRequestCopyWith<UpdateWeeklyReviewRequest> get copyWith => _$UpdateWeeklyReviewRequestCopyWithImpl<UpdateWeeklyReviewRequest>(this as UpdateWeeklyReviewRequest, _$identity);

  /// Serializes this UpdateWeeklyReviewRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateWeeklyReviewRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateWeeklyReviewRequest&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateWeeklyReviewRequest;
  return Object.hash(runtimeType,_this.rating,_this.message);
}

@override
String toString() {
  final _this = this as UpdateWeeklyReviewRequest;
  return 'UpdateWeeklyReviewRequest(rating: ${_this.rating}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $UpdateWeeklyReviewRequestCopyWith<$Res>  {
  factory $UpdateWeeklyReviewRequestCopyWith(UpdateWeeklyReviewRequest value, $Res Function(UpdateWeeklyReviewRequest) _then) = _$UpdateWeeklyReviewRequestCopyWithImpl;
@useResult
$Res call({
 int rating, String message
});




}
/// @nodoc
class _$UpdateWeeklyReviewRequestCopyWithImpl<$Res>
    implements $UpdateWeeklyReviewRequestCopyWith<$Res> {
  _$UpdateWeeklyReviewRequestCopyWithImpl(this._self, this._then);

  final UpdateWeeklyReviewRequest _self;
  final $Res Function(UpdateWeeklyReviewRequest) _then;

/// Create a copy of UpdateWeeklyReviewRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rating = null,Object? message = null,}) {
  return _then(UpdateWeeklyReviewRequest(
rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateWeeklyReviewRequest].
extension UpdateWeeklyReviewRequestPatterns on UpdateWeeklyReviewRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateWeeklyReviewRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateWeeklyReviewRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateWeeklyReviewRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateWeeklyReviewRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateWeeklyReviewRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateWeeklyReviewRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int rating,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateWeeklyReviewRequest() when $default != null:
return $default(_that.rating,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int rating,  String message)  $default,) {final _that = this;
switch (_that) {
case _UpdateWeeklyReviewRequest():
return $default(_that.rating,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int rating,  String message)?  $default,) {final _that = this;
switch (_that) {
case _UpdateWeeklyReviewRequest() when $default != null:
return $default(_that.rating,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateWeeklyReviewRequest implements UpdateWeeklyReviewRequest {
  const _UpdateWeeklyReviewRequest({required this.rating, required this.message});
  factory _UpdateWeeklyReviewRequest.fromJson(Map<String, dynamic> json) => _$UpdateWeeklyReviewRequestFromJson(json);

@override final  int rating;
/// Trimmed; 1-2000 characters after trimming.
@override final  String message;

/// Create a copy of UpdateWeeklyReviewRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateWeeklyReviewRequestCopyWith<_UpdateWeeklyReviewRequest> get copyWith => __$UpdateWeeklyReviewRequestCopyWithImpl<_UpdateWeeklyReviewRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateWeeklyReviewRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateWeeklyReviewRequest&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rating,message);
}

@override
String toString() {
    return 'UpdateWeeklyReviewRequest(rating: $rating, message: $message)';
}


}

/// @nodoc
abstract mixin class _$UpdateWeeklyReviewRequestCopyWith<$Res> implements $UpdateWeeklyReviewRequestCopyWith<$Res> {
  factory _$UpdateWeeklyReviewRequestCopyWith(_UpdateWeeklyReviewRequest value, $Res Function(_UpdateWeeklyReviewRequest) _then) = __$UpdateWeeklyReviewRequestCopyWithImpl;
@override @useResult
$Res call({
 int rating, String message
});




}
/// @nodoc
class __$UpdateWeeklyReviewRequestCopyWithImpl<$Res>
    implements _$UpdateWeeklyReviewRequestCopyWith<$Res> {
  __$UpdateWeeklyReviewRequestCopyWithImpl(this._self, this._then);

  final _UpdateWeeklyReviewRequest _self;
  final $Res Function(_UpdateWeeklyReviewRequest) _then;

/// Create a copy of UpdateWeeklyReviewRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rating = null,Object? message = null,}) {
  return _then(_UpdateWeeklyReviewRequest(
rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
