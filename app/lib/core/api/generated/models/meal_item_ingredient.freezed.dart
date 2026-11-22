// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_item_ingredient.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealItemIngredient {

 String get id; String get foodId;/// In the request's language.
 String get foodName; FoodOwner get foodOwner; bool get foodDeleted; num get quantityG;/// Set when the ingredient was entered in portions.
 num? get portionCount;/// The planned grams; null when the client added the ingredient (and always null in templates).
 num? get originalQuantityG; bool get addedByClient;/// The client removed this planned ingredient; it no longer counts toward the item's values.
 bool get removed; Nutrients get nutrients;
/// Create a copy of MealItemIngredient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealItemIngredientCopyWith<MealItemIngredient> get copyWith => _$MealItemIngredientCopyWithImpl<MealItemIngredient>(this as MealItemIngredient, _$identity);

  /// Serializes this MealItemIngredient to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealItemIngredient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealItemIngredient&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.foodName, _this.foodName) || other.foodName == _this.foodName)&&(identical(other.foodOwner, _this.foodOwner) || other.foodOwner == _this.foodOwner)&&(identical(other.foodDeleted, _this.foodDeleted) || other.foodDeleted == _this.foodDeleted)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.originalQuantityG, _this.originalQuantityG) || other.originalQuantityG == _this.originalQuantityG)&&(identical(other.addedByClient, _this.addedByClient) || other.addedByClient == _this.addedByClient)&&(identical(other.removed, _this.removed) || other.removed == _this.removed)&&(identical(other.nutrients, _this.nutrients) || other.nutrients == _this.nutrients));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealItemIngredient;
  return Object.hash(runtimeType,_this.id,_this.foodId,_this.foodName,_this.foodOwner,_this.foodDeleted,_this.quantityG,_this.portionCount,_this.originalQuantityG,_this.addedByClient,_this.removed,_this.nutrients);
}

@override
String toString() {
  final _this = this as MealItemIngredient;
  return 'MealItemIngredient(id: ${_this.id}, foodId: ${_this.foodId}, foodName: ${_this.foodName}, foodOwner: ${_this.foodOwner}, foodDeleted: ${_this.foodDeleted}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, originalQuantityG: ${_this.originalQuantityG}, addedByClient: ${_this.addedByClient}, removed: ${_this.removed}, nutrients: ${_this.nutrients})';
}


}

/// @nodoc
abstract mixin class $MealItemIngredientCopyWith<$Res>  {
  factory $MealItemIngredientCopyWith(MealItemIngredient value, $Res Function(MealItemIngredient) _then) = _$MealItemIngredientCopyWithImpl;
@useResult
$Res call({
 String id, String foodId, String foodName, FoodOwner foodOwner, bool foodDeleted, num quantityG, num? portionCount, num? originalQuantityG, bool addedByClient, bool removed, Nutrients nutrients
});


$NutrientsCopyWith<$Res> get nutrients;

}
/// @nodoc
class _$MealItemIngredientCopyWithImpl<$Res>
    implements $MealItemIngredientCopyWith<$Res> {
  _$MealItemIngredientCopyWithImpl(this._self, this._then);

  final MealItemIngredient _self;
  final $Res Function(MealItemIngredient) _then;

/// Create a copy of MealItemIngredient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? foodId = null,Object? foodName = null,Object? foodOwner = null,Object? foodDeleted = null,Object? quantityG = null,Object? portionCount = freezed,Object? originalQuantityG = freezed,Object? addedByClient = null,Object? removed = null,Object? nutrients = null,}) {
  return _then(MealItemIngredient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,foodName: null == foodName ? _self.foodName : foodName // ignore: cast_nullable_to_non_nullable
as String,foodOwner: null == foodOwner ? _self.foodOwner : foodOwner // ignore: cast_nullable_to_non_nullable
as FoodOwner,foodDeleted: null == foodDeleted ? _self.foodDeleted : foodDeleted // ignore: cast_nullable_to_non_nullable
as bool,quantityG: null == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,originalQuantityG: freezed == originalQuantityG ? _self.originalQuantityG : originalQuantityG // ignore: cast_nullable_to_non_nullable
as num?,addedByClient: null == addedByClient ? _self.addedByClient : addedByClient // ignore: cast_nullable_to_non_nullable
as bool,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,nutrients: null == nutrients ? _self.nutrients : nutrients // ignore: cast_nullable_to_non_nullable
as Nutrients,
  ));
}
/// Create a copy of MealItemIngredient
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get nutrients {
  
  return $NutrientsCopyWith<$Res>(_self.nutrients, (value) {
    return _then(_self.copyWith(nutrients: value));
  });
}
}


