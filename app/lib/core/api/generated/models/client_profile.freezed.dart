// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientProfile {

 DateTime get birthDate; Sex get sex; num get heightCm; ActivityLevel get activityLevel; BmrFormula get bmrFormula; DietaryPreference? get dietaryPreference; DateTime get updatedAt;
/// Create a copy of ClientProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientProfileCopyWith<ClientProfile> get copyWith => _$ClientProfileCopyWithImpl<ClientProfile>(this as ClientProfile, _$identity);

  /// Serializes this ClientProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientProfile&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.activityLevel, _this.activityLevel) || other.activityLevel == _this.activityLevel)&&(identical(other.bmrFormula, _this.bmrFormula) || other.bmrFormula == _this.bmrFormula)&&(identical(other.dietaryPreference, _this.dietaryPreference) || other.dietaryPreference == _this.dietaryPreference)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientProfile;
  return Object.hash(runtimeType,_this.birthDate,_this.sex,_this.heightCm,_this.activityLevel,_this.bmrFormula,_this.dietaryPreference,_this.updatedAt);
}

@override
String toString() {
  final _this = this as ClientProfile;
  return 'ClientProfile(birthDate: ${_this.birthDate}, sex: ${_this.sex}, heightCm: ${_this.heightCm}, activityLevel: ${_this.activityLevel}, bmrFormula: ${_this.bmrFormula}, dietaryPreference: ${_this.dietaryPreference}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ClientProfileCopyWith<$Res>  {
  factory $ClientProfileCopyWith(ClientProfile value, $Res Function(ClientProfile) _then) = _$ClientProfileCopyWithImpl;
@useResult
$Res call({
 DateTime birthDate, Sex sex, num heightCm, ActivityLevel activityLevel, BmrFormula bmrFormula, DietaryPreference? dietaryPreference, DateTime updatedAt
});




}
/// @nodoc
class _$ClientProfileCopyWithImpl<$Res>
    implements $ClientProfileCopyWith<$Res> {
  _$ClientProfileCopyWithImpl(this._self, this._then);

  final ClientProfile _self;
  final $Res Function(ClientProfile) _then;

/// Create a copy of ClientProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? birthDate = null,Object? sex = null,Object? heightCm = null,Object? activityLevel = null,Object? bmrFormula = null,Object? dietaryPreference = freezed,Object? updatedAt = null,}) {
  return _then(ClientProfile(
birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,heightCm: null == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as num,activityLevel: null == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as ActivityLevel,bmrFormula: null == bmrFormula ? _self.bmrFormula : bmrFormula // ignore: cast_nullable_to_non_nullable
as BmrFormula,dietaryPreference: freezed == dietaryPreference ? _self.dietaryPreference : dietaryPreference // ignore: cast_nullable_to_non_nullable
as DietaryPreference?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientProfile].
extension ClientProfilePatterns on ClientProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientProfile value)  $default,){
final _that = this;
switch (_that) {
case _ClientProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientProfile value)?  $default,){
final _that = this;
switch (_that) {
case _ClientProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime birthDate,  Sex sex,  num heightCm,  ActivityLevel activityLevel,  BmrFormula bmrFormula,  DietaryPreference? dietaryPreference,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientProfile() when $default != null:
return $default(_that.birthDate,_that.sex,_that.heightCm,_that.activityLevel,_that.bmrFormula,_that.dietaryPreference,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime birthDate,  Sex sex,  num heightCm,  ActivityLevel activityLevel,  BmrFormula bmrFormula,  DietaryPreference? dietaryPreference,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _ClientProfile():
return $default(_that.birthDate,_that.sex,_that.heightCm,_that.activityLevel,_that.bmrFormula,_that.dietaryPreference,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime birthDate,  Sex sex,  num heightCm,  ActivityLevel activityLevel,  BmrFormula bmrFormula,  DietaryPreference? dietaryPreference,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ClientProfile() when $default != null:
return $default(_that.birthDate,_that.sex,_that.heightCm,_that.activityLevel,_that.bmrFormula,_that.dietaryPreference,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientProfile implements ClientProfile {
  const _ClientProfile({required this.birthDate, required this.sex, required this.heightCm, required this.activityLevel, required this.bmrFormula, required this.dietaryPreference, required this.updatedAt});
  factory _ClientProfile.fromJson(Map<String, dynamic> json) => _$ClientProfileFromJson(json);

@override final  DateTime birthDate;
@override final  Sex sex;
@override final  num heightCm;
@override final  ActivityLevel activityLevel;
@override final  BmrFormula bmrFormula;
@override final  DietaryPreference? dietaryPreference;
@override final  DateTime updatedAt;

/// Create a copy of ClientProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientProfileCopyWith<_ClientProfile> get copyWith => __$ClientProfileCopyWithImpl<_ClientProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientProfile&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.activityLevel, activityLevel) || other.activityLevel == activityLevel)&&(identical(other.bmrFormula, bmrFormula) || other.bmrFormula == bmrFormula)&&(identical(other.dietaryPreference, dietaryPreference) || other.dietaryPreference == dietaryPreference)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,birthDate,sex,heightCm,activityLevel,bmrFormula,dietaryPreference,updatedAt);
}

@override
String toString() {
    return 'ClientProfile(birthDate: $birthDate, sex: $sex, heightCm: $heightCm, activityLevel: $activityLevel, bmrFormula: $bmrFormula, dietaryPreference: $dietaryPreference, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ClientProfileCopyWith<$Res> implements $ClientProfileCopyWith<$Res> {
  factory _$ClientProfileCopyWith(_ClientProfile value, $Res Function(_ClientProfile) _then) = __$ClientProfileCopyWithImpl;
@override @useResult
$Res call({
 DateTime birthDate, Sex sex, num heightCm, ActivityLevel activityLevel, BmrFormula bmrFormula, DietaryPreference? dietaryPreference, DateTime updatedAt
});




}
/// @nodoc
class __$ClientProfileCopyWithImpl<$Res>
    implements _$ClientProfileCopyWith<$Res> {
  __$ClientProfileCopyWithImpl(this._self, this._then);

  final _ClientProfile _self;
  final $Res Function(_ClientProfile) _then;

/// Create a copy of ClientProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? birthDate = null,Object? sex = null,Object? heightCm = null,Object? activityLevel = null,Object? bmrFormula = null,Object? dietaryPreference = freezed,Object? updatedAt = null,}) {
  return _then(_ClientProfile(
birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,heightCm: null == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as num,activityLevel: null == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as ActivityLevel,bmrFormula: null == bmrFormula ? _self.bmrFormula : bmrFormula // ignore: cast_nullable_to_non_nullable
as BmrFormula,dietaryPreference: freezed == dietaryPreference ? _self.dietaryPreference : dietaryPreference // ignore: cast_nullable_to_non_nullable
as DietaryPreference?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
