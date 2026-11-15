// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealRequest {

 MealType get mealType;/// In order; a meal may have no items.
 List<MealItemRequest> get items;/// Trimmed; blank is stored as null.
 String? get name;/// HH:mm, the client's wall-clock time.
 String? get timeOfDay;
/// Create a copy of MealRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealRequestCopyWith<MealRequest> get copyWith => _$MealRequestCopyWithImpl<MealRequest>(this as MealRequest, _$identity);

  /// Serializes this MealRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealRequest&&(identical(other.mealType, _this.mealType) || other.mealType == _this.mealType)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.timeOfDay, _this.timeOfDay) || other.timeOfDay == _this.timeOfDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealRequest;
  return Object.hash(runtimeType,_this.mealType,const DeepCollectionEquality().hash(_this.items),_this.name,_this.timeOfDay);
}

@override
String toString() {
  final _this = this as MealRequest;
  return 'MealRequest(mealType: ${_this.mealType}, items: ${_this.items}, name: ${_this.name}, timeOfDay: ${_this.timeOfDay})';
}


}

/// @nodoc
abstract mixin class $MealRequestCopyWith<$Res>  {
  factory $MealRequestCopyWith(MealRequest value, $Res Function(MealRequest) _then) = _$MealRequestCopyWithImpl;
@useResult
$Res call({
 MealType mealType, List<MealItemRequest> items, String? name, String? timeOfDay
});




}
/// @nodoc
class _$MealRequestCopyWithImpl<$Res>
    implements $MealRequestCopyWith<$Res> {
  _$MealRequestCopyWithImpl(this._self, this._then);

  final MealRequest _self;
  final $Res Function(MealRequest) _then;

/// Create a copy of MealRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mealType = null,Object? items = null,Object? name = freezed,Object? timeOfDay = freezed,}) {
  return _then(MealRequest(
mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<MealItemRequest>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,timeOfDay: freezed == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealRequest].
extension MealRequestPatterns on MealRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealRequest value)  $default,){
final _that = this;
switch (_that) {
case _MealRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MealRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MealType mealType,  List<MealItemRequest> items,  String? name,  String? timeOfDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealRequest() when $default != null:
return $default(_that.mealType,_that.items,_that.name,_that.timeOfDay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MealType mealType,  List<MealItemRequest> items,  String? name,  String? timeOfDay)  $default,) {final _that = this;
switch (_that) {
case _MealRequest():
return $default(_that.mealType,_that.items,_that.name,_that.timeOfDay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MealType mealType,  List<MealItemRequest> items,  String? name,  String? timeOfDay)?  $default,) {final _that = this;
switch (_that) {
case _MealRequest() when $default != null:
return $default(_that.mealType,_that.items,_that.name,_that.timeOfDay);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealRequest implements MealRequest {
  const _MealRequest({required this.mealType, required  List<MealItemRequest> items, this.name, this.timeOfDay}): _items = items;
  factory _MealRequest.fromJson(Map<String, dynamic> json) => _$MealRequestFromJson(json);

@override final  MealType mealType;
/// In order; a meal may have no items.
 final  List<MealItemRequest> _items;
/// In order; a meal may have no items.
@override List<MealItemRequest> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Trimmed; blank is stored as null.
@override final  String? name;
/// HH:mm, the client's wall-clock time.
@override final  String? timeOfDay;

/// Create a copy of MealRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealRequestCopyWith<_MealRequest> get copyWith => __$MealRequestCopyWithImpl<_MealRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealRequest&&(identical(other.mealType, mealType) || other.mealType == mealType)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.name, name) || other.name == name)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mealType,const DeepCollectionEquality().hash(_items),name,timeOfDay);
}

@override
String toString() {
    return 'MealRequest(mealType: $mealType, items: $items, name: $name, timeOfDay: $timeOfDay)';
}


}

/// @nodoc
abstract mixin class _$MealRequestCopyWith<$Res> implements $MealRequestCopyWith<$Res> {
  factory _$MealRequestCopyWith(_MealRequest value, $Res Function(_MealRequest) _then) = __$MealRequestCopyWithImpl;
@override @useResult
$Res call({
 MealType mealType, List<MealItemRequest> items, String? name, String? timeOfDay
});




}
/// @nodoc
class __$MealRequestCopyWithImpl<$Res>
    implements _$MealRequestCopyWith<$Res> {
  __$MealRequestCopyWithImpl(this._self, this._then);

  final _MealRequest _self;
  final $Res Function(_MealRequest) _then;

/// Create a copy of MealRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mealType = null,Object? items = null,Object? name = freezed,Object? timeOfDay = freezed,}) {
  return _then(_MealRequest(
mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<MealItemRequest>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,timeOfDay: freezed == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
