// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealItem {

 String get id; MealItemKind get kind; String? get foodId;/// In the request's language.
 String? get foodName; FoodOwner? get foodOwner; bool? get foodDeleted;/// The food's current portion.
 String? get portionName;/// The food's current portion.
 num? get portionG; num? get quantityG;/// Set when the item was entered in portions.
 num? get portionCount; String? get recipeId;/// As written.
 String? get recipeTitle; bool? get recipeDeleted; num? get servings;/// The planned grams; null when the client added the item (and always null in templates).
 num? get originalQuantityG;/// The planned portions; null when the client added the item.
 num? get originalPortionCount;/// The planned servings; null when the client added the item.
 num? get originalServings; bool get addedByClient;/// The client removed this planned item; it no longer counts toward the totals.
 bool get removed; Nutrients get nutrients;/// The copied recipe ingredients; empty for a FOOD item.
 List<MealItemIngredient> get ingredients;
/// Create a copy of MealItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealItemCopyWith<MealItem> get copyWith => _$MealItemCopyWithImpl<MealItem>(this as MealItem, _$identity);

  /// Serializes this MealItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.foodName, _this.foodName) || other.foodName == _this.foodName)&&(identical(other.foodOwner, _this.foodOwner) || other.foodOwner == _this.foodOwner)&&(identical(other.foodDeleted, _this.foodDeleted) || other.foodDeleted == _this.foodDeleted)&&(identical(other.portionName, _this.portionName) || other.portionName == _this.portionName)&&(identical(other.portionG, _this.portionG) || other.portionG == _this.portionG)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.recipeId, _this.recipeId) || other.recipeId == _this.recipeId)&&(identical(other.recipeTitle, _this.recipeTitle) || other.recipeTitle == _this.recipeTitle)&&(identical(other.recipeDeleted, _this.recipeDeleted) || other.recipeDeleted == _this.recipeDeleted)&&(identical(other.servings, _this.servings) || other.servings == _this.servings)&&(identical(other.originalQuantityG, _this.originalQuantityG) || other.originalQuantityG == _this.originalQuantityG)&&(identical(other.originalPortionCount, _this.originalPortionCount) || other.originalPortionCount == _this.originalPortionCount)&&(identical(other.originalServings, _this.originalServings) || other.originalServings == _this.originalServings)&&(identical(other.addedByClient, _this.addedByClient) || other.addedByClient == _this.addedByClient)&&(identical(other.removed, _this.removed) || other.removed == _this.removed)&&(identical(other.nutrients, _this.nutrients) || other.nutrients == _this.nutrients)&&const DeepCollectionEquality().equals(other.ingredients, _this.ingredients));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealItem;
  return Object.hashAll([runtimeType,_this.id,_this.kind,_this.foodId,_this.foodName,_this.foodOwner,_this.foodDeleted,_this.portionName,_this.portionG,_this.quantityG,_this.portionCount,_this.recipeId,_this.recipeTitle,_this.recipeDeleted,_this.servings,_this.originalQuantityG,_this.originalPortionCount,_this.originalServings,_this.addedByClient,_this.removed,_this.nutrients,const DeepCollectionEquality().hash(_this.ingredients)]);
}

@override
String toString() {
  final _this = this as MealItem;
  return 'MealItem(id: ${_this.id}, kind: ${_this.kind}, foodId: ${_this.foodId}, foodName: ${_this.foodName}, foodOwner: ${_this.foodOwner}, foodDeleted: ${_this.foodDeleted}, portionName: ${_this.portionName}, portionG: ${_this.portionG}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, recipeId: ${_this.recipeId}, recipeTitle: ${_this.recipeTitle}, recipeDeleted: ${_this.recipeDeleted}, servings: ${_this.servings}, originalQuantityG: ${_this.originalQuantityG}, originalPortionCount: ${_this.originalPortionCount}, originalServings: ${_this.originalServings}, addedByClient: ${_this.addedByClient}, removed: ${_this.removed}, nutrients: ${_this.nutrients}, ingredients: ${_this.ingredients})';
}


}

