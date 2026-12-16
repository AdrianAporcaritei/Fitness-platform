// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_nutrition_day_review_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SetNutritionDayReviewRequest {

 NutritionVerdict get verdict;/// Trimmed; blank is stored as null; at most 2000 characters after trimming.
 String? get message;
/// Create a copy of SetNutritionDayReviewRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetNutritionDayReviewRequestCopyWith<SetNutritionDayReviewRequest> get copyWith => _$SetNutritionDayReviewRequestCopyWithImpl<SetNutritionDayReviewRequest>(this as SetNutritionDayReviewRequest, _$identity);

  /// Serializes this SetNutritionDayReviewRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SetNutritionDayReviewRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetNutritionDayReviewRequest&&(identical(other.verdict, _this.verdict) || other.verdict == _this.verdict)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SetNutritionDayReviewRequest;
  return Object.hash(runtimeType,_this.verdict,_this.message);
}

@override
String toString() {
  final _this = this as SetNutritionDayReviewRequest;
  return 'SetNutritionDayReviewRequest(verdict: ${_this.verdict}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $SetNutritionDayReviewRequestCopyWith<$Res>  {
  factory $SetNutritionDayReviewRequestCopyWith(SetNutritionDayReviewRequest value, $Res Function(SetNutritionDayReviewRequest) _then) = _$SetNutritionDayReviewRequestCopyWithImpl;
@useResult
$Res call({
 NutritionVerdict verdict, String? message
});




}
/// @nodoc
class _$SetNutritionDayReviewRequestCopyWithImpl<$Res>
    implements $SetNutritionDayReviewRequestCopyWith<$Res> {
  _$SetNutritionDayReviewRequestCopyWithImpl(this._self, this._then);

  final SetNutritionDayReviewRequest _self;
  final $Res Function(SetNutritionDayReviewRequest) _then;

/// Create a copy of SetNutritionDayReviewRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? verdict = null,Object? message = freezed,}) {
  return _then(SetNutritionDayReviewRequest(
verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as NutritionVerdict,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SetNutritionDayReviewRequest].
extension SetNutritionDayReviewRequestPatterns on SetNutritionDayReviewRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetNutritionDayReviewRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetNutritionDayReviewRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetNutritionDayReviewRequest value)  $default,){
final _that = this;
switch (_that) {
case _SetNutritionDayReviewRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetNutritionDayReviewRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SetNutritionDayReviewRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NutritionVerdict verdict,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetNutritionDayReviewRequest() when $default != null:
return $default(_that.verdict,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NutritionVerdict verdict,  String? message)  $default,) {final _that = this;
switch (_that) {
case _SetNutritionDayReviewRequest():
return $default(_that.verdict,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NutritionVerdict verdict,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _SetNutritionDayReviewRequest() when $default != null:
return $default(_that.verdict,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetNutritionDayReviewRequest implements SetNutritionDayReviewRequest {
  const _SetNutritionDayReviewRequest({required this.verdict, this.message});
  factory _SetNutritionDayReviewRequest.fromJson(Map<String, dynamic> json) => _$SetNutritionDayReviewRequestFromJson(json);

@override final  NutritionVerdict verdict;
/// Trimmed; blank is stored as null; at most 2000 characters after trimming.
@override final  String? message;

/// Create a copy of SetNutritionDayReviewRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetNutritionDayReviewRequestCopyWith<_SetNutritionDayReviewRequest> get copyWith => __$SetNutritionDayReviewRequestCopyWithImpl<_SetNutritionDayReviewRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetNutritionDayReviewRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetNutritionDayReviewRequest&&(identical(other.verdict, verdict) || other.verdict == verdict)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,verdict,message);
}

@override
String toString() {
    return 'SetNutritionDayReviewRequest(verdict: $verdict, message: $message)';
}


}

/// @nodoc
abstract mixin class _$SetNutritionDayReviewRequestCopyWith<$Res> implements $SetNutritionDayReviewRequestCopyWith<$Res> {
  factory _$SetNutritionDayReviewRequestCopyWith(_SetNutritionDayReviewRequest value, $Res Function(_SetNutritionDayReviewRequest) _then) = __$SetNutritionDayReviewRequestCopyWithImpl;
@override @useResult
$Res call({
 NutritionVerdict verdict, String? message
});




}
/// @nodoc
class __$SetNutritionDayReviewRequestCopyWithImpl<$Res>
    implements _$SetNutritionDayReviewRequestCopyWith<$Res> {
  __$SetNutritionDayReviewRequestCopyWithImpl(this._self, this._then);

  final _SetNutritionDayReviewRequest _self;
  final $Res Function(_SetNutritionDayReviewRequest) _then;

/// Create a copy of SetNutritionDayReviewRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? verdict = null,Object? message = freezed,}) {
  return _then(_SetNutritionDayReviewRequest(
verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as NutritionVerdict,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
