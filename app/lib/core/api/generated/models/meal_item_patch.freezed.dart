// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_item_patch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealItemPatch {

/// Rounded to 1 decimal.
 num? get quantityG;/// Rounded to 2 decimals. The food must have a portion.
 num? get portionCount;/// Rounded to 2 decimals.
 num? get servings; bool? get removed;
/// Create a copy of MealItemPatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealItemPatchCopyWith<MealItemPatch> get copyWith => _$MealItemPatchCopyWithImpl<MealItemPatch>(this as MealItemPatch, _$identity);

  /// Serializes this MealItemPatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealItemPatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealItemPatch&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.servings, _this.servings) || other.servings == _this.servings)&&(identical(other.removed, _this.removed) || other.removed == _this.removed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealItemPatch;
  return Object.hash(runtimeType,_this.quantityG,_this.portionCount,_this.servings,_this.removed);
}

@override
String toString() {
  final _this = this as MealItemPatch;
  return 'MealItemPatch(quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, servings: ${_this.servings}, removed: ${_this.removed})';
}


}

/// @nodoc
abstract mixin class $MealItemPatchCopyWith<$Res>  {
  factory $MealItemPatchCopyWith(MealItemPatch value, $Res Function(MealItemPatch) _then) = _$MealItemPatchCopyWithImpl;
@useResult
$Res call({
 num? quantityG, num? portionCount, num? servings, bool? removed
});




}
/// @nodoc
class _$MealItemPatchCopyWithImpl<$Res>
    implements $MealItemPatchCopyWith<$Res> {
  _$MealItemPatchCopyWithImpl(this._self, this._then);

  final MealItemPatch _self;
  final $Res Function(MealItemPatch) _then;

/// Create a copy of MealItemPatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quantityG = freezed,Object? portionCount = freezed,Object? servings = freezed,Object? removed = freezed,}) {
  return _then(MealItemPatch(
quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealItemPatch].
extension MealItemPatchPatterns on MealItemPatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealItemPatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealItemPatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealItemPatch value)  $default,){
final _that = this;
switch (_that) {
case _MealItemPatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealItemPatch value)?  $default,){
final _that = this;
switch (_that) {
case _MealItemPatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num? quantityG,  num? portionCount,  num? servings,  bool? removed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealItemPatch() when $default != null:
return $default(_that.quantityG,_that.portionCount,_that.servings,_that.removed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num? quantityG,  num? portionCount,  num? servings,  bool? removed)  $default,) {final _that = this;
switch (_that) {
case _MealItemPatch():
return $default(_that.quantityG,_that.portionCount,_that.servings,_that.removed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num? quantityG,  num? portionCount,  num? servings,  bool? removed)?  $default,) {final _that = this;
switch (_that) {
case _MealItemPatch() when $default != null:
return $default(_that.quantityG,_that.portionCount,_that.servings,_that.removed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealItemPatch implements MealItemPatch {
  const _MealItemPatch({this.quantityG, this.portionCount, this.servings, this.removed});
  factory _MealItemPatch.fromJson(Map<String, dynamic> json) => _$MealItemPatchFromJson(json);

/// Rounded to 1 decimal.
@override final  num? quantityG;
/// Rounded to 2 decimals. The food must have a portion.
@override final  num? portionCount;
/// Rounded to 2 decimals.
@override final  num? servings;
@override final  bool? removed;

/// Create a copy of MealItemPatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealItemPatchCopyWith<_MealItemPatch> get copyWith => __$MealItemPatchCopyWithImpl<_MealItemPatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealItemPatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealItemPatch&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.servings, servings) || other.servings == servings)&&(identical(other.removed, removed) || other.removed == removed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,quantityG,portionCount,servings,removed);
}

@override
String toString() {
    return 'MealItemPatch(quantityG: $quantityG, portionCount: $portionCount, servings: $servings, removed: $removed)';
}


}

/// @nodoc
abstract mixin class _$MealItemPatchCopyWith<$Res> implements $MealItemPatchCopyWith<$Res> {
  factory _$MealItemPatchCopyWith(_MealItemPatch value, $Res Function(_MealItemPatch) _then) = __$MealItemPatchCopyWithImpl;
@override @useResult
$Res call({
 num? quantityG, num? portionCount, num? servings, bool? removed
});




}
/// @nodoc
class __$MealItemPatchCopyWithImpl<$Res>
    implements _$MealItemPatchCopyWith<$Res> {
  __$MealItemPatchCopyWithImpl(this._self, this._then);

  final _MealItemPatch _self;
  final $Res Function(_MealItemPatch) _then;

/// Create a copy of MealItemPatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quantityG = freezed,Object? portionCount = freezed,Object? servings = freezed,Object? removed = freezed,}) {
  return _then(_MealItemPatch(
quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,removed: freezed == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
