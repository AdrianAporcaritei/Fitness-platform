// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_item_ingredient_patch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealItemIngredientPatch {

/// Rounded to 1 decimal.
 num? get quantityG;/// Rounded to 2 decimals. The food must have a portion.
 num? get portionCount; bool? get removed;
/// Create a copy of MealItemIngredientPatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealItemIngredientPatchCopyWith<MealItemIngredientPatch> get copyWith => _$MealItemIngredientPatchCopyWithImpl<MealItemIngredientPatch>(this as MealItemIngredientPatch, _$identity);

  /// Serializes this MealItemIngredientPatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealItemIngredientPatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealItemIngredientPatch&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.removed, _this.removed) || other.removed == _this.removed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealItemIngredientPatch;
  return Object.hash(runtimeType,_this.quantityG,_this.portionCount,_this.removed);
}

@override
String toString() {
  final _this = this as MealItemIngredientPatch;
  return 'MealItemIngredientPatch(quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, removed: ${_this.removed})';
}


}

/// @nodoc
abstract mixin class $MealItemIngredientPatchCopyWith<$Res>  {
  factory $MealItemIngredientPatchCopyWith(MealItemIngredientPatch value, $Res Function(MealItemIngredientPatch) _then) = _$MealItemIngredientPatchCopyWithImpl;
@useResult
$Res call({
 num? quantityG, num? portionCount, bool? removed
});




}
/// @nodoc
class _$MealItemIngredientPatchCopyWithImpl<$Res>
    implements $MealItemIngredientPatchCopyWith<$Res> {
  _$MealItemIngredientPatchCopyWithImpl(this._self, this._then);

  final MealItemIngredientPatch _self;
  final $Res Function(MealItemIngredientPatch) _then;

/// Create a copy of MealItemIngredientPatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quantityG = freezed,Object? portionCount = freezed,Object? removed = freezed,}) {
  return _then(MealItemIngredientPatch(
quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealItemIngredientPatch].
extension MealItemIngredientPatchPatterns on MealItemIngredientPatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealItemIngredientPatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealItemIngredientPatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealItemIngredientPatch value)  $default,){
final _that = this;
switch (_that) {
case _MealItemIngredientPatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealItemIngredientPatch value)?  $default,){
final _that = this;
switch (_that) {
case _MealItemIngredientPatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num? quantityG,  num? portionCount,  bool? removed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealItemIngredientPatch() when $default != null:
return $default(_that.quantityG,_that.portionCount,_that.removed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num? quantityG,  num? portionCount,  bool? removed)  $default,) {final _that = this;
switch (_that) {
case _MealItemIngredientPatch():
return $default(_that.quantityG,_that.portionCount,_that.removed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num? quantityG,  num? portionCount,  bool? removed)?  $default,) {final _that = this;
switch (_that) {
case _MealItemIngredientPatch() when $default != null:
return $default(_that.quantityG,_that.portionCount,_that.removed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealItemIngredientPatch implements MealItemIngredientPatch {
  const _MealItemIngredientPatch({this.quantityG, this.portionCount, this.removed});
  factory _MealItemIngredientPatch.fromJson(Map<String, dynamic> json) => _$MealItemIngredientPatchFromJson(json);

/// Rounded to 1 decimal.
@override final  num? quantityG;
/// Rounded to 2 decimals. The food must have a portion.
@override final  num? portionCount;
@override final  bool? removed;

/// Create a copy of MealItemIngredientPatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealItemIngredientPatchCopyWith<_MealItemIngredientPatch> get copyWith => __$MealItemIngredientPatchCopyWithImpl<_MealItemIngredientPatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealItemIngredientPatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealItemIngredientPatch&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.removed, removed) || other.removed == removed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,quantityG,portionCount,removed);
}

@override
String toString() {
    return 'MealItemIngredientPatch(quantityG: $quantityG, portionCount: $portionCount, removed: $removed)';
}


}

/// @nodoc
abstract mixin class _$MealItemIngredientPatchCopyWith<$Res> implements $MealItemIngredientPatchCopyWith<$Res> {
  factory _$MealItemIngredientPatchCopyWith(_MealItemIngredientPatch value, $Res Function(_MealItemIngredientPatch) _then) = __$MealItemIngredientPatchCopyWithImpl;
@override @useResult
$Res call({
 num? quantityG, num? portionCount, bool? removed
});




}
/// @nodoc
class __$MealItemIngredientPatchCopyWithImpl<$Res>
    implements _$MealItemIngredientPatchCopyWith<$Res> {
  __$MealItemIngredientPatchCopyWithImpl(this._self, this._then);

  final _MealItemIngredientPatch _self;
  final $Res Function(_MealItemIngredientPatch) _then;

/// Create a copy of MealItemIngredientPatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quantityG = freezed,Object? portionCount = freezed,Object? removed = freezed,}) {
  return _then(_MealItemIngredientPatch(
quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
