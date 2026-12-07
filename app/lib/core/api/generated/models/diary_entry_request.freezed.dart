// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_entry_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryEntryRequest {

 MealType get mealType; String? get foodId; String? get recipeId; num? get quantityG; num? get portionCount; num? get servings;
/// Create a copy of DiaryEntryRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryEntryRequestCopyWith<DiaryEntryRequest> get copyWith => _$DiaryEntryRequestCopyWithImpl<DiaryEntryRequest>(this as DiaryEntryRequest, _$identity);

  /// Serializes this DiaryEntryRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryEntryRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryEntryRequest&&(identical(other.mealType, _this.mealType) || other.mealType == _this.mealType)&&(identical(other.foodId, _this.foodId) || other.foodId == _this.foodId)&&(identical(other.recipeId, _this.recipeId) || other.recipeId == _this.recipeId)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.servings, _this.servings) || other.servings == _this.servings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryEntryRequest;
  return Object.hash(runtimeType,_this.mealType,_this.foodId,_this.recipeId,_this.quantityG,_this.portionCount,_this.servings);
}

@override
String toString() {
  final _this = this as DiaryEntryRequest;
  return 'DiaryEntryRequest(mealType: ${_this.mealType}, foodId: ${_this.foodId}, recipeId: ${_this.recipeId}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, servings: ${_this.servings})';
}


}

/// @nodoc
abstract mixin class $DiaryEntryRequestCopyWith<$Res>  {
  factory $DiaryEntryRequestCopyWith(DiaryEntryRequest value, $Res Function(DiaryEntryRequest) _then) = _$DiaryEntryRequestCopyWithImpl;
@useResult
$Res call({
 MealType mealType, String? foodId, String? recipeId, num? quantityG, num? portionCount, num? servings
});




}
/// @nodoc
class _$DiaryEntryRequestCopyWithImpl<$Res>
    implements $DiaryEntryRequestCopyWith<$Res> {
  _$DiaryEntryRequestCopyWithImpl(this._self, this._then);

  final DiaryEntryRequest _self;
  final $Res Function(DiaryEntryRequest) _then;

/// Create a copy of DiaryEntryRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mealType = null,Object? foodId = freezed,Object? recipeId = freezed,Object? quantityG = freezed,Object? portionCount = freezed,Object? servings = freezed,}) {
  return _then(DiaryEntryRequest(
mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [DiaryEntryRequest].
extension DiaryEntryRequestPatterns on DiaryEntryRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryEntryRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryEntryRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryEntryRequest value)  $default,){
final _that = this;
switch (_that) {
case _DiaryEntryRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryEntryRequest value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryEntryRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MealType mealType,  String? foodId,  String? recipeId,  num? quantityG,  num? portionCount,  num? servings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryEntryRequest() when $default != null:
return $default(_that.mealType,_that.foodId,_that.recipeId,_that.quantityG,_that.portionCount,_that.servings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MealType mealType,  String? foodId,  String? recipeId,  num? quantityG,  num? portionCount,  num? servings)  $default,) {final _that = this;
switch (_that) {
case _DiaryEntryRequest():
return $default(_that.mealType,_that.foodId,_that.recipeId,_that.quantityG,_that.portionCount,_that.servings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MealType mealType,  String? foodId,  String? recipeId,  num? quantityG,  num? portionCount,  num? servings)?  $default,) {final _that = this;
switch (_that) {
case _DiaryEntryRequest() when $default != null:
return $default(_that.mealType,_that.foodId,_that.recipeId,_that.quantityG,_that.portionCount,_that.servings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryEntryRequest implements DiaryEntryRequest {
  const _DiaryEntryRequest({required this.mealType, this.foodId, this.recipeId, this.quantityG, this.portionCount, this.servings});
  factory _DiaryEntryRequest.fromJson(Map<String, dynamic> json) => _$DiaryEntryRequestFromJson(json);

@override final  MealType mealType;
@override final  String? foodId;
@override final  String? recipeId;
@override final  num? quantityG;
@override final  num? portionCount;
@override final  num? servings;

/// Create a copy of DiaryEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryEntryRequestCopyWith<_DiaryEntryRequest> get copyWith => __$DiaryEntryRequestCopyWithImpl<_DiaryEntryRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryEntryRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryEntryRequest&&(identical(other.mealType, mealType) || other.mealType == mealType)&&(identical(other.foodId, foodId) || other.foodId == foodId)&&(identical(other.recipeId, recipeId) || other.recipeId == recipeId)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.servings, servings) || other.servings == servings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mealType,foodId,recipeId,quantityG,portionCount,servings);
}

@override
String toString() {
    return 'DiaryEntryRequest(mealType: $mealType, foodId: $foodId, recipeId: $recipeId, quantityG: $quantityG, portionCount: $portionCount, servings: $servings)';
}


}

/// @nodoc
abstract mixin class _$DiaryEntryRequestCopyWith<$Res> implements $DiaryEntryRequestCopyWith<$Res> {
  factory _$DiaryEntryRequestCopyWith(_DiaryEntryRequest value, $Res Function(_DiaryEntryRequest) _then) = __$DiaryEntryRequestCopyWithImpl;
@override @useResult
$Res call({
 MealType mealType, String? foodId, String? recipeId, num? quantityG, num? portionCount, num? servings
});




}
/// @nodoc
class __$DiaryEntryRequestCopyWithImpl<$Res>
    implements _$DiaryEntryRequestCopyWith<$Res> {
  __$DiaryEntryRequestCopyWithImpl(this._self, this._then);

  final _DiaryEntryRequest _self;
  final $Res Function(_DiaryEntryRequest) _then;

/// Create a copy of DiaryEntryRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mealType = null,Object? foodId = freezed,Object? recipeId = freezed,Object? quantityG = freezed,Object? portionCount = freezed,Object? servings = freezed,}) {
  return _then(_DiaryEntryRequest(
mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,foodId: freezed == foodId ? _self.foodId : foodId // ignore: cast_nullable_to_non_nullable
as String?,recipeId: freezed == recipeId ? _self.recipeId : recipeId // ignore: cast_nullable_to_non_nullable
as String?,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
