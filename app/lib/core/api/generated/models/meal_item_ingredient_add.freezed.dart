// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_item_ingredient_add.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealItemIngredientAdd {

 String get foodId;/// Rounded to 1 decimal.
 num? get quantityG;/// Rounded to 2 decimals. The food must have a portion.
 num? get portionCount;
/// Create a copy of MealItemIngredientAdd
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealItemIngredientAddCopyWith<MealItemIngredientAdd> get copyWith => _$MealItemIngredientAddCopyWithImpl<MealItemIngredientAdd>(this as MealItemIngredientAdd, _$identity);

  /// Serializes this MealItemIngredientAdd to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealItemIngredientAdd;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealItemIngredientAdd&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealItemIngredientAdd;
  return Object.hash(runtimeType,_this.foodId,_this.quantityG,_this.portionCount);
}

@override
String toString() {
  final _this = this as MealItemIngredientAdd;
  return 'MealItemIngredientAdd(foodId: ${_this.foodId}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount})';
}


}

/// @nodoc
abstract mixin class $MealItemIngredientAddCopyWith<$Res>  {
  factory $MealItemIngredientAddCopyWith(MealItemIngredientAdd value, $Res Function(MealItemIngredientAdd) _then) = _$MealItemIngredientAddCopyWithImpl;
@useResult
$Res call({
 String foodId, num? quantityG, num? portionCount
});




}
/// @nodoc
class _$MealItemIngredientAddCopyWithImpl<$Res>
    implements $MealItemIngredientAddCopyWith<$Res> {
  _$MealItemIngredientAddCopyWithImpl(this._self, this._then);

  final MealItemIngredientAdd _self;
  final $Res Function(MealItemIngredientAdd) _then;

/// Create a copy of MealItemIngredientAdd
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? foodId = null,Object? quantityG = freezed,Object? portionCount = freezed,}) {
  return _then(MealItemIngredientAdd(
foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealItemIngredientAdd].
extension MealItemIngredientAddPatterns on MealItemIngredientAdd {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealItemIngredientAdd value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealItemIngredientAdd() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealItemIngredientAdd value)  $default,){
final _that = this;
switch (_that) {
case _MealItemIngredientAdd():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealItemIngredientAdd value)?  $default,){
final _that = this;
switch (_that) {
case _MealItemIngredientAdd() when $default != null:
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
case _MealItemIngredientAdd() when $default != null:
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
case _MealItemIngredientAdd():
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
case _MealItemIngredientAdd() when $default != null:
return $default(_that.foodId,_that.quantityG,_that.portionCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealItemIngredientAdd implements MealItemIngredientAdd {
  const _MealItemIngredientAdd({required this.foodId, this.quantityG, this.portionCount});
  factory _MealItemIngredientAdd.fromJson(Map<String, dynamic> json) => _$MealItemIngredientAddFromJson(json);

@override final  String foodId;
/// Rounded to 1 decimal.
@override final  num? quantityG;
/// Rounded to 2 decimals. The food must have a portion.
@override final  num? portionCount;

/// Create a copy of MealItemIngredientAdd
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealItemIngredientAddCopyWith<_MealItemIngredientAdd> get copyWith => __$MealItemIngredientAddCopyWithImpl<_MealItemIngredientAdd>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealItemIngredientAddToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealItemIngredientAdd&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,foodId,quantityG,portionCount);
}

@override
String toString() {
    return 'MealItemIngredientAdd(foodId: $foodId, quantityG: $quantityG, portionCount: $portionCount)';
}


}

/// @nodoc
abstract mixin class _$MealItemIngredientAddCopyWith<$Res> implements $MealItemIngredientAddCopyWith<$Res> {
  factory _$MealItemIngredientAddCopyWith(_MealItemIngredientAdd value, $Res Function(_MealItemIngredientAdd) _then) = __$MealItemIngredientAddCopyWithImpl;
@override @useResult
$Res call({
 String foodId, num? quantityG, num? portionCount
});




}
/// @nodoc
class __$MealItemIngredientAddCopyWithImpl<$Res>
    implements _$MealItemIngredientAddCopyWith<$Res> {
  __$MealItemIngredientAddCopyWithImpl(this._self, this._then);

  final _MealItemIngredientAdd _self;
  final $Res Function(_MealItemIngredientAdd) _then;

/// Create a copy of MealItemIngredientAdd
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? foodId = null,Object? quantityG = freezed,Object? portionCount = freezed,}) {
  return _then(_MealItemIngredientAdd(
foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
