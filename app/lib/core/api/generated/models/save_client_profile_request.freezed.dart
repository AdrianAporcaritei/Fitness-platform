// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'save_client_profile_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SaveClientProfileRequest {

/// Age must be 14-100 full years, counted from today in the client's own timezone.
 DateTime get birthDate; Sex get sex; num get heightCm; ActivityLevel get activityLevel; DietaryPreference? get dietaryPreference; BmrFormula? get bmrFormula;
/// Create a copy of SaveClientProfileRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaveClientProfileRequestCopyWith<SaveClientProfileRequest> get copyWith => _$SaveClientProfileRequestCopyWithImpl<SaveClientProfileRequest>(this as SaveClientProfileRequest, _$identity);

  /// Serializes this SaveClientProfileRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SaveClientProfileRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaveClientProfileRequest&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.activityLevel, _this.activityLevel) || other.activityLevel == _this.activityLevel)&&(identical(other.dietaryPreference, _this.dietaryPreference) || other.dietaryPreference == _this.dietaryPreference)&&(identical(other.bmrFormula, _this.bmrFormula) || other.bmrFormula == _this.bmrFormula));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SaveClientProfileRequest;
  return Object.hash(runtimeType,_this.birthDate,_this.sex,_this.heightCm,_this.activityLevel,_this.dietaryPreference,_this.bmrFormula);
}

@override
String toString() {
  final _this = this as SaveClientProfileRequest;
  return 'SaveClientProfileRequest(birthDate: ${_this.birthDate}, sex: ${_this.sex}, heightCm: ${_this.heightCm}, activityLevel: ${_this.activityLevel}, dietaryPreference: ${_this.dietaryPreference}, bmrFormula: ${_this.bmrFormula})';
}


}

/// @nodoc
abstract mixin class $SaveClientProfileRequestCopyWith<$Res>  {
  factory $SaveClientProfileRequestCopyWith(SaveClientProfileRequest value, $Res Function(SaveClientProfileRequest) _then) = _$SaveClientProfileRequestCopyWithImpl;
@useResult
$Res call({
 DateTime birthDate, Sex sex, num heightCm, ActivityLevel activityLevel, DietaryPreference? dietaryPreference, BmrFormula? bmrFormula
});




}
/// @nodoc
class _$SaveClientProfileRequestCopyWithImpl<$Res>
    implements $SaveClientProfileRequestCopyWith<$Res> {
  _$SaveClientProfileRequestCopyWithImpl(this._self, this._then);

  final SaveClientProfileRequest _self;
  final $Res Function(SaveClientProfileRequest) _then;

/// Create a copy of SaveClientProfileRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? birthDate = null,Object? sex = null,Object? heightCm = null,Object? activityLevel = null,Object? dietaryPreference = freezed,Object? bmrFormula = freezed,}) {
  return _then(SaveClientProfileRequest(
birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,heightCm: null == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as num,activityLevel: null == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as ActivityLevel,dietaryPreference: freezed == dietaryPreference ? _self.dietaryPreference : dietaryPreference // ignore: cast_nullable_to_non_nullable
as DietaryPreference?,bmrFormula: freezed == bmrFormula ? _self.bmrFormula : bmrFormula // ignore: cast_nullable_to_non_nullable
as BmrFormula?,
  ));
}

}


