// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_plan_create_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealPlanCreateRequest {

/// Trimmed; 1 to 120 characters after trimming.
 String get name; int get cycleDays;/// Trimmed; blank is stored as null.
 String? get description;
/// Create a copy of MealPlanCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealPlanCreateRequestCopyWith<MealPlanCreateRequest> get copyWith => _$MealPlanCreateRequestCopyWithImpl<MealPlanCreateRequest>(this as MealPlanCreateRequest, _$identity);

  /// Serializes this MealPlanCreateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealPlanCreateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealPlanCreateRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.cycleDays, _this.cycleDays) || other.cycleDays == _this.cycleDays)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealPlanCreateRequest;
  return Object.hash(runtimeType,_this.name,_this.cycleDays,_this.description);
}

@override
String toString() {
  final _this = this as MealPlanCreateRequest;
  return 'MealPlanCreateRequest(name: ${_this.name}, cycleDays: ${_this.cycleDays}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $MealPlanCreateRequestCopyWith<$Res>  {
  factory $MealPlanCreateRequestCopyWith(MealPlanCreateRequest value, $Res Function(MealPlanCreateRequest) _then) = _$MealPlanCreateRequestCopyWithImpl;
@useResult
$Res call({
 String name, int cycleDays, String? description
});




}
/// @nodoc
class _$MealPlanCreateRequestCopyWithImpl<$Res>
    implements $MealPlanCreateRequestCopyWith<$Res> {
  _$MealPlanCreateRequestCopyWithImpl(this._self, this._then);

  final MealPlanCreateRequest _self;
  final $Res Function(MealPlanCreateRequest) _then;

/// Create a copy of MealPlanCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? cycleDays = null,Object? description = freezed,}) {
  return _then(MealPlanCreateRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,cycleDays: null == cycleDays ? _self.cycleDays : cycleDays // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealPlanCreateRequest].
extension MealPlanCreateRequestPatterns on MealPlanCreateRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealPlanCreateRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealPlanCreateRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealPlanCreateRequest value)  $default,){
final _that = this;
switch (_that) {
case _MealPlanCreateRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealPlanCreateRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MealPlanCreateRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int cycleDays,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealPlanCreateRequest() when $default != null:
return $default(_that.name,_that.cycleDays,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int cycleDays,  String? description)  $default,) {final _that = this;
switch (_that) {
case _MealPlanCreateRequest():
return $default(_that.name,_that.cycleDays,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int cycleDays,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _MealPlanCreateRequest() when $default != null:
return $default(_that.name,_that.cycleDays,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealPlanCreateRequest implements MealPlanCreateRequest {
  const _MealPlanCreateRequest({required this.name, this.cycleDays = 7, this.description});
  factory _MealPlanCreateRequest.fromJson(Map<String, dynamic> json) => _$MealPlanCreateRequestFromJson(json);

/// Trimmed; 1 to 120 characters after trimming.
@override final  String name;
@override@JsonKey() final  int cycleDays;
/// Trimmed; blank is stored as null.
@override final  String? description;

/// Create a copy of MealPlanCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealPlanCreateRequestCopyWith<_MealPlanCreateRequest> get copyWith => __$MealPlanCreateRequestCopyWithImpl<_MealPlanCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealPlanCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealPlanCreateRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.cycleDays, cycleDays) || other.cycleDays == cycleDays)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,cycleDays,description);
}

@override
String toString() {
    return 'MealPlanCreateRequest(name: $name, cycleDays: $cycleDays, description: $description)';
}


}

/// @nodoc
abstract mixin class _$MealPlanCreateRequestCopyWith<$Res> implements $MealPlanCreateRequestCopyWith<$Res> {
  factory _$MealPlanCreateRequestCopyWith(_MealPlanCreateRequest value, $Res Function(_MealPlanCreateRequest) _then) = __$MealPlanCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, int cycleDays, String? description
});




}
/// @nodoc
class __$MealPlanCreateRequestCopyWithImpl<$Res>
    implements _$MealPlanCreateRequestCopyWith<$Res> {
  __$MealPlanCreateRequestCopyWithImpl(this._self, this._then);

  final _MealPlanCreateRequest _self;
  final $Res Function(_MealPlanCreateRequest) _then;

/// Create a copy of MealPlanCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? cycleDays = null,Object? description = freezed,}) {
  return _then(_MealPlanCreateRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,cycleDays: null == cycleDays ? _self.cycleDays : cycleDays // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
