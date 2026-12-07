// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryEntry {

 String get id; MealType get mealType; MealItemKind get kind;/// Informative link; null for a recipe entry or after the food was deleted.
 String? get foodId;/// Informative link; null for a food entry or after the recipe was deleted.
 String? get recipeId;/// Name snapshot in the client's language at logging time.
 String get name;/// Grams (FOOD only).
 num? get quantityG;/// Portions (FOOD only, when entered as portions).
 num? get portionCount;/// Servings (RECIPE only).
 num? get servings; Nutrients get nutrients;/// False when the source is gone or no longer allowed, so the amount cannot change.
 bool get editable; DateTime get loggedAt;
/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryEntryCopyWith<DiaryEntry> get copyWith => _$DiaryEntryCopyWithImpl<DiaryEntry>(this as DiaryEntry, _$identity);

  /// Serializes this DiaryEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.mealType, _this.mealType) || other.mealType == _this.mealType)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.recipeId, _this.recipeId) || other.recipeId == _this.recipeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.servings, _this.servings) || other.servings == _this.servings)&&(identical(other.nutrients, _this.nutrients) || other.nutrients == _this.nutrients)&&(identical(other.editable, _this.editable) || other.editable == _this.editable)&&(identical(other.loggedAt, _this.loggedAt) || other.loggedAt == _this.loggedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryEntry;
  return Object.hash(runtimeType,_this.id,_this.mealType,_this.kind,_this.foodId,_this.recipeId,_this.name,_this.quantityG,_this.portionCount,_this.servings,_this.nutrients,_this.editable,_this.loggedAt);
}

@override
String toString() {
  final _this = this as DiaryEntry;
  return 'DiaryEntry(id: ${_this.id}, mealType: ${_this.mealType}, kind: ${_this.kind}, foodId: ${_this.foodId}, recipeId: ${_this.recipeId}, name: ${_this.name}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, servings: ${_this.servings}, nutrients: ${_this.nutrients}, editable: ${_this.editable}, loggedAt: ${_this.loggedAt})';
}


}