/// Adds pattern-matching-related methods to [SaveClientProfileRequest].
extension SaveClientProfileRequestPatterns on SaveClientProfileRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SaveClientProfileRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SaveClientProfileRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SaveClientProfileRequest value)  $default,){
final _that = this;
switch (_that) {
case _SaveClientProfileRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SaveClientProfileRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SaveClientProfileRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime birthDate,  Sex sex,  num heightCm,  ActivityLevel activityLevel,  DietaryPreference? dietaryPreference,  BmrFormula? bmrFormula)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SaveClientProfileRequest() when $default != null:
return $default(_that.birthDate,_that.sex,_that.heightCm,_that.activityLevel,_that.dietaryPreference,_that.bmrFormula);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime birthDate,  Sex sex,  num heightCm,  ActivityLevel activityLevel,  DietaryPreference? dietaryPreference,  BmrFormula? bmrFormula)  $default,) {final _that = this;
switch (_that) {
case _SaveClientProfileRequest():
return $default(_that.birthDate,_that.sex,_that.heightCm,_that.activityLevel,_that.dietaryPreference,_that.bmrFormula);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime birthDate,  Sex sex,  num heightCm,  ActivityLevel activityLevel,  DietaryPreference? dietaryPreference,  BmrFormula? bmrFormula)?  $default,) {final _that = this;
switch (_that) {
case _SaveClientProfileRequest() when $default != null:
return $default(_that.birthDate,_that.sex,_that.heightCm,_that.activityLevel,_that.dietaryPreference,_that.bmrFormula);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SaveClientProfileRequest implements SaveClientProfileRequest {
  const _SaveClientProfileRequest({required this.birthDate, required this.sex, required this.heightCm, required this.activityLevel, this.dietaryPreference, this.bmrFormula});
  factory _SaveClientProfileRequest.fromJson(Map<String, dynamic> json) => _$SaveClientProfileRequestFromJson(json);

/// Age must be 14-100 full years, counted from today in the client's own timezone.
@override final  DateTime birthDate;
@override final  Sex sex;
@override final  num heightCm;
@override final  ActivityLevel activityLevel;
@override final  DietaryPreference? dietaryPreference;
@override final  BmrFormula? bmrFormula;

/// Create a copy of SaveClientProfileRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaveClientProfileRequestCopyWith<_SaveClientProfileRequest> get copyWith => __$SaveClientProfileRequestCopyWithImpl<_SaveClientProfileRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaveClientProfileRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaveClientProfileRequest&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.activityLevel, activityLevel) || other.activityLevel == activityLevel)&&(identical(other.dietaryPreference, dietaryPreference) || other.dietaryPreference == dietaryPreference)&&(identical(other.bmrFormula, bmrFormula) || other.bmrFormula == bmrFormula));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,birthDate,sex,heightCm,activityLevel,dietaryPreference,bmrFormula);
}

@override
String toString() {
    return 'SaveClientProfileRequest(birthDate: $birthDate, sex: $sex, heightCm: $heightCm, activityLevel: $activityLevel, dietaryPreference: $dietaryPreference, bmrFormula: $bmrFormula)';
}


}

/// @nodoc
abstract mixin class _$SaveClientProfileRequestCopyWith<$Res> implements $SaveClientProfileRequestCopyWith<$Res> {
  factory _$SaveClientProfileRequestCopyWith(_SaveClientProfileRequest value, $Res Function(_SaveClientProfileRequest) _then) = __$SaveClientProfileRequestCopyWithImpl;
@override @useResult
$Res call({
 DateTime birthDate, Sex sex, num heightCm, ActivityLevel activityLevel, DietaryPreference? dietaryPreference, BmrFormula? bmrFormula
});




}
/// @nodoc
class __$SaveClientProfileRequestCopyWithImpl<$Res>
    implements _$SaveClientProfileRequestCopyWith<$Res> {
  __$SaveClientProfileRequestCopyWithImpl(this._self, this._then);

  final _SaveClientProfileRequest _self;
  final $Res Function(_SaveClientProfileRequest) _then;

/// Create a copy of SaveClientProfileRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? birthDate = null,Object? sex = null,Object? heightCm = null,Object? activityLevel = null,Object? dietaryPreference = freezed,Object? bmrFormula = freezed,}) {
  return _then(_SaveClientProfileRequest(
birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime,sex: null == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex,heightCm: null == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as num,activityLevel: null == activityLevel ? _self.activityLevel : activityLevel // ignore: cast_nullable_to_non_nullable
as ActivityLevel,dietaryPreference: freezed == dietaryPreference ? _self.dietaryPreference : dietaryPreference // ignore: cast_nullable_to_non_nullable
as DietaryPreference?,bmrFormula: freezed == bmrFormula ? _self.bmrFormula : bmrFormula // ignore: cast_nullable_to_non_nullable
as BmrFormula?,
  ));
}


}

// dart format on