/// @nodoc
abstract mixin class $MealItemCopyWith<$Res>  {
  factory $MealItemCopyWith(MealItem value, $Res Function(MealItem) _then) = _$MealItemCopyWithImpl;
@useResult
$Res call({
 String id, MealItemKind kind, String? foodId, String? foodName, FoodOwner? foodOwner, bool? foodDeleted, String? portionName, num? portionG, num? quantityG, num? portionCount, String? recipeId, String? recipeTitle, bool? recipeDeleted, num? servings, num? originalQuantityG, num? originalPortionCount, num? originalServings, bool addedByClient, bool removed, Nutrients nutrients, List<MealItemIngredient> ingredients
});


$NutrientsCopyWith<$Res> get nutrients;

}
/// @nodoc
class _$MealItemCopyWithImpl<$Res>
    implements $MealItemCopyWith<$Res> {
  _$MealItemCopyWithImpl(this._self, this._then);

  final MealItem _self;
  final $Res Function(MealItem) _then;

/// Create a copy of MealItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? foodId = freezed,Object? foodName = freezed,Object? foodOwner = freezed,Object? foodDeleted = freezed,Object? portionName = freezed,Object? portionG = freezed,Object? quantityG = freezed,Object? portionCount = freezed,Object? recipeId = freezed,Object? recipeTitle = freezed,Object? recipeDeleted = freezed,Object? servings = freezed,Object? originalQuantityG = freezed,Object? originalPortionCount = freezed,Object? originalServings = freezed,Object? addedByClient = null,Object? removed = null,Object? nutrients = null,Object? ingredients = null,}) {
  return _then(MealItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MealItemKind,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,foodName: freezed == foodName ? _self.foodName : foodName // ignore: cast_nullable_to_non_nullable
as String?,foodOwner: freezed == foodOwner ? _self.foodOwner : foodOwner // ignore: cast_nullable_to_non_nullable
as FoodOwner?,foodDeleted: freezed == foodDeleted ? _self.foodDeleted : foodDeleted // ignore: cast_nullable_to_non_nullable
as bool?,portionName: freezed == portionName ? _self.portionName : portionName // ignore: cast_nullable_to_non_nullable
as String?,portionG: freezed == portionG ? _self.portionG : portionG // ignore: cast_nullable_to_non_nullable
as num?,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,recipeTitle: freezed == recipeTitle ? _self.recipeTitle : recipeTitle // ignore: cast_nullable_to_non_nullable
as String?,recipeDeleted: freezed == recipeDeleted ? _self.recipeDeleted : recipeDeleted // ignore: cast_nullable_to_non_nullable
as bool?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,originalQuantityG: freezed == originalQuantityG ? _self.originalQuantityG : originalQuantityG // ignore: cast_nullable_to_non_nullable
as num?,originalPortionCount: freezed == originalPortionCount ? _self.originalPortionCount : originalPortionCount // ignore: cast_nullable_to_non_nullable
as num?,originalServings: freezed == originalServings ? _self.originalServings : originalServings // ignore: cast_nullable_to_non_nullable
as num?,addedByClient: null == addedByClient ? _self.addedByClient : addedByClient // ignore: cast_nullable_to_non_nullable
as bool,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,nutrients: null == nutrients ? _self.nutrients : nutrients // ignore: cast_nullable_to_non_nullable
as Nutrients,ingredients: null == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<MealItemIngredient>,
  ));
}
/// Create a copy of MealItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get nutrients {
  
  return $NutrientsCopyWith<$Res>(_self.nutrients, (value) {
    return _then(_self.copyWith(nutrients: value));
  });
}
}


