// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_entry_patch_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryEntryPatchRequest {

 MealType? get mealType; num? get quantityG; num? get portionCount; num? get servings;
/// Create a copy of DiaryEntryPatchRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryEntryPatchRequestCopyWith<DiaryEntryPatchRequest> get copyWith => _$DiaryEntryPatchRequestCopyWithImpl<DiaryEntryPatchRequest>(this as DiaryEntryPatchRequest, _$identity);

  /// Serializes this DiaryEntryPatchRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryEntryPatchRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryEntryPatchRequest&&(identical(other.mealType, _this.mealType) || other.mealType == _this.mealType)&&(identical(other.quantityG, _this.quantityG) || other.quantityG == _this.quantityG)&&(identical(other.portionCount, _this.portionCount) || other.portionCount == _this.portionCount)&&(identical(other.servings, _this.servings) || other.servings == _this.servings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryEntryPatchRequest;
  return Object.hash(runtimeType,_this.mealType,_this.quantityG,_this.portionCount,_this.servings);
}

@override
String toString() {
  final _this = this as DiaryEntryPatchRequest;
  return 'DiaryEntryPatchRequest(mealType: ${_this.mealType}, quantityG: ${_this.quantityG}, portionCount: ${_this.portionCount}, servings: ${_this.servings})';
}


}

/// @nodoc
abstract mixin class $DiaryEntryPatchRequestCopyWith<$Res>  {
  factory $DiaryEntryPatchRequestCopyWith(DiaryEntryPatchRequest value, $Res Function(DiaryEntryPatchRequest) _then) = _$DiaryEntryPatchRequestCopyWithImpl;
@useResult
$Res call({
 MealType? mealType, num? quantityG, num? portionCount, num? servings
});




}
/// @nodoc
class _$DiaryEntryPatchRequestCopyWithImpl<$Res>
    implements $DiaryEntryPatchRequestCopyWith<$Res> {
  _$DiaryEntryPatchRequestCopyWithImpl(this._self, this._then);

  final DiaryEntryPatchRequest _self;
  final $Res Function(DiaryEntryPatchRequest) _then;

/// Create a copy of DiaryEntryPatchRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mealType = freezed,Object? quantityG = freezed,Object? portionCount = freezed,Object? servings = freezed,}) {
  return _then(DiaryEntryPatchRequest(
mealType: freezed == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType?,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [DiaryEntryPatchRequest].
extension DiaryEntryPatchRequestPatterns on DiaryEntryPatchRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryEntryPatchRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryEntryPatchRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryEntryPatchRequest value)  $default,){
final _that = this;
switch (_that) {
case _DiaryEntryPatchRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryEntryPatchRequest value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryEntryPatchRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MealType? mealType,  num? quantityG,  num? portionCount,  num? servings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryEntryPatchRequest() when $default != null:
return $default(_that.mealType,_that.quantityG,_that.portionCount,_that.servings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MealType? mealType,  num? quantityG,  num? portionCount,  num? servings)  $default,) {final _that = this;
switch (_that) {
case _DiaryEntryPatchRequest():
return $default(_that.mealType,_that.quantityG,_that.portionCount,_that.servings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MealType? mealType,  num? quantityG,  num? portionCount,  num? servings)?  $default,) {final _that = this;
switch (_that) {
case _DiaryEntryPatchRequest() when $default != null:
return $default(_that.mealType,_that.quantityG,_that.portionCount,_that.servings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryEntryPatchRequest implements DiaryEntryPatchRequest {
  const _DiaryEntryPatchRequest({this.mealType, this.quantityG, this.portionCount, this.servings});
  factory _DiaryEntryPatchRequest.fromJson(Map<String, dynamic> json) => _$DiaryEntryPatchRequestFromJson(json);

@override final  MealType? mealType;
@override final  num? quantityG;
@override final  num? portionCount;
@override final  num? servings;

/// Create a copy of DiaryEntryPatchRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryEntryPatchRequestCopyWith<_DiaryEntryPatchRequest> get copyWith => __$DiaryEntryPatchRequestCopyWithImpl<_DiaryEntryPatchRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryEntryPatchRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryEntryPatchRequest&&(identical(other.mealType, mealType) || other.mealType == mealType)&&(identical(other.quantityG, quantityG) || other.quantityG == quantityG)&&(identical(other.portionCount, portionCount) || other.portionCount == portionCount)&&(identical(other.servings, servings) || other.servings == servings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mealType,quantityG,portionCount,servings);
}

@override
String toString() {
    return 'DiaryEntryPatchRequest(mealType: $mealType, quantityG: $quantityG, portionCount: $portionCount, servings: $servings)';
}


}

/// @nodoc
abstract mixin class _$DiaryEntryPatchRequestCopyWith<$Res> implements $DiaryEntryPatchRequestCopyWith<$Res> {
  factory _$DiaryEntryPatchRequestCopyWith(_DiaryEntryPatchRequest value, $Res Function(_DiaryEntryPatchRequest) _then) = __$DiaryEntryPatchRequestCopyWithImpl;
@override @useResult
$Res call({
 MealType? mealType, num? quantityG, num? portionCount, num? servings
});




}
/// @nodoc
class __$DiaryEntryPatchRequestCopyWithImpl<$Res>
    implements _$DiaryEntryPatchRequestCopyWith<$Res> {
  __$DiaryEntryPatchRequestCopyWithImpl(this._self, this._then);

  final _DiaryEntryPatchRequest _self;
  final $Res Function(_DiaryEntryPatchRequest) _then;

/// Create a copy of DiaryEntryPatchRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mealType = freezed,Object? quantityG = freezed,Object? portionCount = freezed,Object? servings = freezed,}) {
  return _then(_DiaryEntryPatchRequest(
mealType: freezed == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType?,quantityG: freezed == quantityG ? _self.quantityG : quantityG // ignore: cast_nullable_to_non_nullable
as num?,portionCount: freezed == portionCount ? _self.portionCount : portionCount // ignore: cast_nullable_to_non_nullable
as num?,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
