// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nutrition_target_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NutritionTargetRequest {

 int get kcal; num get proteinG; num get carbsG; num get fatG; NutritionCalculationRequest? get calculation;
/// Create a copy of NutritionTargetRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NutritionTargetRequestCopyWith<NutritionTargetRequest> get copyWith => _$NutritionTargetRequestCopyWithImpl<NutritionTargetRequest>(this as NutritionTargetRequest, _$identity);

  /// Serializes this NutritionTargetRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NutritionTargetRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NutritionTargetRequest&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbsG, _this.carbsG) || other.carbsG == _this.carbsG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG)&&(identical(other.calculation, _this.calculation) || other.calculation == _this.calculation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NutritionTargetRequest;
  return Object.hash(runtimeType,_this.kcal,_this.proteinG,_this.carbsG,_this.fatG,_this.calculation);
}

@override
String toString() {
  final _this = this as NutritionTargetRequest;
  return 'NutritionTargetRequest(kcal: ${_this.kcal}, proteinG: ${_this.proteinG}, carbsG: ${_this.carbsG}, fatG: ${_this.fatG}, calculation: ${_this.calculation})';
}


}

/// @nodoc
abstract mixin class $NutritionTargetRequestCopyWith<$Res>  {
  factory $NutritionTargetRequestCopyWith(NutritionTargetRequest value, $Res Function(NutritionTargetRequest) _then) = _$NutritionTargetRequestCopyWithImpl;
@useResult
$Res call({
 int kcal, num proteinG, num carbsG, num fatG, NutritionCalculationRequest? calculation
});


$NutritionCalculationRequestCopyWith<$Res>? get calculation;

}
/// @nodoc
class _$NutritionTargetRequestCopyWithImpl<$Res>
    implements $NutritionTargetRequestCopyWith<$Res> {
  _$NutritionTargetRequestCopyWithImpl(this._self, this._then);

  final NutritionTargetRequest _self;
  final $Res Function(NutritionTargetRequest) _then;

/// Create a copy of NutritionTargetRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,Object? calculation = freezed,}) {
  return _then(NutritionTargetRequest(
kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,calculation: freezed == calculation ? _self.calculation : calculation // ignore: cast_nullable_to_non_nullable
as NutritionCalculationRequest?,
  ));
}
/// Create a copy of NutritionTargetRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutritionCalculationRequestCopyWith<$Res>? get calculation {
    if (_self.calculation == null) {
    return null;
  }

  return $NutritionCalculationRequestCopyWith<$Res>(_self.calculation!, (value) {
    return _then(_self.copyWith(calculation: value));
  });
}
}


/// Adds pattern-matching-related methods to [NutritionTargetRequest].
extension NutritionTargetRequestPatterns on NutritionTargetRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NutritionTargetRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NutritionTargetRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NutritionTargetRequest value)  $default,){
final _that = this;
switch (_that) {
case _NutritionTargetRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NutritionTargetRequest value)?  $default,){
final _that = this;
switch (_that) {
case _NutritionTargetRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int kcal,  num proteinG,  num carbsG,  num fatG,  NutritionCalculationRequest? calculation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NutritionTargetRequest() when $default != null:
return $default(_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.calculation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int kcal,  num proteinG,  num carbsG,  num fatG,  NutritionCalculationRequest? calculation)  $default,) {final _that = this;
switch (_that) {
case _NutritionTargetRequest():
return $default(_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.calculation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int kcal,  num proteinG,  num carbsG,  num fatG,  NutritionCalculationRequest? calculation)?  $default,) {final _that = this;
switch (_that) {
case _NutritionTargetRequest() when $default != null:
return $default(_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.calculation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NutritionTargetRequest implements NutritionTargetRequest {
  const _NutritionTargetRequest({required this.kcal, required this.proteinG, required this.carbsG, required this.fatG, this.calculation});
  factory _NutritionTargetRequest.fromJson(Map<String, dynamic> json) => _$NutritionTargetRequestFromJson(json);

@override final  int kcal;
@override final  num proteinG;
@override final  num carbsG;
@override final  num fatG;
@override final  NutritionCalculationRequest? calculation;

/// Create a copy of NutritionTargetRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NutritionTargetRequestCopyWith<_NutritionTargetRequest> get copyWith => __$NutritionTargetRequestCopyWithImpl<_NutritionTargetRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NutritionTargetRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NutritionTargetRequest&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG)&&(identical(other.calculation, calculation) || other.calculation == calculation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kcal,proteinG,carbsG,fatG,calculation);
}

@override
String toString() {
    return 'NutritionTargetRequest(kcal: $kcal, proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG, calculation: $calculation)';
}


}

/// @nodoc
abstract mixin class _$NutritionTargetRequestCopyWith<$Res> implements $NutritionTargetRequestCopyWith<$Res> {
  factory _$NutritionTargetRequestCopyWith(_NutritionTargetRequest value, $Res Function(_NutritionTargetRequest) _then) = __$NutritionTargetRequestCopyWithImpl;
@override @useResult
$Res call({
 int kcal, num proteinG, num carbsG, num fatG, NutritionCalculationRequest? calculation
});


@override $NutritionCalculationRequestCopyWith<$Res>? get calculation;

}
/// @nodoc
class __$NutritionTargetRequestCopyWithImpl<$Res>
    implements _$NutritionTargetRequestCopyWith<$Res> {
  __$NutritionTargetRequestCopyWithImpl(this._self, this._then);

  final _NutritionTargetRequest _self;
  final $Res Function(_NutritionTargetRequest) _then;

/// Create a copy of NutritionTargetRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,Object? calculation = freezed,}) {
  return _then(_NutritionTargetRequest(
kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,calculation: freezed == calculation ? _self.calculation : calculation // ignore: cast_nullable_to_non_nullable
as NutritionCalculationRequest?,
  ));
}

/// Create a copy of NutritionTargetRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutritionCalculationRequestCopyWith<$Res>? get calculation {
    if (_self.calculation == null) {
    return null;
  }

  return $NutritionCalculationRequestCopyWith<$Res>(_self.calculation!, (value) {
    return _then(_self.copyWith(calculation: value));
  });
}
}

// dart format on
