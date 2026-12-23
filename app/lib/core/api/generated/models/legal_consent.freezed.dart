// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'legal_consent.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LegalConsent {

/// Version (a date) of the terms and privacy policy the user was shown.
 String get version;/// Accepts the terms, has read the privacy policy and is at least 18. Must be true.
 bool get terms;/// Explicit consent to the processing of health data. Must be true for a CLIENT; ignored for a COACH.
 bool get healthData;
/// Create a copy of LegalConsent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalConsentCopyWith<LegalConsent> get copyWith => _$LegalConsentCopyWithImpl<LegalConsent>(this as LegalConsent, _$identity);

  /// Serializes this LegalConsent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LegalConsent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalConsent&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.terms, _this.terms) || other.terms == _this.terms)&&(identical(other.healthData, _this.healthData) || other.healthData == _this.healthData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegalConsent;
  return Object.hash(runtimeType,_this.version,_this.terms,_this.healthData);
}

@override
String toString() {
  final _this = this as LegalConsent;
  return 'LegalConsent(version: ${_this.version}, terms: ${_this.terms}, healthData: ${_this.healthData})';
}


}

/// @nodoc
abstract mixin class $LegalConsentCopyWith<$Res>  {
  factory $LegalConsentCopyWith(LegalConsent value, $Res Function(LegalConsent) _then) = _$LegalConsentCopyWithImpl;
@useResult
$Res call({
 String version, bool terms, bool healthData
});




}
/// @nodoc
class _$LegalConsentCopyWithImpl<$Res>
    implements $LegalConsentCopyWith<$Res> {
  _$LegalConsentCopyWithImpl(this._self, this._then);

  final LegalConsent _self;
  final $Res Function(LegalConsent) _then;

/// Create a copy of LegalConsent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? terms = null,Object? healthData = null,}) {
  return _then(LegalConsent(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,terms: null == terms ? _self.terms : terms // ignore: cast_nullable_to_non_nullable
as bool,healthData: null == healthData ? _self.healthData : healthData // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LegalConsent].
extension LegalConsentPatterns on LegalConsent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegalConsent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegalConsent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegalConsent value)  $default,){
final _that = this;
switch (_that) {
case _LegalConsent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegalConsent value)?  $default,){
final _that = this;
switch (_that) {
case _LegalConsent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  bool terms,  bool healthData)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LegalConsent() when $default != null:
return $default(_that.version,_that.terms,_that.healthData);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  bool terms,  bool healthData)  $default,) {final _that = this;
switch (_that) {
case _LegalConsent():
return $default(_that.version,_that.terms,_that.healthData);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  bool terms,  bool healthData)?  $default,) {final _that = this;
switch (_that) {
case _LegalConsent() when $default != null:
return $default(_that.version,_that.terms,_that.healthData);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LegalConsent implements LegalConsent {
  const _LegalConsent({required this.version, required this.terms, required this.healthData});
  factory _LegalConsent.fromJson(Map<String, dynamic> json) => _$LegalConsentFromJson(json);

/// Version (a date) of the terms and privacy policy the user was shown.
@override final  String version;
/// Accepts the terms, has read the privacy policy and is at least 18. Must be true.
@override final  bool terms;
/// Explicit consent to the processing of health data. Must be true for a CLIENT; ignored for a COACH.
@override final  bool healthData;

/// Create a copy of LegalConsent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegalConsentCopyWith<_LegalConsent> get copyWith => __$LegalConsentCopyWithImpl<_LegalConsent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LegalConsentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegalConsent&&(identical(other.version, version) || other.version == version)&&(identical(other.terms, terms) || other.terms == terms)&&(identical(other.healthData, healthData) || other.healthData == healthData));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,terms,healthData);
}

@override
String toString() {
    return 'LegalConsent(version: $version, terms: $terms, healthData: $healthData)';
}


}

/// @nodoc
abstract mixin class _$LegalConsentCopyWith<$Res> implements $LegalConsentCopyWith<$Res> {
  factory _$LegalConsentCopyWith(_LegalConsent value, $Res Function(_LegalConsent) _then) = __$LegalConsentCopyWithImpl;
@override @useResult
$Res call({
 String version, bool terms, bool healthData
});




}
/// @nodoc
class __$LegalConsentCopyWithImpl<$Res>
    implements _$LegalConsentCopyWith<$Res> {
  __$LegalConsentCopyWithImpl(this._self, this._then);

  final _LegalConsent _self;
  final $Res Function(_LegalConsent) _then;

/// Create a copy of LegalConsent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? terms = null,Object? healthData = null,}) {
  return _then(_LegalConsent(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,terms: null == terms ? _self.terms : terms // ignore: cast_nullable_to_non_nullable
as bool,healthData: null == healthData ? _self.healthData : healthData // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
