// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_plan_details_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealPlanDetailsRequest {

/// Trimmed; 1 to 120 characters after trimming.
 String get name;/// Trimmed; blank is stored as null.
 String? get description;
/// Create a copy of MealPlanDetailsRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealPlanDetailsRequestCopyWith<MealPlanDetailsRequest> get copyWith => _$MealPlanDetailsRequestCopyWithImpl<MealPlanDetailsRequest>(this as MealPlanDetailsRequest, _$identity);

  /// Serializes this MealPlanDetailsRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealPlanDetailsRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealPlanDetailsRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealPlanDetailsRequest;
  return Object.hash(runtimeType,_this.name,_this.description);
}

@override
String toString() {
  final _this = this as MealPlanDetailsRequest;
  return 'MealPlanDetailsRequest(name: ${_this.name}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $MealPlanDetailsRequestCopyWith<$Res>  {
  factory $MealPlanDetailsRequestCopyWith(MealPlanDetailsRequest value, $Res Function(MealPlanDetailsRequest) _then) = _$MealPlanDetailsRequestCopyWithImpl;
@useResult
$Res call({
 String name, String? description
});




}
/// @nodoc
class _$MealPlanDetailsRequestCopyWithImpl<$Res>
    implements $MealPlanDetailsRequestCopyWith<$Res> {
  _$MealPlanDetailsRequestCopyWithImpl(this._self, this._then);

  final MealPlanDetailsRequest _self;
  final $Res Function(MealPlanDetailsRequest) _then;

/// Create a copy of MealPlanDetailsRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? description = freezed,}) {
  return _then(MealPlanDetailsRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealPlanDetailsRequest].
extension MealPlanDetailsRequestPatterns on MealPlanDetailsRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealPlanDetailsRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealPlanDetailsRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealPlanDetailsRequest value)  $default,){
final _that = this;
switch (_that) {
case _MealPlanDetailsRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealPlanDetailsRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MealPlanDetailsRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealPlanDetailsRequest() when $default != null:
return $default(_that.name,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? description)  $default,) {final _that = this;
switch (_that) {
case _MealPlanDetailsRequest():
return $default(_that.name,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _MealPlanDetailsRequest() when $default != null:
return $default(_that.name,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealPlanDetailsRequest implements MealPlanDetailsRequest {
  const _MealPlanDetailsRequest({required this.name, this.description});
  factory _MealPlanDetailsRequest.fromJson(Map<String, dynamic> json) => _$MealPlanDetailsRequestFromJson(json);

/// Trimmed; 1 to 120 characters after trimming.
@override final  String name;
/// Trimmed; blank is stored as null.
@override final  String? description;

/// Create a copy of MealPlanDetailsRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealPlanDetailsRequestCopyWith<_MealPlanDetailsRequest> get copyWith => __$MealPlanDetailsRequestCopyWithImpl<_MealPlanDetailsRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealPlanDetailsRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealPlanDetailsRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,description);
}

@override
String toString() {
    return 'MealPlanDetailsRequest(name: $name, description: $description)';
}


}

/// @nodoc
abstract mixin class _$MealPlanDetailsRequestCopyWith<$Res> implements $MealPlanDetailsRequestCopyWith<$Res> {
  factory _$MealPlanDetailsRequestCopyWith(_MealPlanDetailsRequest value, $Res Function(_MealPlanDetailsRequest) _then) = __$MealPlanDetailsRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, String? description
});




}
/// @nodoc
class __$MealPlanDetailsRequestCopyWithImpl<$Res>
    implements _$MealPlanDetailsRequestCopyWith<$Res> {
  __$MealPlanDetailsRequestCopyWithImpl(this._self, this._then);

  final _MealPlanDetailsRequest _self;
  final $Res Function(_MealPlanDetailsRequest) _then;

/// Create a copy of MealPlanDetailsRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? description = freezed,}) {
  return _then(_MealPlanDetailsRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
