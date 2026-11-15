// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_ingredient.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecipeIngredient {

 String get id; String get foodId;/// In the request's language.
 String get foodName; FoodOwner get foodOwner; bool get foodDeleted;/// The food's current portion.
 String? get portionName;/// The food's current portion.
 num? get portionG; num get quantityG;/// Set when the ingredient was entered in portions.
 num? get portionCount;/// For this amount.
 num get kcal; num get proteinG; num get carbsG; num get fatG; num get fibreG;
/// Create a copy of RecipeIngredient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeIngredientCopyWith<RecipeIngredient> get copyWith => _$RecipeIngredientCopyWithImpl<RecipeIngredient>(this as RecipeIngredient, _$identity);

  /// Serializes this RecipeIngredient to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecipeIngredient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeIngredient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.foodName, _this.foodName) || other.foodName == _this.foodName)&&(identical(other.foodOwner, _this.foodOwner) || other.foodOwner == _this.foodOwner)&&(identical(other.foodDeleted, _this.foodDeleted) || other.foodDeleted == _this.foodDeleted)&&(identical(other.portionName, _this.portionName) || other.portionName == _this.portionName)&&(identical(other.portionG, _this.portionG) || other.portionG == _this.portionG)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbsG, _this.carbsG) || other.carbsG == _this.carbsG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG)&&(identical(other.fibreG, _this.fibreG) || other.fibreG == _this.fibreG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecipeIngredient;
  return Object.hash(runtimeType,_this.id,_this.foodId,_this.foodName,_this.foodOwner,_this.foodDeleted,_this.portionName,_this.portionG,_this.quantityG,_this.portionCount,_this.kcal,_this.proteinG,_this.carbsG,_this.fatG,_this.fibreG);
}

@override
String toString() {
  final _this = this as RecipeIngredient;
  return 'RecipeIngredient(id: ${_this.id}, foodId: ${_this.foodId}, foodName: ${_this.foodName}, foodOwner: ${_this.foodOwner}, foodDeleted: ${_this.foodDeleted}, portionName: ${_this.portionName}, portionG: ${_this.portionG}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, kcal: ${_this.kcal}, proteinG: ${_this.proteinG}, carbsG: ${_this.carbsG}, fatG: ${_this.fatG}, fibreG: ${_this.fibreG})';
}


}

