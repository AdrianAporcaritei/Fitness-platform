// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_item_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealItemRequest {

 MealItemKind get kind; String? get foodId;/// Rounded to 1 decimal.
 num? get quantityG;/// Number of the food's portions; rounded to 2 decimals. The food must have a portion.
 num? get portionCount; String? get recipeId;/// Rounded to 2 decimals.
 num? get servings;
/// Create a copy of MealItemRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealItemRequestCopyWith<MealItemRequest> get copyWith => _$MealItemRequestCopyWithImpl<MealItemRequest>(this as MealItemRequest, _$identity);

  /// Serializes this MealItemRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealItemRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealItemRequest&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.recipeId, _this.recipeId) || other.recipeId == _this.recipeId)&&(identical(other.servings, _this.servings) || other.servings == _this.servings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealItemRequest;
  return Object.hash(runtimeType,_this.kind,_this.foodId,_this.quantityG,_this.portionCount,_this.recipeId,_this.servings);
}

@override
String toString() {
  final _this = this as MealItemRequest;
  return 'MealItemRequest(kind: ${_this.kind}, foodId: ${_this.foodId}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, recipeId: ${_this.recipeId}, servings: ${_this.servings})';
}


}

/// @nodoc
abstract mixin class $MealItemRequestCopyWith<$Res>  {
  factory $MealItemRequestCopyWith(MealItemRequest value, $Res Function(MealItemRequest) _then) = _$MealItemRequestCopyWithImpl;
@useResult
$Res call({
 MealItemKind kind, String? foodId, num? quantityG, num? portionCount, String? recipeId, num? servings
});




}
/// @nodoc
class _$MealItemRequestCopyWithImpl<$Res>
    implements $MealItemRequestCopyWith<$Res> {
  _$MealItemRequestCopyWithImpl(this._self, this._then);

  final MealItemRequest _self;
  final $Res Function(MealItemRequest) _then;

/// Create a copy of MealItemRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? foodId = freezed,Object? quantityG = freezed,Object? portionCount = freezed,Object? recipeId = freezed,Object? servings = freezed,}) {
  return _then(MealItemRequest(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MealItemKind,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealItemRequest].
extension MealItemRequestPatterns on MealItemRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealItemRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealItemRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealItemRequest value)  $default,){
final _that = this;
switch (_that) {
case _MealItemRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealItemRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MealItemRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MealItemKind kind,  String? foodId,  num? quantityG,  num? portionCount,  String? recipeId,  num? servings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealItemRequest() when $default != null:
return $default(_that.kind,_that.foodId,_that.quantityG,_that.portionCount,_that.recipeId,_that.servings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MealItemKind kind,  String? foodId,  num? quantityG,  num? portionCount,  String? recipeId,  num? servings)  $default,) {final _that = this;
switch (_that) {
case _MealItemRequest():
return $default(_that.kind,_that.foodId,_that.quantityG,_that.portionCount,_that.recipeId,_that.servings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MealItemKind kind,  String? foodId,  num? quantityG,  num? portionCount,  String? recipeId,  num? servings)?  $default,) {final _that = this;
switch (_that) {
case _MealItemRequest() when $default != null:
return $default(_that.kind,_that.foodId,_that.quantityG,_that.portionCount,_that.recipeId,_that.servings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealItemRequest implements MealItemRequest {
  const _MealItemRequest({required this.kind, this.foodId, this.quantityG, this.portionCount, this.recipeId, this.servings});
  factory _MealItemRequest.fromJson(Map<String, dynamic> json) => _$MealItemRequestFromJson(json);

@override final  MealItemKind kind;
@override final  String? foodId;
/// Rounded to 1 decimal.
@override final  num? quantityG;
/// Number of the food's portions; rounded to 2 decimals. The food must have a portion.
@override final  num? portionCount;
@override final  String? recipeId;
/// Rounded to 2 decimals.
@override final  num? servings;

/// Create a copy of MealItemRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealItemRequestCopyWith<_MealItemRequest> get copyWith => __$MealItemRequestCopyWithImpl<_MealItemRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealItemRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealItemRequest&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.recipeId, recipeId) || other.recipeId == recipeId)&&(identical(other.servings, servings) || other.servings == servings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,foodId,quantityG,portionCount,recipeId,servings);
}

@override
String toString() {
    return 'MealItemRequest(kind: $kind, foodId: $foodId, quantityG: $quantityG, portionCount: $portionCount, recipeId: $recipeId, servings: $servings)';
}


}

/// @nodoc
abstract mixin class _$MealItemRequestCopyWith<$Res> implements $MealItemRequestCopyWith<$Res> {
  factory _$MealItemRequestCopyWith(_MealItemRequest value, $Res Function(_MealItemRequest) _then) = __$MealItemRequestCopyWithImpl;
@override @useResult
$Res call({
 MealItemKind kind, String? foodId, num? quantityG, num? portionCount, String? recipeId, num? servings
});




}
/// @nodoc
class __$MealItemRequestCopyWithImpl<$Res>
    implements _$MealItemRequestCopyWith<$Res> {
  __$MealItemRequestCopyWithImpl(this._self, this._then);

  final _MealItemRequest _self;
  final $Res Function(_MealItemRequest) _then;

/// Create a copy of MealItemRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? foodId = freezed,Object? quantityG = freezed,Object? portionCount = freezed,Object? recipeId = freezed,Object? servings = freezed,}) {
  return _then(_MealItemRequest(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MealItemKind,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
