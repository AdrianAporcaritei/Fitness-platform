// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'food_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FoodRequest {

 String get name;/// Rounded to 1 decimal.
 num get kcal100g;/// Rounded to 1 decimal.
 num get protein100g;/// Rounded to 1 decimal.
 num get carbs100g;/// Rounded to 1 decimal. Protein + carbs + fat must not exceed 100.
 num get fat100g;/// Rounded to 1 decimal.
 num? get fibre100g;/// Given together with portionG, or not at all.
 String? get portionName;/// Rounded to 1 decimal. Given together with portionName, or not at all.
 num? get portionG;
/// Create a copy of FoodRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FoodRequestCopyWith<FoodRequest> get copyWith => _$FoodRequestCopyWithImpl<FoodRequest>(this as FoodRequest, _$identity);

  /// Serializes this FoodRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FoodRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FoodRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kcal100g, _this.kcal100g) || other.kcal100g == _this.kcal100g)&&(identical(other.protein100g, _this.protein100g) || other.protein100g == _this.protein100g)&&(identical(other.carbs100g, _this.carbs100g) || other.carbs100g == _this.carbs100g)&&(identical(other.fat100g, _this.fat100g) || other.fat100g == _this.fat100g)&&(identical(other.fibre100g, _this.fibre100g) || other.fibre100g == _this.fibre100g)&&(identical(other.portionName, _this.portionName) || other.portionName == _this.portionName)&&(identical(other.portionG, _this.portionG) || other.portionG == _this.portionG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FoodRequest;
  return Object.hash(runtimeType,_this.name,_this.kcal100g,_this.protein100g,_this.carbs100g,_this.fat100g,_this.fibre100g,_this.portionName,_this.portionG);
}

@override
String toString() {
  final _this = this as FoodRequest;
  return 'FoodRequest(name: ${_this.name}, kcal100g: ${_this.kcal100g}, protein100g: ${_this.protein100g}, carbs100g: ${_this.carbs100g}, fat100g: ${_this.fat100g}, fibre100g: ${_this.fibre100g}, portionName: ${_this.portionName}, portionG: ${_this.portionG})';
}


}