/// @nodoc
abstract mixin class $RecipeIngredientCopyWith<$Res>  {
  factory $RecipeIngredientCopyWith(RecipeIngredient value, $Res Function(RecipeIngredient) _then) = _$RecipeIngredientCopyWithImpl;
@useResult
$Res call({
 String id, String foodId, String foodName, FoodOwner foodOwner, bool foodDeleted, String? portionName, num? portionG, num quantityG, num? portionCount, num kcal, num proteinG, num carbsG, num fatG, num fibreG
});




}
/// @nodoc
class _$RecipeIngredientCopyWithImpl<$Res>
    implements $RecipeIngredientCopyWith<$Res> {
  _$RecipeIngredientCopyWithImpl(this._self, this._then);

  final RecipeIngredient _self;
  final $Res Function(RecipeIngredient) _then;

/// Create a copy of RecipeIngredient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? foodId = null,Object? foodName = null,Object? foodOwner = null,Object? foodDeleted = null,Object? portionName = freezed,Object? portionG = freezed,Object? quantityG = null,Object? portionCount = freezed,Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,Object? fibreG = null,}) {
  return _then(RecipeIngredient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,foodName: null == foodName ? _self.foodName : foodName // ignore: cast_nullable_to_non_nullable
as String,foodOwner: null == foodOwner ? _self.foodOwner : foodOwner // ignore: cast_nullable_to_non_nullable
as FoodOwner,foodDeleted: null == foodDeleted ? _self.foodDeleted : foodDeleted // ignore: cast_nullable_to_non_nullable
as bool,portionName: freezed == portionName ? _self.portionName : portionName // ignore: cast_nullable_to_non_nullable
as String?,portionG: freezed == portionG ? _self.portionG : portionG // ignore: cast_nullable_to_non_nullable
as num?,quantityG: null == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as num,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,fibreG: null == fibreG ? _self.fibreG : fibreG // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipeIngredient].
extension RecipeIngredientPatterns on RecipeIngredient {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeIngredient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeIngredient() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeIngredient value)  $default,){
final _that = this;
switch (_that) {
case _RecipeIngredient():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeIngredient value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeIngredient() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String foodId,  String foodName,  FoodOwner foodOwner,  bool foodDeleted,  String? portionName,  num? portionG,  num quantityG,  num? portionCount,  num kcal,  num proteinG,  num carbsG,  num fatG,  num fibreG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeIngredient() when $default != null:
return $default(_that.id,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.portionName,_that.portionG,_that.quantityG,_that.portionCount,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.fibreG);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String foodId,  String foodName,  FoodOwner foodOwner,  bool foodDeleted,  String? portionName,  num? portionG,  num quantityG,  num? portionCount,  num kcal,  num proteinG,  num carbsG,  num fatG,  num fibreG)  $default,) {final _that = this;
switch (_that) {
case _RecipeIngredient():
return $default(_that.id,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.portionName,_that.portionG,_that.quantityG,_that.portionCount,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.fibreG);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String foodId,  String foodName,  FoodOwner foodOwner,  bool foodDeleted,  String? portionName,  num? portionG,  num quantityG,  num? portionCount,  num kcal,  num proteinG,  num carbsG,  num fatG,  num fibreG)?  $default,) {final _that = this;
switch (_that) {
case _RecipeIngredient() when $default != null:
return $default(_that.id,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.portionName,_that.portionG,_that.quantityG,_that.portionCount,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.fibreG);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecipeIngredient implements RecipeIngredient {
  const _RecipeIngredient({required this.id, required this.foodId, required this.foodName, required this.foodOwner, required this.foodDeleted, required this.portionName, required this.portionG, required this.quantityG, required this.portionCount, required this.kcal, required this.proteinG, required this.carbsG, required this.fatG, required this.fibreG});
  factory _RecipeIngredient.fromJson(Map<String, dynamic> json) => _$RecipeIngredientFromJson(json);

@override final  String id;
@override final  String foodId;
/// In the request's language.
@override final  String foodName;
@override final  FoodOwner foodOwner;
@override final  bool foodDeleted;
/// The food's current portion.
@override final  String? portionName;
/// The food's current portion.
@override final  num? portionG;
@override final  num quantityG;
/// Set when the ingredient was entered in portions.
@override final  num? portionCount;
/// For this amount.
@override final  num kcal;
@override final  num proteinG;
@override final  num carbsG;
@override final  num fatG;
@override final  num fibreG;

/// Create a copy of RecipeIngredient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeIngredientCopyWith<_RecipeIngredient> get copyWith => __$RecipeIngredientCopyWithImpl<_RecipeIngredient>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipeIngredientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeIngredient&&(identical(other.id, id) || other.id == id)&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.foodName, foodName) || other.foodName == foodName)&&(identical(other.foodOwner, foodOwner) || other.foodOwner == foodOwner)&&(identical(other.foodDeleted, foodDeleted) || other.foodDeleted == foodDeleted)&&(identical(other.portionName, portionName) || other.portionName == portionName)&&(identical(other.portionG, portionG) || other.portionG == portionG)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG)&&(identical(other.fibreG, fibreG) || other.fibreG == fibreG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,foodId,foodName,foodOwner,foodDeleted,portionName,portionG,quantityG,portionCount,kcal,proteinG,carbsG,fatG,fibreG);
}

@override
String toString() {
    return 'RecipeIngredient(id: $id, foodId: $foodId, foodName: $foodName, foodOwner: $foodOwner, foodDeleted: $foodDeleted, portionName: $portionName, portionG: $portionG, quantityG: $quantityG, portionCount: $portionCount, kcal: $kcal, proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG, fibreG: $fibreG)';
}


}

/// @nodoc
abstract mixin class _$RecipeIngredientCopyWith<$Res> implements $RecipeIngredientCopyWith<$Res> {
  factory _$RecipeIngredientCopyWith(_RecipeIngredient value, $Res Function(_RecipeIngredient) _then) = __$RecipeIngredientCopyWithImpl;
@override @useResult
$Res call({
 String id, String foodId, String foodName, FoodOwner foodOwner, bool foodDeleted, String? portionName, num? portionG, num quantityG, num? portionCount, num kcal, num proteinG, num carbsG, num fatG, num fibreG
});




}
/// @nodoc
class __$RecipeIngredientCopyWithImpl<$Res>
    implements _$RecipeIngredientCopyWith<$Res> {
  __$RecipeIngredientCopyWithImpl(this._self, this._then);

  final _RecipeIngredient _self;
  final $Res Function(_RecipeIngredient) _then;

/// Create a copy of RecipeIngredient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? foodId = null,Object? foodName = null,Object? foodOwner = null,Object? foodDeleted = null,Object? portionName = freezed,Object? portionG = freezed,Object? quantityG = null,Object? portionCount = freezed,Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,Object? fibreG = null,}) {
  return _then(_RecipeIngredient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,foodName: null == foodName ? _self.foodName : foodName // ignore: cast_nullable_to_non_nullable
as String,foodOwner: null == foodOwner ? _self.foodOwner : foodOwner // ignore: cast_nullable_to_non_nullable
as FoodOwner,foodDeleted: null == foodDeleted ? _self.foodDeleted : foodDeleted // ignore: cast_nullable_to_non_nullable
as bool,portionName: freezed == portionName ? _self.portionName : portionName // ignore: cast_nullable_to_non_nullable
as String?,portionG: freezed == portionG ? _self.portionG : portionG // ignore: cast_nullable_to_non_nullable
as num?,quantityG: null == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as num,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,fibreG: null == fibreG ? _self.fibreG : fibreG // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}

// dart format on
