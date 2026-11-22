// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nutrition_calculation_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NutritionCalculationRequest {

 int? get adjustmentPct; num? get proteinGPerKg; num? get fatGPerKg;
/// Create a copy of NutritionCalculationRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NutritionCalculationRequestCopyWith<NutritionCalculationRequest> get copyWith => _$NutritionCalculationRequestCopyWithImpl<NutritionCalculationRequest>(this as NutritionCalculationRequest, _$identity);

  /// Serializes this NutritionCalculationRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NutritionCalculationRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NutritionCalculationRequest&&(identical(other.adjustmentPct, _this.adjustmentPct) || other.adjustmentPct == _this.adjustmentPct)&&(identical(other.proteinGPerKg, _this.proteinGPerKg) || other.proteinGPerKg == _this.proteinGPerKg)&&(identical(other.fatGPerKg, _this.fatGPerKg) || other.fatGPerKg == _this.fatGPerKg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NutritionCalculationRequest;
  return Object.hash(runtimeType,_this.adjustmentPct,_this.proteinGPerKg,_this.fatGPerKg);
}

@override
String toString() {
  final _this = this as NutritionCalculationRequest;
  return 'NutritionCalculationRequest(adjustmentPct: ${_this.adjustmentPct}, proteinGPerKg: ${_this.proteinGPerKg}, fatGPerKg: ${_this.fatGPerKg})';
}


}

/// @nodoc
abstract mixin class $NutritionCalculationRequestCopyWith<$Res>  {
  factory $NutritionCalculationRequestCopyWith(NutritionCalculationRequest value, $Res Function(NutritionCalculationRequest) _then) = _$NutritionCalculationRequestCopyWithImpl;
@useResult
$Res call({
 int? adjustmentPct, num? proteinGPerKg, num? fatGPerKg
});




}
/// @nodoc
class _$NutritionCalculationRequestCopyWithImpl<$Res>
    implements $NutritionCalculationRequestCopyWith<$Res> {
  _$NutritionCalculationRequestCopyWithImpl(this._self, this._then);

  final NutritionCalculationRequest _self;
  final $Res Function(NutritionCalculationRequest) _then;

/// Create a copy of NutritionCalculationRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? adjustmentPct = freezed,Object? proteinGPerKg = freezed,Object? fatGPerKg = freezed,}) {
  return _then(NutritionCalculationRequest(
adjustmentPct: freezed == adjustmentPct ? _self.adjustmentPct : adjustmentPct // ignore: cast_nullable_to_non_nullable
as int?,proteinGPerKg: freezed == proteinGPerKg ? _self.proteinGPerKg : proteinGPerKg // ignore: cast_nullable_to_non_nullable
as num?,fatGPerKg: freezed == fatGPerKg ? _self.fatGPerKg : fatGPerKg // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [NutritionCalculationRequest].
extension NutritionCalculationRequestPatterns on NutritionCalculationRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NutritionCalculationRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NutritionCalculationRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NutritionCalculationRequest value)  $default,){
final _that = this;
switch (_that) {
case _NutritionCalculationRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NutritionCalculationRequest value)?  $default,){
final _that = this;
switch (_that) {
case _NutritionCalculationRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? adjustmentPct,  num? proteinGPerKg,  num? fatGPerKg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NutritionCalculationRequest() when $default != null:
return $default(_that.adjustmentPct,_that.proteinGPerKg,_that.fatGPerKg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? adjustmentPct,  num? proteinGPerKg,  num? fatGPerKg)  $default,) {final _that = this;
switch (_that) {
case _NutritionCalculationRequest():
return $default(_that.adjustmentPct,_that.proteinGPerKg,_that.fatGPerKg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? adjustmentPct,  num? proteinGPerKg,  num? fatGPerKg)?  $default,) {final _that = this;
switch (_that) {
case _NutritionCalculationRequest() when $default != null:
return $default(_that.adjustmentPct,_that.proteinGPerKg,_that.fatGPerKg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NutritionCalculationRequest implements NutritionCalculationRequest {
  const _NutritionCalculationRequest({this.adjustmentPct, this.proteinGPerKg, this.fatGPerKg});
  factory _NutritionCalculationRequest.fromJson(Map<String, dynamic> json) => _$NutritionCalculationRequestFromJson(json);

@override final  int? adjustmentPct;
@override final  num? proteinGPerKg;
@override final  num? fatGPerKg;

/// Create a copy of NutritionCalculationRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NutritionCalculationRequestCopyWith<_NutritionCalculationRequest> get copyWith => __$NutritionCalculationRequestCopyWithImpl<_NutritionCalculationRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NutritionCalculationRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NutritionCalculationRequest&&(identical(other.adjustmentPct, adjustmentPct) || other.adjustmentPct == adjustmentPct)&&(identical(other.proteinGPerKg, proteinGPerKg) || other.proteinGPerKg == proteinGPerKg)&&(identical(other.fatGPerKg, fatGPerKg) || other.fatGPerKg == fatGPerKg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,adjustmentPct,proteinGPerKg,fatGPerKg);
}

@override
String toString() {
    return 'NutritionCalculationRequest(adjustmentPct: $adjustmentPct, proteinGPerKg: $proteinGPerKg, fatGPerKg: $fatGPerKg)';
}


}

/// @nodoc
abstract mixin class _$NutritionCalculationRequestCopyWith<$Res> implements $NutritionCalculationRequestCopyWith<$Res> {
  factory _$NutritionCalculationRequestCopyWith(_NutritionCalculationRequest value, $Res Function(_NutritionCalculationRequest) _then) = __$NutritionCalculationRequestCopyWithImpl;
@override @useResult
$Res call({
 int? adjustmentPct, num? proteinGPerKg, num? fatGPerKg
});




}
/// @nodoc
class __$NutritionCalculationRequestCopyWithImpl<$Res>
    implements _$NutritionCalculationRequestCopyWith<$Res> {
  __$NutritionCalculationRequestCopyWithImpl(this._self, this._then);

  final _NutritionCalculationRequest _self;
  final $Res Function(_NutritionCalculationRequest) _then;

/// Create a copy of NutritionCalculationRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? adjustmentPct = freezed,Object? proteinGPerKg = freezed,Object? fatGPerKg = freezed,}) {
  return _then(_NutritionCalculationRequest(
adjustmentPct: freezed == adjustmentPct ? _self.adjustmentPct : adjustmentPct // ignore: cast_nullable_to_non_nullable
as int?,proteinGPerKg: freezed == proteinGPerKg ? _self.proteinGPerKg : proteinGPerKg // ignore: cast_nullable_to_non_nullable
as num?,fatGPerKg: freezed == fatGPerKg ? _self.fatGPerKg : fatGPerKg // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