/// Adds pattern-matching-related methods to [MealItemIngredient].
extension MealItemIngredientPatterns on MealItemIngredient {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealItemIngredient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealItemIngredient() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealItemIngredient value)  $default,){
final _that = this;
switch (_that) {
case _MealItemIngredient():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealItemIngredient value)?  $default,){
final _that = this;
switch (_that) {
case _MealItemIngredient() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String foodId,  String foodName,  FoodOwner foodOwner,  bool foodDeleted,  num quantityG,  num? portionCount,  num? originalQuantityG,  bool addedByClient,  bool removed,  Nutrients nutrients)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealItemIngredient() when $default != null:
return $default(_that.id,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.quantityG,_that.portionCount,_that.originalQuantityG,_that.addedByClient,_that.removed,_that.nutrients);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String foodId,  String foodName,  FoodOwner foodOwner,  bool foodDeleted,  num quantityG,  num? portionCount,  num? originalQuantityG,  bool addedByClient,  bool removed,  Nutrients nutrients)  $default,) {final _that = this;
switch (_that) {
case _MealItemIngredient():
return $default(_that.id,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.quantityG,_that.portionCount,_that.originalQuantityG,_that.addedByClient,_that.removed,_that.nutrients);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String foodId,  String foodName,  FoodOwner foodOwner,  bool foodDeleted,  num quantityG,  num? portionCount,  num? originalQuantityG,  bool addedByClient,  bool removed,  Nutrients nutrients)?  $default,) {final _that = this;
switch (_that) {
case _MealItemIngredient() when $default != null:
return $default(_that.id,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.quantityG,_that.portionCount,_that.originalQuantityG,_that.addedByClient,_that.removed,_that.nutrients);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealItemIngredient implements MealItemIngredient {
  const _MealItemIngredient({required this.id, required this.foodId, required this.foodName, required this.foodOwner, required this.foodDeleted, required this.quantityG, required this.portionCount, required this.originalQuantityG, required this.addedByClient, required this.removed, required this.nutrients});
  factory _MealItemIngredient.fromJson(Map<String, dynamic> json) => _$MealItemIngredientFromJson(json);

@override final  String id;
@override final  String foodId;
/// In the request's language.
@override final  String foodName;
@override final  FoodOwner foodOwner;
@override final  bool foodDeleted;
@override final  num quantityG;
/// Set when the ingredient was entered in portions.
@override final  num? portionCount;
/// The planned grams; null when the client added the ingredient (and always null in templates).
@override final  num? originalQuantityG;
@override final  bool addedByClient;
/// The client removed this planned ingredient; it no longer counts toward the item's values.
@override final  bool removed;
@override final  Nutrients nutrients;

/// Create a copy of MealItemIngredient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealItemIngredientCopyWith<_MealItemIngredient> get copyWith => __$MealItemIngredientCopyWithImpl<_MealItemIngredient>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealItemIngredientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealItemIngredient&&(identical(other.id, id) || other.id == id)&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.foodName, foodName) || other.foodName == foodName)&&(identical(other.foodOwner, foodOwner) || other.foodOwner == foodOwner)&&(identical(other.foodDeleted, foodDeleted) || other.foodDeleted == foodDeleted)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.originalQuantityG, originalQuantityG) || other.originalQuantityG == originalQuantityG)&&(identical(other.addedByClient, addedByClient) || other.addedByClient == addedByClient)&&(identical(other.removed, removed) || other.removed == removed)&&(identical(other.nutrients, nutrients) || other.nutrients == nutrients));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,foodId,foodName,foodOwner,foodDeleted,quantityG,portionCount,originalQuantityG,addedByClient,removed,nutrients);
}

@override
String toString() {
    return 'MealItemIngredient(id: $id, foodId: $foodId, foodName: $foodName, foodOwner: $foodOwner, foodDeleted: $foodDeleted, quantityG: $quantityG, portionCount: $portionCount, originalQuantityG: $originalQuantityG, addedByClient: $addedByClient, removed: $removed, nutrients: $nutrients)';
}


}

/// @nodoc
abstract mixin class _$MealItemIngredientCopyWith<$Res> implements $MealItemIngredientCopyWith<$Res> {
  factory _$MealItemIngredientCopyWith(_MealItemIngredient value, $Res Function(_MealItemIngredient) _then) = __$MealItemIngredientCopyWithImpl;
@override @useResult
$Res call({
 String id, String foodId, String foodName, FoodOwner foodOwner, bool foodDeleted, num quantityG, num? portionCount, num? originalQuantityG, bool addedByClient, bool removed, Nutrients nutrients
});


@override $NutrientsCopyWith<$Res> get nutrients;

}
/// @nodoc
class __$MealItemIngredientCopyWithImpl<$Res>
    implements _$MealItemIngredientCopyWith<$Res> {
  __$MealItemIngredientCopyWithImpl(this._self, this._then);

  final _MealItemIngredient _self;
  final $Res Function(_MealItemIngredient) _then;

/// Create a copy of MealItemIngredient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? foodId = null,Object? foodName = null,Object? foodOwner = null,Object? foodDeleted = null,Object? quantityG = null,Object? portionCount = freezed,Object? originalQuantityG = freezed,Object? addedByClient = null,Object? removed = null,Object? nutrients = null,}) {
  return _then(_MealItemIngredient(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,foodId: null == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String,foodName: null == foodName ? _self.foodName : foodName // ignore: cast_nullable_to_non_nullable
as String,foodOwner: null == foodOwner ? _self.foodOwner : foodOwner // ignore: cast_nullable_to_non_nullable
as FoodOwner,foodDeleted: null == foodDeleted ? _self.foodDeleted : foodDeleted // ignore: cast_nullable_to_non_nullable
as bool,quantityG: null == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,originalQuantityG: freezed == originalQuantityG ? _self.originalQuantityG : originalQuantityG // ignore: cast_nullable_to_non_nullable
as num?,addedByClient: null == addedByClient ? _self.addedByClient : addedByClient // ignore: cast_nullable_to_non_nullable
as bool,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,nutrients: null == nutrients ? _self.nutrients : nutrients // ignore: cast_nullable_to_non_nullable
as Nutrients,
  ));
}

/// Create a copy of MealItemIngredient
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get nutrients {
  
  return $NutrientsCopyWith<$Res>(_self.nutrients, (value) {
    return _then(_self.copyWith(nutrients: value));
  });
}
}

// dart format on
