// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'two_factor_action_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TwoFactorActionRequest {

/// The caller's own password.
 String get password;/// A 6-digit code from the authenticator app (spaces are ignored), or an unused backup code (any case, spaces and dashes ignored).
 String get code;
/// Create a copy of TwoFactorActionRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TwoFactorActionRequestCopyWith<TwoFactorActionRequest> get copyWith => _$TwoFactorActionRequestCopyWithImpl<TwoFactorActionRequest>(this as TwoFactorActionRequest, _$identity);

  /// Serializes this TwoFactorActionRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TwoFactorActionRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TwoFactorActionRequest&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.code, _this.code) || other.code == _this.code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TwoFactorActionRequest;
  return Object.hash(runtimeType,_this.password,_this.code);
}

@override
String toString() {
  final _this = this as TwoFactorActionRequest;
  return 'TwoFactorActionRequest(password: ${_this.password}, code: ${_this.code})';
}


}

/// @nodoc
abstract mixin class $TwoFactorActionRequestCopyWith<$Res>  {
  factory $TwoFactorActionRequestCopyWith(TwoFactorActionRequest value, $Res Function(TwoFactorActionRequest) _then) = _$TwoFactorActionRequestCopyWithImpl;
@useResult
$Res call({
 String password, String code
});




}
/// @nodoc
class _$TwoFactorActionRequestCopyWithImpl<$Res>
    implements $TwoFactorActionRequestCopyWith<$Res> {
  _$TwoFactorActionRequestCopyWithImpl(this._self, this._then);

  final TwoFactorActionRequest _self;
  final $Res Function(TwoFactorActionRequest) _then;

/// Create a copy of TwoFactorActionRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? password = null,Object? code = null,}) {
  return _then(TwoFactorActionRequest(
password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TwoFactorActionRequest].
extension TwoFactorActionRequestPatterns on TwoFactorActionRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TwoFactorActionRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TwoFactorActionRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TwoFactorActionRequest value)  $default,){
final _that = this;
switch (_that) {
case _TwoFactorActionRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TwoFactorActionRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TwoFactorActionRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String password,  String code)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TwoFactorActionRequest() when $default != null:
return $default(_that.password,_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String password,  String code)  $default,) {final _that = this;
switch (_that) {
case _TwoFactorActionRequest():
return $default(_that.password,_that.code);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String password,  String code)?  $default,) {final _that = this;
switch (_that) {
case _TwoFactorActionRequest() when $default != null:
return $default(_that.password,_that.code);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TwoFactorActionRequest implements TwoFactorActionRequest {
  const _TwoFactorActionRequest({required this.password, required this.code});
  factory _TwoFactorActionRequest.fromJson(Map<String, dynamic> json) => _$TwoFactorActionRequestFromJson(json);

/// The caller's own password.
@override final  String password;
/// A 6-digit code from the authenticator app (spaces are ignored), or an unused backup code (any case, spaces and dashes ignored).
@override final  String code;

/// Create a copy of TwoFactorActionRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TwoFactorActionRequestCopyWith<_TwoFactorActionRequest> get copyWith => __$TwoFactorActionRequestCopyWithImpl<_TwoFactorActionRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TwoFactorActionRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TwoFactorActionRequest&&(identical(other.password, password) || other.password == password)&&(identical(other.code, code) || other.code == code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,password,code);
}

@override
String toString() {
    return 'TwoFactorActionRequest(password: $password, code: $code)';
}


}

/// @nodoc
abstract mixin class _$TwoFactorActionRequestCopyWith<$Res> implements $TwoFactorActionRequestCopyWith<$Res> {
  factory _$TwoFactorActionRequestCopyWith(_TwoFactorActionRequest value, $Res Function(_TwoFactorActionRequest) _then) = __$TwoFactorActionRequestCopyWithImpl;
@override @useResult
$Res call({
 String password, String code
});




}
/// @nodoc
class __$TwoFactorActionRequestCopyWithImpl<$Res>
    implements _$TwoFactorActionRequestCopyWith<$Res> {
  __$TwoFactorActionRequestCopyWithImpl(this._self, this._then);

  final _TwoFactorActionRequest _self;
  final $Res Function(_TwoFactorActionRequest) _then;

/// Create a copy of TwoFactorActionRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? password = null,Object? code = null,}) {
  return _then(_TwoFactorActionRequest(
password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
