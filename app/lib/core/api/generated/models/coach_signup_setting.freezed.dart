// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coach_signup_setting.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CoachSignupSetting {

/// Whether anyone may sign up as a coach.
 bool get enabled;
/// Create a copy of CoachSignupSetting
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoachSignupSettingCopyWith<CoachSignupSetting> get copyWith => _$CoachSignupSettingCopyWithImpl<CoachSignupSetting>(this as CoachSignupSetting, _$identity);

  /// Serializes this CoachSignupSetting to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CoachSignupSetting;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoachSignupSetting&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CoachSignupSetting;
  return Object.hash(runtimeType,_this.enabled);
}

@override
String toString() {
  final _this = this as CoachSignupSetting;
  return 'CoachSignupSetting(enabled: ${_this.enabled})';
}


}

/// @nodoc
abstract mixin class $CoachSignupSettingCopyWith<$Res>  {
  factory $CoachSignupSettingCopyWith(CoachSignupSetting value, $Res Function(CoachSignupSetting) _then) = _$CoachSignupSettingCopyWithImpl;
@useResult
$Res call({
 bool enabled
});




}
/// @nodoc
class _$CoachSignupSettingCopyWithImpl<$Res>
    implements $CoachSignupSettingCopyWith<$Res> {
  _$CoachSignupSettingCopyWithImpl(this._self, this._then);

  final CoachSignupSetting _self;
  final $Res Function(CoachSignupSetting) _then;

/// Create a copy of CoachSignupSetting
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,}) {
  return _then(CoachSignupSetting(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CoachSignupSetting].
extension CoachSignupSettingPatterns on CoachSignupSetting {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoachSignupSetting value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoachSignupSetting() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoachSignupSetting value)  $default,){
final _that = this;
switch (_that) {
case _CoachSignupSetting():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoachSignupSetting value)?  $default,){
final _that = this;
switch (_that) {
case _CoachSignupSetting() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CoachSignupSetting() when $default != null:
return $default(_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled)  $default,) {final _that = this;
switch (_that) {
case _CoachSignupSetting():
return $default(_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _CoachSignupSetting() when $default != null:
return $default(_that.enabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CoachSignupSetting implements CoachSignupSetting {
  const _CoachSignupSetting({required this.enabled});
  factory _CoachSignupSetting.fromJson(Map<String, dynamic> json) => _$CoachSignupSettingFromJson(json);

/// Whether anyone may sign up as a coach.
@override final  bool enabled;

/// Create a copy of CoachSignupSetting
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoachSignupSettingCopyWith<_CoachSignupSetting> get copyWith => __$CoachSignupSettingCopyWithImpl<_CoachSignupSetting>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CoachSignupSettingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoachSignupSetting&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled);
}

@override
String toString() {
    return 'CoachSignupSetting(enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$CoachSignupSettingCopyWith<$Res> implements $CoachSignupSettingCopyWith<$Res> {
  factory _$CoachSignupSettingCopyWith(_CoachSignupSetting value, $Res Function(_CoachSignupSetting) _then) = __$CoachSignupSettingCopyWithImpl;
@override @useResult
$Res call({
 bool enabled
});




}
/// @nodoc
class __$CoachSignupSettingCopyWithImpl<$Res>
    implements _$CoachSignupSettingCopyWith<$Res> {
  __$CoachSignupSettingCopyWithImpl(this._self, this._then);

  final _CoachSignupSetting _self;
  final $Res Function(_CoachSignupSetting) _then;

/// Create a copy of CoachSignupSetting
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,}) {
  return _then(_CoachSignupSetting(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
