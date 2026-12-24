// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'two_factor_confirm_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TwoFactorConfirmRequest {

/// The 6-digit code the authenticator app shows; spaces are ignored.
 String get code;/// Refresh token of the current session; that session is kept.
 String get refreshToken;
/// Create a copy of TwoFactorConfirmRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TwoFactorConfirmRequestCopyWith<TwoFactorConfirmRequest> get copyWith => _$TwoFactorConfirmRequestCopyWithImpl<TwoFactorConfirmRequest>(this as TwoFactorConfirmRequest, _$identity);

  /// Serializes this TwoFactorConfirmRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TwoFactorConfirmRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TwoFactorConfirmRequest&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.refreshToken, _this.refreshToken) || other.refreshToken == _this.refreshToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TwoFactorConfirmRequest;
  return Object.hash(runtimeType,_this.code,_this.refreshToken);
}

@override
String toString() {
  final _this = this as TwoFactorConfirmRequest;
  return 'TwoFactorConfirmRequest(code: ${_this.code}, refreshToken: ${_this.refreshToken})';
}


}

/// @nodoc
abstract mixin class $TwoFactorConfirmRequestCopyWith<$Res>  {
  factory $TwoFactorConfirmRequestCopyWith(TwoFactorConfirmRequest value, $Res Function(TwoFactorConfirmRequest) _then) = _$TwoFactorConfirmRequestCopyWithImpl;
@useResult
$Res call({
 String code, String refreshToken
});




}
/// @nodoc
class _$TwoFactorConfirmRequestCopyWithImpl<$Res>
    implements $TwoFactorConfirmRequestCopyWith<$Res> {
  _$TwoFactorConfirmRequestCopyWithImpl(this._self, this._then);

  final TwoFactorConfirmRequest _self;
  final $Res Function(TwoFactorConfirmRequest) _then;

/// Create a copy of TwoFactorConfirmRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? refreshToken = null,}) {
  return _then(TwoFactorConfirmRequest(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TwoFactorConfirmRequest].
extension TwoFactorConfirmRequestPatterns on TwoFactorConfirmRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TwoFactorConfirmRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TwoFactorConfirmRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TwoFactorConfirmRequest value)  $default,){
final _that = this;
switch (_that) {
case _TwoFactorConfirmRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TwoFactorConfirmRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TwoFactorConfirmRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String refreshToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TwoFactorConfirmRequest() when $default != null:
return $default(_that.code,_that.refreshToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String refreshToken)  $default,) {final _that = this;
switch (_that) {
case _TwoFactorConfirmRequest():
return $default(_that.code,_that.refreshToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String refreshToken)?  $default,) {final _that = this;
switch (_that) {
case _TwoFactorConfirmRequest() when $default != null:
return $default(_that.code,_that.refreshToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TwoFactorConfirmRequest implements TwoFactorConfirmRequest {
  const _TwoFactorConfirmRequest({required this.code, required this.refreshToken});
  factory _TwoFactorConfirmRequest.fromJson(Map<String, dynamic> json) => _$TwoFactorConfirmRequestFromJson(json);

/// The 6-digit code the authenticator app shows; spaces are ignored.
@override final  String code;
/// Refresh token of the current session; that session is kept.
@override final  String refreshToken;

/// Create a copy of TwoFactorConfirmRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TwoFactorConfirmRequestCopyWith<_TwoFactorConfirmRequest> get copyWith => __$TwoFactorConfirmRequestCopyWithImpl<_TwoFactorConfirmRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TwoFactorConfirmRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TwoFactorConfirmRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,refreshToken);
}

@override
String toString() {
    return 'TwoFactorConfirmRequest(code: $code, refreshToken: $refreshToken)';
}


}

/// @nodoc
abstract mixin class _$TwoFactorConfirmRequestCopyWith<$Res> implements $TwoFactorConfirmRequestCopyWith<$Res> {
  factory _$TwoFactorConfirmRequestCopyWith(_TwoFactorConfirmRequest value, $Res Function(_TwoFactorConfirmRequest) _then) = __$TwoFactorConfirmRequestCopyWithImpl;
@override @useResult
$Res call({
 String code, String refreshToken
});




}
/// @nodoc
class __$TwoFactorConfirmRequestCopyWithImpl<$Res>
    implements _$TwoFactorConfirmRequestCopyWith<$Res> {
  __$TwoFactorConfirmRequestCopyWithImpl(this._self, this._then);

  final _TwoFactorConfirmRequest _self;
  final $Res Function(_TwoFactorConfirmRequest) _then;

/// Create a copy of TwoFactorConfirmRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? refreshToken = null,}) {
  return _then(_TwoFactorConfirmRequest(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
