// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'two_factor_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TwoFactorStatus {

 bool get enabled;/// Unused backup codes; 0 while two-factor login is off.
 int get backupCodesLeft;
/// Create a copy of TwoFactorStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TwoFactorStatusCopyWith<TwoFactorStatus> get copyWith => _$TwoFactorStatusCopyWithImpl<TwoFactorStatus>(this as TwoFactorStatus, _$identity);

  /// Serializes this TwoFactorStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TwoFactorStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TwoFactorStatus&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.backupCodesLeft, _this.backupCodesLeft) || other.backupCodesLeft == _this.backupCodesLeft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TwoFactorStatus;
  return Object.hash(runtimeType,_this.enabled,_this.backupCodesLeft);
}

@override
String toString() {
  final _this = this as TwoFactorStatus;
  return 'TwoFactorStatus(enabled: ${_this.enabled}, backupCodesLeft: ${_this.backupCodesLeft})';
}


}

/// @nodoc
abstract mixin class $TwoFactorStatusCopyWith<$Res>  {
  factory $TwoFactorStatusCopyWith(TwoFactorStatus value, $Res Function(TwoFactorStatus) _then) = _$TwoFactorStatusCopyWithImpl;
@useResult
$Res call({
 bool enabled, int backupCodesLeft
});




}
/// @nodoc
class _$TwoFactorStatusCopyWithImpl<$Res>
    implements $TwoFactorStatusCopyWith<$Res> {
  _$TwoFactorStatusCopyWithImpl(this._self, this._then);

  final TwoFactorStatus _self;
  final $Res Function(TwoFactorStatus) _then;

/// Create a copy of TwoFactorStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? backupCodesLeft = null,}) {
  return _then(TwoFactorStatus(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,backupCodesLeft: null == backupCodesLeft ? _self.backupCodesLeft : backupCodesLeft // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TwoFactorStatus].
extension TwoFactorStatusPatterns on TwoFactorStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TwoFactorStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TwoFactorStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TwoFactorStatus value)  $default,){
final _that = this;
switch (_that) {
case _TwoFactorStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TwoFactorStatus value)?  $default,){
final _that = this;
switch (_that) {
case _TwoFactorStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  int backupCodesLeft)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TwoFactorStatus() when $default != null:
return $default(_that.enabled,_that.backupCodesLeft);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  int backupCodesLeft)  $default,) {final _that = this;
switch (_that) {
case _TwoFactorStatus():
return $default(_that.enabled,_that.backupCodesLeft);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  int backupCodesLeft)?  $default,) {final _that = this;
switch (_that) {
case _TwoFactorStatus() when $default != null:
return $default(_that.enabled,_that.backupCodesLeft);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TwoFactorStatus implements TwoFactorStatus {
  const _TwoFactorStatus({required this.enabled, required this.backupCodesLeft});
  factory _TwoFactorStatus.fromJson(Map<String, dynamic> json) => _$TwoFactorStatusFromJson(json);

@override final  bool enabled;
/// Unused backup codes; 0 while two-factor login is off.
@override final  int backupCodesLeft;

/// Create a copy of TwoFactorStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TwoFactorStatusCopyWith<_TwoFactorStatus> get copyWith => __$TwoFactorStatusCopyWithImpl<_TwoFactorStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TwoFactorStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TwoFactorStatus&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.backupCodesLeft, backupCodesLeft) || other.backupCodesLeft == backupCodesLeft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,backupCodesLeft);
}

@override
String toString() {
    return 'TwoFactorStatus(enabled: $enabled, backupCodesLeft: $backupCodesLeft)';
}


}

/// @nodoc
abstract mixin class _$TwoFactorStatusCopyWith<$Res> implements $TwoFactorStatusCopyWith<$Res> {
  factory _$TwoFactorStatusCopyWith(_TwoFactorStatus value, $Res Function(_TwoFactorStatus) _then) = __$TwoFactorStatusCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, int backupCodesLeft
});




}
/// @nodoc
class __$TwoFactorStatusCopyWithImpl<$Res>
    implements _$TwoFactorStatusCopyWith<$Res> {
  __$TwoFactorStatusCopyWithImpl(this._self, this._then);

  final _TwoFactorStatus _self;
  final $Res Function(_TwoFactorStatus) _then;

/// Create a copy of TwoFactorStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? backupCodesLeft = null,}) {
  return _then(_TwoFactorStatus(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,backupCodesLeft: null == backupCodesLeft ? _self.backupCodesLeft : backupCodesLeft // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