/// Adds pattern-matching-related methods to [MealItem].
extension MealItemPatterns on MealItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealItem value)  $default,){
final _that = this;
switch (_that) {
case _MealItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealItem value)?  $default,){
final _that = this;
switch (_that) {
case _MealItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MealItemKind kind,  String? foodId,  String? foodName,  FoodOwner? foodOwner,  bool? foodDeleted,  String? portionName,  num? portionG,  num? quantityG,  num? portionCount,  String? recipeId,  String? recipeTitle,  bool? recipeDeleted,  num? servings,  num? originalQuantityG,  num? originalPortionCount,  num? originalServings,  bool addedByClient,  bool removed,  Nutrients nutrients,  List<MealItemIngredient> ingredients)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealItem() when $default != null:
return $default(_that.id,_that.kind,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.portionName,_that.portionG,_that.quantityG,_that.portionCount,_that.recipeId,_that.recipeTitle,_that.recipeDeleted,_that.servings,_that.originalQuantityG,_that.originalPortionCount,_that.originalServings,_that.addedByClient,_that.removed,_that.nutrients,_that.ingredients);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MealItemKind kind,  String? foodId,  String? foodName,  FoodOwner? foodOwner,  bool? foodDeleted,  String? portionName,  num? portionG,  num? quantityG,  num? portionCount,  String? recipeId,  String? recipeTitle,  bool? recipeDeleted,  num? servings,  num? originalQuantityG,  num? originalPortionCount,  num? originalServings,  bool addedByClient,  bool removed,  Nutrients nutrients,  List<MealItemIngredient> ingredients)  $default,) {final _that = this;
switch (_that) {
case _MealItem():
return $default(_that.id,_that.kind,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.portionName,_that.portionG,_that.quantityG,_that.portionCount,_that.recipeId,_that.recipeTitle,_that.recipeDeleted,_that.servings,_that.originalQuantityG,_that.originalPortionCount,_that.originalServings,_that.addedByClient,_that.removed,_that.nutrients,_that.ingredients);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MealItemKind kind,  String? foodId,  String? foodName,  FoodOwner? foodOwner,  bool? foodDeleted,  String? portionName,  num? portionG,  num? quantityG,  num? portionCount,  String? recipeId,  String? recipeTitle,  bool? recipeDeleted,  num? servings,  num? originalQuantityG,  num? originalPortionCount,  num? originalServings,  bool addedByClient,  bool removed,  Nutrients nutrients,  List<MealItemIngredient> ingredients)?  $default,) {final _that = this;
switch (_that) {
case _MealItem() when $default != null:
return $default(_that.id,_that.kind,_that.foodId,_that.foodName,_that.foodOwner,_that.foodDeleted,_that.portionName,_that.portionG,_that.quantityG,_that.portionCount,_that.recipeId,_that.recipeTitle,_that.recipeDeleted,_that.servings,_that.originalQuantityG,_that.originalPortionCount,_that.originalServings,_that.addedByClient,_that.removed,_that.nutrients,_that.ingredients);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealItem implements MealItem {
  const _MealItem({required this.id, required this.kind, required this.foodId, required this.foodName, required this.foodOwner, required this.foodDeleted, required this.portionName, required this.portionG, required this.quantityG, required this.portionCount, required this.recipeId, required this.recipeTitle, required this.recipeDeleted, required this.servings, required this.originalQuantityG, required this.originalPortionCount, required this.originalServings, required this.addedByClient, required this.removed, required this.nutrients, required  List<MealItemIngredient> ingredients}): _ingredients = ingredients;
  factory _MealItem.fromJson(Map<String, dynamic> json) => _$MealItemFromJson(json);

@override final  String id;
@override final  MealItemKind kind;
@override final  String? foodId;
/// In the request's language.
@override final  String? foodName;
@override final  FoodOwner? foodOwner;
@override final  bool? foodDeleted;
/// The food's current portion.
@override final  String? portionName;
/// The food's current portion.
@override final  num? portionG;
@override final  num? quantityG;
/// Set when the item was entered in portions.
@override final  num? portionCount;
@override final  String? recipeId;
/// As written.
@override final  String? recipeTitle;
@override final  bool? recipeDeleted;
@override final  num? servings;
/// The planned grams; null when the client added the item (and always null in templates).
@override final  num? originalQuantityG;
/// The planned portions; null when the client added the item.
@override final  num? originalPortionCount;
/// The planned servings; null when the client added the item.
@override final  num? originalServings;
@override final  bool addedByClient;
/// The client removed this planned item; it no longer counts toward the totals.
@override final  bool removed;
@override final  Nutrients nutrients;
/// The copied recipe ingredients; empty for a FOOD item.
 final  List<MealItemIngredient> _ingredients;
/// The copied recipe ingredients; empty for a FOOD item.
@override List<MealItemIngredient> get ingredients {
  if (_ingredients is EqualUnmodifiableListView) return _ingredients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ingredients);
}


/// Create a copy of MealItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealItemCopyWith<_MealItem> get copyWith => __$MealItemCopyWithImpl<_MealItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealItem&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.foodName, foodName) || other.foodName == foodName)&&(identical(other.foodOwner, foodOwner) || other.foodOwner == foodOwner)&&(identical(other.foodDeleted, foodDeleted) || other.foodDeleted == foodDeleted)&&(identical(other.portionName, portionName) || other.portionName == portionName)&&(identical(other.portionG, portionG) || other.portionG == portionG)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.recipeId, recipeId) || other.recipeId == recipeId)&&(identical(other.recipeTitle, recipeTitle) || other.recipeTitle == recipeTitle)&&(identical(other.recipeDeleted, recipeDeleted) || other.recipeDeleted == recipeDeleted)&&(identical(other.servings, servings) || other.servings == servings)&&(identical(other.originalQuantityG, originalQuantityG) || other.originalQuantityG == originalQuantityG)&&(identical(other.originalPortionCount, originalPortionCount) || other.originalPortionCount == originalPortionCount)&&(identical(other.originalServings, originalServings) || other.originalServings == originalServings)&&(identical(other.addedByClient, addedByClient) || other.addedByClient == addedByClient)&&(identical(other.removed, removed) || other.removed == removed)&&(identical(other.nutrients, nutrients) || other.nutrients == nutrients)&&const DeepCollectionEquality().equals(other.ingredients, _ingredients));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,kind,foodId,foodName,foodOwner,foodDeleted,portionName,portionG,quantityG,portionCount,recipeId,recipeTitle,recipeDeleted,servings,originalQuantityG,originalPortionCount,originalServings,addedByClient,removed,nutrients,const DeepCollectionEquality().hash(_ingredients)]);
}

@override
String toString() {
    return 'MealItem(id: $id, kind: $kind, foodId: $foodId, foodName: $foodName, foodOwner: $foodOwner, foodDeleted: $foodDeleted, portionName: $portionName, portionG: $portionG, quantityG: $quantityG, portionCount: $portionCount, recipeId: $recipeId, recipeTitle: $recipeTitle, recipeDeleted: $recipeDeleted, servings: $servings, originalQuantityG: $originalQuantityG, originalPortionCount: $originalPortionCount, originalServings: $originalServings, addedByClient: $addedByClient, removed: $removed, nutrients: $nutrients, ingredients: $ingredients)';
}


}