/// @nodoc
abstract mixin class $FoodRequestCopyWith<$Res>  {
  factory $FoodRequestCopyWith(FoodRequest value, $Res Function(FoodRequest) _then) = _$FoodRequestCopyWithImpl;
@useResult
$Res call({
 String name, num kcal100g, num protein100g, num carbs100g, num fat100g, num? fibre100g, String? portionName, num? portionG
});




}
/// @nodoc
class _$FoodRequestCopyWithImpl<$Res>
    implements $FoodRequestCopyWith<$Res> {
  _$FoodRequestCopyWithImpl(this._self, this._then);

  final FoodRequest _self;
  final $Res Function(FoodRequest) _then;

/// Create a copy of FoodRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? kcal100g = null,Object? protein100g = null,Object? carbs100g = null,Object? fat100g = null,Object? fibre100g = freezed,Object? portionName = freezed,Object? portionG = freezed,}) {
  return _then(FoodRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kcal100g: null == kcal100g ? _self.kcal100g : kcal100g // ignore: cast_nullable_to_non_nullable
as num,protein100g: null == protein100g ? _self.protein100g : protein100g // ignore: cast_nullable_to_non_nullable
as num,carbs100g: null == carbs100g ? _self.carbs100g : carbs100g // ignore: cast_nullable_to_non_nullable
as num,fat100g: null == fat100g ? _self.fat100g : fat100g // ignore: cast_nullable_to_non_nullable
as num,fibre100g: freezed == fibre100g ? _self.fibre100g : fibre100g // ignore: cast_nullable_to_non_nullable
as num?,portionName: freezed == portionName ? _self.portionName : portionName // ignore: cast_nullable_to_non_nullable
as String?,portionG: freezed == portionG ? _self.portionG : portionG // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [FoodRequest].
extension FoodRequestPatterns on FoodRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FoodRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FoodRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FoodRequest value)  $default,){
final _that = this;
switch (_that) {
case _FoodRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FoodRequest value)?  $default,){
final _that = this;
switch (_that) {
case _FoodRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  num kcal100g,  num protein100g,  num carbs100g,  num fat100g,  num? fibre100g,  String? portionName,  num? portionG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FoodRequest() when $default != null:
return $default(_that.name,_that.kcal100g,_that.protein100g,_that.carbs100g,_that.fat100g,_that.fibre100g,_that.portionName,_that.portionG);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  num kcal100g,  num protein100g,  num carbs100g,  num fat100g,  num? fibre100g,  String? portionName,  num? portionG)  $default,) {final _that = this;
switch (_that) {
case _FoodRequest():
return $default(_that.name,_that.kcal100g,_that.protein100g,_that.carbs100g,_that.fat100g,_that.fibre100g,_that.portionName,_that.portionG);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  num kcal100g,  num protein100g,  num carbs100g,  num fat100g,  num? fibre100g,  String? portionName,  num? portionG)?  $default,) {final _that = this;
switch (_that) {
case _FoodRequest() when $default != null:
return $default(_that.name,_that.kcal100g,_that.protein100g,_that.carbs100g,_that.fat100g,_that.fibre100g,_that.portionName,_that.portionG);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FoodRequest implements FoodRequest {
  const _FoodRequest({required this.name, required this.kcal100g, required this.protein100g, required this.carbs100g, required this.fat100g, this.fibre100g, this.portionName, this.portionG});
  factory _FoodRequest.fromJson(Map<String, dynamic> json) => _$FoodRequestFromJson(json);

@override final  String name;
/// Rounded to 1 decimal.
@override final  num kcal100g;
/// Rounded to 1 decimal.
@override final  num protein100g;
/// Rounded to 1 decimal.
@override final  num carbs100g;
/// Rounded to 1 decimal. Protein + carbs + fat must not exceed 100.
@override final  num fat100g;
/// Rounded to 1 decimal.
@override final  num? fibre100g;
/// Given together with portionG, or not at all.
@override final  String? portionName;
/// Rounded to 1 decimal. Given together with portionName, or not at all.
@override final  num? portionG;

/// Create a copy of FoodRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FoodRequestCopyWith<_FoodRequest> get copyWith => __$FoodRequestCopyWithImpl<_FoodRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FoodRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FoodRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.kcal100g, kcal100g) || other.kcal100g == kcal100g)&&(identical(other.protein100g, protein100g) || other.protein100g == protein100g)&&(identical(other.carbs100g, carbs100g) || other.carbs100g == carbs100g)&&(identical(other.fat100g, fat100g) || other.fat100g == fat100g)&&(identical(other.fibre100g, fibre100g) || other.fibre100g == fibre100g)&&(identical(other.portionName, portionName) || other.portionName == portionName)&&(identical(other.portionG, portionG) || other.portionG == portionG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,kcal100g,protein100g,carbs100g,fat100g,fibre100g,portionName,portionG);
}

@override
String toString() {
    return 'FoodRequest(name: $name, kcal100g: $kcal100g, protein100g: $protein100g, carbs100g: $carbs100g, fat100g: $fat100g, fibre100g: $fibre100g, portionName: $portionName, portionG: $portionG)';
}


}

/// @nodoc
abstract mixin class _$FoodRequestCopyWith<$Res> implements $FoodRequestCopyWith<$Res> {
  factory _$FoodRequestCopyWith(_FoodRequest value, $Res Function(_FoodRequest) _then) = __$FoodRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, num kcal100g, num protein100g, num carbs100g, num fat100g, num? fibre100g, String? portionName, num? portionG
});




}
/// @nodoc
class __$FoodRequestCopyWithImpl<$Res>
    implements _$FoodRequestCopyWith<$Res> {
  __$FoodRequestCopyWithImpl(this._self, this._then);

  final _FoodRequest _self;
  final $Res Function(_FoodRequest) _then;

/// Create a copy of FoodRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? kcal100g = null,Object? protein100g = null,Object? carbs100g = null,Object? fat100g = null,Object? fibre100g = freezed,Object? portionName = freezed,Object? portionG = freezed,}) {
  return _then(_FoodRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kcal100g: null == kcal100g ? _self.kcal100g : kcal100g // ignore: cast_nullable_to_non_nullable
as num,protein100g: null == protein100g ? _self.protein100g : protein100g // ignore: cast_nullable_to_non_nullable
as num,carbs100g: null == carbs100g ? _self.carbs100g : carbs100g // ignore: cast_nullable_to_non_nullable
as num,fat100g: null == fat100g ? _self.fat100g : fat100g // ignore: cast_nullable_to_non_nullable
as num,fibre100g: freezed == fibre100g ? _self.fibre100g : fibre100g // ignore: cast_nullable_to_non_nullable
as num?,portionName: freezed == portionName ? _self.portionName : portionName // ignore: cast_nullable_to_non_nullable
as String?,portionG: freezed == portionG ? _self.portionG : portionG // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
