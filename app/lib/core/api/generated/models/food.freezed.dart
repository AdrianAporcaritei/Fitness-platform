// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'food.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Food {

 String get id; String get name; num get kcal100g; num get protein100g; num get carbs100g; num get fat100g; num? get fibre100g; String? get portionName; num? get portionG; FoodOwner get owner; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of Food
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FoodCopyWith<Food> get copyWith => _$FoodCopyWithImpl<Food>(this as Food, _$identity);

  /// Serializes this Food to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Food;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Food&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kcal100g, _this.kcal100g) || other.kcal100g == _this.kcal100g)&&(identical(other.protein100g, _this.protein100g) || other.protein100g == _this.protein100g)&&(identical(other.carbs100g, _this.carbs100g) || other.carbs100g == _this.carbs100g)&&(identical(other.fat100g, _this.fat100g) || other.fat100g == _this.fat100g)&&(identical(other.fibre100g, _this.fibre100g) || other.fibre100g == _this.fibre100g)&&(identical(other.portionName, _this.portionName) || other.portionName == _this.portionName)&&(identical(other.portionG, _this.portionG) || other.portionG == _this.portionG)&&(identical(other.owner, _this.owner) || other.owner == _this.owner)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Food;
  return Object.hash(runtimeType,_this.id,_this.name,_this.kcal100g,_this.protein100g,_this.carbs100g,_this.fat100g,_this.fibre100g,_this.portionName,_this.portionG,_this.owner,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Food;
  return 'Food(id: ${_this.id}, name: ${_this.name}, kcal100g: ${_this.kcal100g}, protein100g: ${_this.protein100g}, carbs100g: ${_this.carbs100g}, fat100g: ${_this.fat100g}, fibre100g: ${_this.fibre100g}, portionName: ${_this.portionName}, portionG: ${_this.portionG}, owner: ${_this.owner}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $FoodCopyWith<$Res>  {
  factory $FoodCopyWith(Food value, $Res Function(Food) _then) = _$FoodCopyWithImpl;
@useResult
$Res call({
 String id, String name, num kcal100g, num protein100g, num carbs100g, num fat100g, num? fibre100g, String? portionName, num? portionG, FoodOwner owner, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$FoodCopyWithImpl<$Res>
    implements $FoodCopyWith<$Res> {
  _$FoodCopyWithImpl(this._self, this._then);

  final Food _self;
  final $Res Function(Food) _then;

/// Create a copy of Food
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kcal100g = null,Object? protein100g = null,Object? carbs100g = null,Object? fat100g = null,Object? fibre100g = freezed,Object? portionName = freezed,Object? portionG = freezed,Object? owner = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Food(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kcal100g: null == kcal100g ? _self.kcal100g : kcal100g // ignore: cast_nullable_to_non_nullable
as num,protein100g: null == protein100g ? _self.protein100g : protein100g // ignore: cast_nullable_to_non_nullable
as num,carbs100g: null == carbs100g ? _self.carbs100g : carbs100g // ignore: cast_nullable_to_non_nullable
as num,fat100g: null == fat100g ? _self.fat100g : fat100g // ignore: cast_nullable_to_non_nullable
as num,fibre100g: freezed == fibre100g ? _self.fibre100g : fibre100g // ignore: cast_nullable_to_non_nullable
as num?,portionName: freezed == portionName ? _self.portionName : portionName // ignore: cast_nullable_to_non_nullable
as String?,portionG: freezed == portionG ? _self.portionG : portionG // ignore: cast_nullable_to_non_nullable
as num?,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as FoodOwner,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Food].
extension FoodPatterns on Food {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Food value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Food() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Food value)  $default,){
final _that = this;
switch (_that) {
case _Food():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Food value)?  $default,){
final _that = this;
switch (_that) {
case _Food() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  num kcal100g,  num protein100g,  num carbs100g,  num fat100g,  num? fibre100g,  String? portionName,  num? portionG,  FoodOwner owner,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Food() when $default != null:
return $default(_that.id,_that.name,_that.kcal100g,_that.protein100g,_that.carbs100g,_that.fat100g,_that.fibre100g,_that.portionName,_that.portionG,_that.owner,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  num kcal100g,  num protein100g,  num carbs100g,  num fat100g,  num? fibre100g,  String? portionName,  num? portionG,  FoodOwner owner,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Food():
return $default(_that.id,_that.name,_that.kcal100g,_that.protein100g,_that.carbs100g,_that.fat100g,_that.fibre100g,_that.portionName,_that.portionG,_that.owner,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  num kcal100g,  num protein100g,  num carbs100g,  num fat100g,  num? fibre100g,  String? portionName,  num? portionG,  FoodOwner owner,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Food() when $default != null:
return $default(_that.id,_that.name,_that.kcal100g,_that.protein100g,_that.carbs100g,_that.fat100g,_that.fibre100g,_that.portionName,_that.portionG,_that.owner,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Food implements Food {
  const _Food({required this.id, required this.name, required this.kcal100g, required this.protein100g, required this.carbs100g, required this.fat100g, required this.fibre100g, required this.portionName, required this.portionG, required this.owner, required this.createdAt, required this.updatedAt});
  factory _Food.fromJson(Map<String, dynamic> json) => _$FoodFromJson(json);

@override final  String id;
@override final  String name;
@override final  num kcal100g;
@override final  num protein100g;
@override final  num carbs100g;
@override final  num fat100g;
@override final  num? fibre100g;
@override final  String? portionName;
@override final  num? portionG;
@override final  FoodOwner owner;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of Food
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FoodCopyWith<_Food> get copyWith => __$FoodCopyWithImpl<_Food>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FoodToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Food&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kcal100g, kcal100g) || other.kcal100g == kcal100g)&&(identical(other.protein100g, protein100g) || other.protein100g == protein100g)&&(identical(other.carbs100g, carbs100g) || other.carbs100g == carbs100g)&&(identical(other.fat100g, fat100g) || other.fat100g == fat100g)&&(identical(other.fibre100g, fibre100g) || other.fibre100g == fibre100g)&&(identical(other.portionName, portionName) || other.portionName == portionName)&&(identical(other.portionG, portionG) || other.portionG == portionG)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,kcal100g,protein100g,carbs100g,fat100g,fibre100g,portionName,portionG,owner,createdAt,updatedAt);
}

@override
String toString() {
    return 'Food(id: $id, name: $name, kcal100g: $kcal100g, protein100g: $protein100g, carbs100g: $carbs100g, fat100g: $fat100g, fibre100g: $fibre100g, portionName: $portionName, portionG: $portionG, owner: $owner, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$FoodCopyWith<$Res> implements $FoodCopyWith<$Res> {
  factory _$FoodCopyWith(_Food value, $Res Function(_Food) _then) = __$FoodCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, num kcal100g, num protein100g, num carbs100g, num fat100g, num? fibre100g, String? portionName, num? portionG, FoodOwner owner, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$FoodCopyWithImpl<$Res>
    implements _$FoodCopyWith<$Res> {
  __$FoodCopyWithImpl(this._self, this._then);

  final _Food _self;
  final $Res Function(_Food) _then;

/// Create a copy of Food
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kcal100g = null,Object? protein100g = null,Object? carbs100g = null,Object? fat100g = null,Object? fibre100g = freezed,Object? portionName = freezed,Object? portionG = freezed,Object? owner = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Food(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kcal100g: null == kcal100g ? _self.kcal100g : kcal100g // ignore: cast_nullable_to_non_nullable
as num,protein100g: null == protein100g ? _self.protein100g : protein100g // ignore: cast_nullable_to_non_nullable
as num,carbs100g: null == carbs100g ? _self.carbs100g : carbs100g // ignore: cast_nullable_to_non_nullable
as num,fat100g: null == fat100g ? _self.fat100g : fat100g // ignore: cast_nullable_to_non_nullable
as num,fibre100g: freezed == fibre100g ? _self.fibre100g : fibre100g // ignore: cast_nullable_to_non_nullable
as num?,portionName: freezed == portionName ? _self.portionName : portionName // ignore: cast_nullable_to_non_nullable
as String?,portionG: freezed == portionG ? _self.portionG : portionG // ignore: cast_nullable_to_non_nullable
as num?,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as FoodOwner,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
