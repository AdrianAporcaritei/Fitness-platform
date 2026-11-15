// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_ingredient_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecipeIngredientRequest {

 String get foodId;/// Rounded to 1 decimal.
 num? get quantityG;/// Number of the food's portions; rounded to 2 decimals. The food must have a portion.
 num? get portionCount;
/// Create a copy of RecipeIngredientRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeIngredientRequestCopyWith<RecipeIngredientRequest> get copyWith => _$RecipeIngredientRequestCopyWithImpl<RecipeIngredientRequest>(this as RecipeIngredientRequest, _$identity);

  /// Serializes this RecipeIngredientRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecipeIngredientRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeIngredientRequest&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecipeIngredientRequest;
  return Object.hash(runtimeType,_this.foodId,_this.quantityG,_this.portionCount);
}

@override
String toString() {
  final _this = this as RecipeIngredientRequest;
  return 'RecipeIngredientRequest(foodId: ${_this.foodId}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount})';
}


}

/// @nodoc
abstract mixin class $RecipeIngredientRequestCopyWith<$Res>  {
  factory $RecipeIngredientRequestCopyWith(RecipeIngredientRequest value, $Res Function(RecipeIngredientRequest) _then) = _$RecipeIngredientRequestCopyWithImpl;
@useResult
$Res call({
 String foodId, num? quantityG, num? portionCount
});




}
/// @nodoc
class _$RecipeIngredientRequestCopyWithImpl<$Res>
    implements $RecipeIngredientRequestCopyWith<$Res> {
  _$RecipeIngredientRequestCopyWithImpl(this._self, this._then);

  final RecipeIngredientRequest _self;
  final $Res Function(RecipeIngredientRequest) _then;

/// Create a copy of RecipeIngredientRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? foodId = null,Object? quantityG = freezed,Object? portionCount = freezed,}) {
  return _then(RecipeIngredientRequest(
foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipeIngredientRequest].
extension RecipeIngredientRequestPatterns on RecipeIngredientRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeIngredientRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeIngredientRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeIngredientRequest value)  $default,){
final _that = this;
switch (_that) {
case _RecipeIngredientRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeIngredientRequest value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeIngredientRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String foodId,  num? quantityG,  num? portionCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeIngredientRequest() when $default != null:
return $default(_that.foodId,_that.quantityG,_that.portionCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String foodId,  num? quantityG,  num? portionCount)  $default,) {final _that = this;
switch (_that) {
case _RecipeIngredientRequest():
return $default(_that.foodId,_that.quantityG,_that.portionCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String foodId,  num? quantityG,  num? portionCount)?  $default,) {final _that = this;
switch (_that) {
case _RecipeIngredientRequest() when $default != null:
return $default(_that.foodId,_that.quantityG,_that.portionCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecipeIngredientRequest implements RecipeIngredientRequest {
  const _RecipeIngredientRequest({required this.foodId, this.quantityG, this.portionCount});
  factory _RecipeIngredientRequest.fromJson(Map<String, dynamic> json) => _$RecipeIngredientRequestFromJson(json);

@override final  String foodId;
/// Rounded to 1 decimal.
@override final  num? quantityG;
/// Number of the food's portions; rounded to 2 decimals. The food must have a portion.
@override final  num? portionCount;

/// Create a copy of RecipeIngredientRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeIngredientRequestCopyWith<_RecipeIngredientRequest> get copyWith => __$RecipeIngredientRequestCopyWithImpl<_RecipeIngredientRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipeIngredientRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeIngredientRequest&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,foodId,quantityG,portionCount);
}

@override
String toString() {
    return 'RecipeIngredientRequest(foodId: $foodId, quantityG: $quantityG, portionCount: $portionCount)';
}


}

/// @nodoc
abstract mixin class _$RecipeIngredientRequestCopyWith<$Res> implements $RecipeIngredientRequestCopyWith<$Res> {
  factory _$RecipeIngredientRequestCopyWith(_RecipeIngredientRequest value, $Res Function(_RecipeIngredientRequest) _then) = __$RecipeIngredientRequestCopyWithImpl;
@override @useResult
$Res call({
 String foodId, num? quantityG, num? portionCount
});




}
/// @nodoc
class __$RecipeIngredientRequestCopyWithImpl<$Res>
    implements _$RecipeIngredientRequestCopyWith<$Res> {
  __$RecipeIngredientRequestCopyWithImpl(this._self, this._then);

  final _RecipeIngredientRequest _self;
  final $Res Function(_RecipeIngredientRequest) _then;

/// Create a copy of RecipeIngredientRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? foodId = null,Object? quantityG = freezed,Object? portionCount = freezed,}) {
  return _then(_RecipeIngredientRequest(
foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
