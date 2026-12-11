// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overview_meal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OverviewMeal {

/// The plan meal's name; null on a day without a plan (the app shows the meal-type label).
 String? get name; MealType get mealType;/// Names of the first 3 foods (non-removed items).
 List<String> get foods;/// Foods beyond the first 3.
 int get moreFoods; num get kcal;/// The meal is ticked; always true on a day without a plan.
 bool get eaten;
/// Create a copy of OverviewMeal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverviewMealCopyWith<OverviewMeal> get copyWith => _$OverviewMealCopyWithImpl<OverviewMeal>(this as OverviewMeal, _$identity);

  /// Serializes this OverviewMeal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverviewMeal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverviewMeal&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.mealType, _this.mealType) || other.mealType == _this.mealType)&&const DeepCollectionEquality().equals(other.foods, _this.foods)&&(identical(other.moreFoods, _this.moreFoods) || other.moreFoods == _this.moreFoods)&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.eaten, _this.eaten) || other.eaten == _this.eaten));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverviewMeal;
  return Object.hash(runtimeType,_this.name,_this.mealType,const DeepCollectionEquality().hash(_this.foods),_this.moreFoods,_this.kcal,_this.eaten);
}

@override
String toString() {
  final _this = this as OverviewMeal;
  return 'OverviewMeal(name: ${_this.name}, mealType: ${_this.mealType}, foods: ${_this.foods}, moreFoods: ${_this.moreFoods}, kcal: ${_this.kcal}, eaten: ${_this.eaten})';
}


}

/// @nodoc
abstract mixin class $OverviewMealCopyWith<$Res>  {
  factory $OverviewMealCopyWith(OverviewMeal value, $Res Function(OverviewMeal) _then) = _$OverviewMealCopyWithImpl;
@useResult
$Res call({
 String? name, MealType mealType, List<String> foods, int moreFoods, num kcal, bool eaten
});




}
/// @nodoc
class _$OverviewMealCopyWithImpl<$Res>
    implements $OverviewMealCopyWith<$Res> {
  _$OverviewMealCopyWithImpl(this._self, this._then);

  final OverviewMeal _self;
  final $Res Function(OverviewMeal) _then;

/// Create a copy of OverviewMeal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? mealType = null,Object? foods = null,Object? moreFoods = null,Object? kcal = null,Object? eaten = null,}) {
  return _then(OverviewMeal(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,foods: null == foods ? _self.foods : foods // ignore: cast_nullable_to_non_nullable
as List<String>,moreFoods: null == moreFoods ? _self.moreFoods : moreFoods // ignore: cast_nullable_to_non_nullable
as int,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as num,eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OverviewMeal].
extension OverviewMealPatterns on OverviewMeal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverviewMeal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverviewMeal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverviewMeal value)  $default,){
final _that = this;
switch (_that) {
case _OverviewMeal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverviewMeal value)?  $default,){
final _that = this;
switch (_that) {
case _OverviewMeal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  MealType mealType,  List<String> foods,  int moreFoods,  num kcal,  bool eaten)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverviewMeal() when $default != null:
return $default(_that.name,_that.mealType,_that.foods,_that.moreFoods,_that.kcal,_that.eaten);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  MealType mealType,  List<String> foods,  int moreFoods,  num kcal,  bool eaten)  $default,) {final _that = this;
switch (_that) {
case _OverviewMeal():
return $default(_that.name,_that.mealType,_that.foods,_that.moreFoods,_that.kcal,_that.eaten);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  MealType mealType,  List<String> foods,  int moreFoods,  num kcal,  bool eaten)?  $default,) {final _that = this;
switch (_that) {
case _OverviewMeal() when $default != null:
return $default(_that.name,_that.mealType,_that.foods,_that.moreFoods,_that.kcal,_that.eaten);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverviewMeal implements OverviewMeal {
  const _OverviewMeal({required this.name, required this.mealType, required  List<String> foods, required this.moreFoods, required this.kcal, required this.eaten}): _foods = foods;
  factory _OverviewMeal.fromJson(Map<String, dynamic> json) => _$OverviewMealFromJson(json);

/// The plan meal's name; null on a day without a plan (the app shows the meal-type label).
@override final  String? name;
@override final  MealType mealType;
/// Names of the first 3 foods (non-removed items).
 final  List<String> _foods;
/// Names of the first 3 foods (non-removed items).
@override List<String> get foods {
  if (_foods is EqualUnmodifiableListView) return _foods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_foods);
}

/// Foods beyond the first 3.
@override final  int moreFoods;
@override final  num kcal;
/// The meal is ticked; always true on a day without a plan.
@override final  bool eaten;

/// Create a copy of OverviewMeal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverviewMealCopyWith<_OverviewMeal> get copyWith => __$OverviewMealCopyWithImpl<_OverviewMeal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverviewMealToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverviewMeal&&(identical(other.name, name) || other.name == name)&&(identical(other.mealType, mealType) || other.mealType == mealType)&&const DeepCollectionEquality().equals(other.foods, _foods)&&(identical(other.moreFoods, moreFoods) || other.moreFoods == moreFoods)&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.eaten, eaten) || other.eaten == eaten));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,mealType,const DeepCollectionEquality().hash(_foods),moreFoods,kcal,eaten);
}

@override
String toString() {
    return 'OverviewMeal(name: $name, mealType: $mealType, foods: $foods, moreFoods: $moreFoods, kcal: $kcal, eaten: $eaten)';
}


}

/// @nodoc
abstract mixin class _$OverviewMealCopyWith<$Res> implements $OverviewMealCopyWith<$Res> {
  factory _$OverviewMealCopyWith(_OverviewMeal value, $Res Function(_OverviewMeal) _then) = __$OverviewMealCopyWithImpl;
@override @useResult
$Res call({
 String? name, MealType mealType, List<String> foods, int moreFoods, num kcal, bool eaten
});




}
/// @nodoc
class __$OverviewMealCopyWithImpl<$Res>
    implements _$OverviewMealCopyWith<$Res> {
  __$OverviewMealCopyWithImpl(this._self, this._then);

  final _OverviewMeal _self;
  final $Res Function(_OverviewMeal) _then;

/// Create a copy of OverviewMeal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? mealType = null,Object? foods = null,Object? moreFoods = null,Object? kcal = null,Object? eaten = null,}) {
  return _then(_OverviewMeal(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,foods: null == foods ? _self._foods : foods // ignore: cast_nullable_to_non_nullable
as List<String>,moreFoods: null == moreFoods ? _self.moreFoods : moreFoods // ignore: cast_nullable_to_non_nullable
as int,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as num,eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