/// @nodoc
abstract mixin class _$MealItemCopyWith<$Res> implements $MealItemCopyWith<$Res> {
  factory _$MealItemCopyWith(_MealItem value, $Res Function(_MealItem) _then) = __$MealItemCopyWithImpl;
@override @useResult
$Res call({
 String id, MealItemKind kind, String? foodId, String? foodName, FoodOwner? foodOwner, bool? foodDeleted, String? portionName, num? portionG, num? quantityG, num? portionCount, String? recipeId, String? recipeTitle, bool? recipeDeleted, num? servings, num? originalQuantityG, num? originalPortionCount, num? originalServings, bool addedByClient, bool removed, Nutrients nutrients, List<MealItemIngredient> ingredients
});


@override $NutrientsCopyWith<$Res> get nutrients;

}
/// @nodoc
class __$MealItemCopyWithImpl<$Res>
    implements _$MealItemCopyWith<$Res> {
  __$MealItemCopyWithImpl(this._self, this._then);

  final _MealItem _self;
  final $Res Function(_MealItem) _then;

/// Create a copy of MealItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? foodId = freezed,Object? foodName = freezed,Object? foodOwner = freezed,Object? foodDeleted = freezed,Object? portionName = freezed,Object? portionG = freezed,Object? quantityG = freezed,Object? portionCount = freezed,Object? recipeId = freezed,Object? recipeTitle = freezed,Object? recipeDeleted = freezed,Object? servings = freezed,Object? originalQuantityG = freezed,Object? originalPortionCount = freezed,Object? originalServings = freezed,Object? addedByClient = null,Object? removed = null,Object? nutrients = null,Object? ingredients = null,}) {
  return _then(_MealItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MealItemKind,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,foodName: freezed == foodName ? _self.foodName : foodName // ignore: cast_nullable_to_non_nullable
as String?,foodOwner: freezed == foodOwner ? _self.foodOwner : foodOwner // ignore: cast_nullable_to_non_nullable
as FoodOwner?,foodDeleted: freezed == foodDeleted ? _self.foodDeleted : foodDeleted // ignore: cast_nullable_to_non_nullable
as bool?,portionName: freezed == portionName ? _self.portionName : portionName // ignore: cast_nullable_to_non_nullable
as String?,portionG: freezed == portionG ? _self.portionG : portionG // ignore: cast_nullable_to_non_nullable
as num?,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,recipeTitle: freezed == recipeTitle ? _self.recipeTitle : recipeTitle // ignore: cast_nullable_to_non_nullable
as String?,recipeDeleted: freezed == recipeDeleted ? _self.recipeDeleted : recipeDeleted // ignore: cast_nullable_to_non_nullable
as bool?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,originalQuantityG: freezed == originalQuantityG ? _self.originalQuantityG : originalQuantityG // ignore: cast_nullable_to_non_nullable
as num?,originalPortionCount: freezed == originalPortionCount ? _self.originalPortionCount : originalPortionCount // ignore: cast_nullable_to_non_nullable
as num?,originalServings: freezed == originalServings ? _self.originalServings : originalServings // ignore: cast_nullable_to_non_nullable
as num?,addedByClient: null == addedByClient ? _self.addedByClient : addedByClient // ignore: cast_nullable_to_non_nullable
as bool,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,nutrients: null == nutrients ? _self.nutrients : nutrients // ignore: cast_nullable_to_non_nullable
as Nutrients,ingredients: null == ingredients ? _self._ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<MealItemIngredient>,
  ));
}

/// Create a copy of MealItem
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