/// @nodoc
abstract mixin class $DiaryEntryCopyWith<$Res>  {
  factory $DiaryEntryCopyWith(DiaryEntry value, $Res Function(DiaryEntry) _then) = _$DiaryEntryCopyWithImpl;
@useResult
$Res call({
 String id, MealType mealType, MealItemKind kind, String? foodId, String? recipeId, String name, num? quantityG, num? portionCount, num? servings, Nutrients nutrients, bool editable, DateTime loggedAt
});


$NutrientsCopyWith<$Res> get nutrients;

}
/// @nodoc
class _$DiaryEntryCopyWithImpl<$Res>
    implements $DiaryEntryCopyWith<$Res> {
  _$DiaryEntryCopyWithImpl(this._self, this._then);

  final DiaryEntry _self;
  final $Res Function(DiaryEntry) _then;

/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? mealType = null,Object? kind = null,Object? foodId = freezed,Object? recipeId = freezed,Object? name = null,Object? quantityG = freezed,Object? portionCount = freezed,Object? servings = freezed,Object? nutrients = null,Object? editable = null,Object? loggedAt = null,}) {
  return _then(DiaryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MealItemKind,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,nutrients: null == nutrients ? _self.nutrients : nutrients // ignore: cast_nullable_to_non_nullable
as Nutrients,editable: null == editable ? _self.editable : editable // ignore: cast_nullable_to_non_nullable
as bool,loggedAt: null == loggedAt ? _self.loggedAt : loggedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get nutrients {
  
  return $NutrientsCopyWith<$Res>(_self.nutrients, (value) {
    return _then(_self.copyWith(nutrients: value));
  });
}
}


/// Adds pattern-matching-related methods to [DiaryEntry].
extension DiaryEntryPatterns on DiaryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryEntry value)  $default,){
final _that = this;
switch (_that) {
case _DiaryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MealType mealType,  MealItemKind kind,  String? foodId,  String? recipeId,  String name,  num? quantityG,  num? portionCount,  num? servings,  Nutrients nutrients,  bool editable,  DateTime loggedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryEntry() when $default != null:
return $default(_that.id,_that.mealType,_that.kind,_that.foodId,_that.recipeId,_that.name,_that.quantityG,_that.portionCount,_that.servings,_that.nutrients,_that.editable,_that.loggedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MealType mealType,  MealItemKind kind,  String? foodId,  String? recipeId,  String name,  num? quantityG,  num? portionCount,  num? servings,  Nutrients nutrients,  bool editable,  DateTime loggedAt)  $default,) {final _that = this;
switch (_that) {
case _DiaryEntry():
return $default(_that.id,_that.mealType,_that.kind,_that.foodId,_that.recipeId,_that.name,_that.quantityG,_that.portionCount,_that.servings,_that.nutrients,_that.editable,_that.loggedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MealType mealType,  MealItemKind kind,  String? foodId,  String? recipeId,  String name,  num? quantityG,  num? portionCount,  num? servings,  Nutrients nutrients,  bool editable,  DateTime loggedAt)?  $default,) {final _that = this;
switch (_that) {
case _DiaryEntry() when $default != null:
return $default(_that.id,_that.mealType,_that.kind,_that.foodId,_that.recipeId,_that.name,_that.quantityG,_that.portionCount,_that.servings,_that.nutrients,_that.editable,_that.loggedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryEntry implements DiaryEntry {
  const _DiaryEntry({required this.id, required this.mealType, required this.kind, required this.foodId, required this.recipeId, required this.name, required this.quantityG, required this.portionCount, required this.servings, required this.nutrients, required this.editable, required this.loggedAt});
  factory _DiaryEntry.fromJson(Map<String, dynamic> json) => _$DiaryEntryFromJson(json);

@override final  String id;
@override final  MealType mealType;
@override final  MealItemKind kind;
/// Informative link; null for a recipe entry or after the food was deleted.
@override final  String? foodId;
/// Informative link; null for a food entry or after the recipe was deleted.
@override final  String? recipeId;
/// Name snapshot in the client's language at logging time.
@override final  String name;
/// Grams (FOOD only).
@override final  num? quantityG;
/// Portions (FOOD only, when entered as portions).
@override final  num? portionCount;
/// Servings (RECIPE only).
@override final  num? servings;
@override final  Nutrients nutrients;
/// False when the source is gone or no longer allowed, so the amount cannot change.
@override final  bool editable;
@override final  DateTime loggedAt;

/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryEntryCopyWith<_DiaryEntry> get copyWith => __$DiaryEntryCopyWithImpl<_DiaryEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.mealType, mealType) || other.mealType == mealType)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.recipeId, recipeId) || other.recipeId == recipeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.servings, servings) || other.servings == servings)&&(identical(other.nutrients, nutrients) || other.nutrients == nutrients)&&(identical(other.editable, editable) || other.editable == editable)&&(identical(other.loggedAt, loggedAt) || other.loggedAt == loggedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,mealType,kind,foodId,recipeId,name,quantityG,portionCount,servings,nutrients,editable,loggedAt);
}

@override
String toString() {
    return 'DiaryEntry(id: $id, mealType: $mealType, kind: $kind, foodId: $foodId, recipeId: $recipeId, name: $name, quantityG: $quantityG, portionCount: $portionCount, servings: $servings, nutrients: $nutrients, editable: $editable, loggedAt: $loggedAt)';
}


}

/// @nodoc
abstract mixin class _$DiaryEntryCopyWith<$Res> implements $DiaryEntryCopyWith<$Res> {
  factory _$DiaryEntryCopyWith(_DiaryEntry value, $Res Function(_DiaryEntry) _then) = __$DiaryEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, MealType mealType, MealItemKind kind, String? foodId, String? recipeId, String name, num? quantityG, num? portionCount, num? servings, Nutrients nutrients, bool editable, DateTime loggedAt
});


@override $NutrientsCopyWith<$Res> get nutrients;

}
/// @nodoc
class __$DiaryEntryCopyWithImpl<$Res>
    implements _$DiaryEntryCopyWith<$Res> {
  __$DiaryEntryCopyWithImpl(this._self, this._then);

  final _DiaryEntry _self;
  final $Res Function(_DiaryEntry) _then;

/// Create a copy of DiaryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? mealType = null,Object? kind = null,Object? foodId = freezed,Object? recipeId = freezed,Object? name = null,Object? quantityG = freezed,Object? portionCount = freezed,Object? servings = freezed,Object? nutrients = null,Object? editable = null,Object? loggedAt = null,}) {
  return _then(_DiaryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MealItemKind,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,nutrients: null == nutrients ? _self.nutrients : nutrients // ignore: cast_nullable_to_non_nullable
as Nutrients,editable: null == editable ? _self.editable : editable // ignore: cast_nullable_to_non_nullable
as bool,loggedAt: null == loggedAt ? _self.loggedAt : loggedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of DiaryEntry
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
