// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_eaten_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealEatenRequest {

 bool get eaten;
/// Create a copy of MealEatenRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealEatenRequestCopyWith<MealEatenRequest> get copyWith => _$MealEatenRequestCopyWithImpl<MealEatenRequest>(this as MealEatenRequest, _$identity);

  /// Serializes this MealEatenRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealEatenRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealEatenRequest&&(identical(other.eaten, _this.eaten) || other.eaten == _this.eaten));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealEatenRequest;
  return Object.hash(runtimeType,_this.eaten);
}

@override
String toString() {
  final _this = this as MealEatenRequest;
  return 'MealEatenRequest(eaten: ${_this.eaten})';
}


}

/// @nodoc
abstract mixin class $MealEatenRequestCopyWith<$Res>  {
  factory $MealEatenRequestCopyWith(MealEatenRequest value, $Res Function(MealEatenRequest) _then) = _$MealEatenRequestCopyWithImpl;
@useResult
$Res call({
 bool eaten
});




}
/// @nodoc
class _$MealEatenRequestCopyWithImpl<$Res>
    implements $MealEatenRequestCopyWith<$Res> {
  _$MealEatenRequestCopyWithImpl(this._self, this._then);

  final MealEatenRequest _self;
  final $Res Function(MealEatenRequest) _then;

/// Create a copy of MealEatenRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eaten = null,}) {
  return _then(MealEatenRequest(
eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MealEatenRequest].
extension MealEatenRequestPatterns on MealEatenRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealEatenRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealEatenRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealEatenRequest value)  $default,){
final _that = this;
switch (_that) {
case _MealEatenRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealEatenRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MealEatenRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool eaten)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealEatenRequest() when $default != null:
return $default(_that.eaten);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool eaten)  $default,) {final _that = this;
switch (_that) {
case _MealEatenRequest():
return $default(_that.eaten);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool eaten)?  $default,) {final _that = this;
switch (_that) {
case _MealEatenRequest() when $default != null:
return $default(_that.eaten);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealEatenRequest implements MealEatenRequest {
  const _MealEatenRequest({required this.eaten});
  factory _MealEatenRequest.fromJson(Map<String, dynamic> json) => _$MealEatenRequestFromJson(json);

@override final  bool eaten;

/// Create a copy of MealEatenRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealEatenRequestCopyWith<_MealEatenRequest> get copyWith => __$MealEatenRequestCopyWithImpl<_MealEatenRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealEatenRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealEatenRequest&&(identical(other.eaten, eaten) || other.eaten == eaten));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eaten);
}

@override
String toString() {
    return 'MealEatenRequest(eaten: $eaten)';
}


}

/// @nodoc
abstract mixin class _$MealEatenRequestCopyWith<$Res> implements $MealEatenRequestCopyWith<$Res> {
  factory _$MealEatenRequestCopyWith(_MealEatenRequest value, $Res Function(_MealEatenRequest) _then) = __$MealEatenRequestCopyWithImpl;
@override @useResult
$Res call({
 bool eaten
});




}
/// @nodoc
class __$MealEatenRequestCopyWithImpl<$Res>
    implements _$MealEatenRequestCopyWith<$Res> {
  __$MealEatenRequestCopyWithImpl(this._self, this._then);

  final _MealEatenRequest _self;
  final $Res Function(_MealEatenRequest) _then;

/// Create a copy of MealEatenRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eaten = null,}) {
  return _then(_MealEatenRequest(
eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
