// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_meal_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientMealRequest {

 MealType get mealType;/// Trimmed; blank is stored as null.
 String? get name;/// HH:mm, the client's wall-clock time.
 String? get timeOfDay;
/// Create a copy of ClientMealRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientMealRequestCopyWith<ClientMealRequest> get copyWith => _$ClientMealRequestCopyWithImpl<ClientMealRequest>(this as ClientMealRequest, _$identity);

  /// Serializes this ClientMealRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientMealRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientMealRequest&&(identical(other.mealType, _this.mealType) || other.mealType == _this.mealType)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.timeOfDay, _this.timeOfDay) || other.timeOfDay == _this.timeOfDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientMealRequest;
  return Object.hash(runtimeType,_this.mealType,_this.name,_this.timeOfDay);
}

@override
String toString() {
  final _this = this as ClientMealRequest;
  return 'ClientMealRequest(mealType: ${_this.mealType}, name: ${_this.name}, timeOfDay: ${_this.timeOfDay})';
}


}

/// @nodoc
abstract mixin class $ClientMealRequestCopyWith<$Res>  {
  factory $ClientMealRequestCopyWith(ClientMealRequest value, $Res Function(ClientMealRequest) _then) = _$ClientMealRequestCopyWithImpl;
@useResult
$Res call({
 MealType mealType, String? name, String? timeOfDay
});




}
/// @nodoc
class _$ClientMealRequestCopyWithImpl<$Res>
    implements $ClientMealRequestCopyWith<$Res> {
  _$ClientMealRequestCopyWithImpl(this._self, this._then);

  final ClientMealRequest _self;
  final $Res Function(ClientMealRequest) _then;

/// Create a copy of ClientMealRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mealType = null,Object? name = freezed,Object? timeOfDay = freezed,}) {
  return _then(ClientMealRequest(
mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,timeOfDay: freezed == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientMealRequest].
extension ClientMealRequestPatterns on ClientMealRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientMealRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientMealRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientMealRequest value)  $default,){
final _that = this;
switch (_that) {
case _ClientMealRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientMealRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ClientMealRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MealType mealType,  String? name,  String? timeOfDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientMealRequest() when $default != null:
return $default(_that.mealType,_that.name,_that.timeOfDay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MealType mealType,  String? name,  String? timeOfDay)  $default,) {final _that = this;
switch (_that) {
case _ClientMealRequest():
return $default(_that.mealType,_that.name,_that.timeOfDay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MealType mealType,  String? name,  String? timeOfDay)?  $default,) {final _that = this;
switch (_that) {
case _ClientMealRequest() when $default != null:
return $default(_that.mealType,_that.name,_that.timeOfDay);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientMealRequest implements ClientMealRequest {
  const _ClientMealRequest({required this.mealType, this.name, this.timeOfDay});
  factory _ClientMealRequest.fromJson(Map<String, dynamic> json) => _$ClientMealRequestFromJson(json);

@override final  MealType mealType;
/// Trimmed; blank is stored as null.
@override final  String? name;
/// HH:mm, the client's wall-clock time.
@override final  String? timeOfDay;

/// Create a copy of ClientMealRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientMealRequestCopyWith<_ClientMealRequest> get copyWith => __$ClientMealRequestCopyWithImpl<_ClientMealRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientMealRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientMealRequest&&(identical(other.mealType, mealType) || other.mealType == mealType)&&(identical(other.name, name) || other.name == name)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mealType,name,timeOfDay);
}

@override
String toString() {
    return 'ClientMealRequest(mealType: $mealType, name: $name, timeOfDay: $timeOfDay)';
}


}

/// @nodoc
abstract mixin class _$ClientMealRequestCopyWith<$Res> implements $ClientMealRequestCopyWith<$Res> {
  factory _$ClientMealRequestCopyWith(_ClientMealRequest value, $Res Function(_ClientMealRequest) _then) = __$ClientMealRequestCopyWithImpl;
@override @useResult
$Res call({
 MealType mealType, String? name, String? timeOfDay
});




}
/// @nodoc
class __$ClientMealRequestCopyWithImpl<$Res>
    implements _$ClientMealRequestCopyWith<$Res> {
  __$ClientMealRequestCopyWithImpl(this._self, this._then);

  final _ClientMealRequest _self;
  final $Res Function(_ClientMealRequest) _then;

/// Create a copy of ClientMealRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mealType = null,Object? name = freezed,Object? timeOfDay = freezed,}) {
  return _then(_ClientMealRequest(
mealType: null == mealType ? _self.mealType : mealType // ignore: cast_nullable_to_non_nullable
as MealType,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,timeOfDay: freezed == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
