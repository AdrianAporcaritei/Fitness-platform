// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_plan_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkoutPlanRequest {

/// Trimmed; 1 to 120 characters after trimming.
 String get name;/// Trimmed; blank is stored as null.
 String? get description;
/// Create a copy of WorkoutPlanRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutPlanRequestCopyWith<WorkoutPlanRequest> get copyWith => _$WorkoutPlanRequestCopyWithImpl<WorkoutPlanRequest>(this as WorkoutPlanRequest, _$identity);

  /// Serializes this WorkoutPlanRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutPlanRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutPlanRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutPlanRequest;
  return Object.hash(runtimeType,_this.name,_this.description);
}

@override
String toString() {
  final _this = this as WorkoutPlanRequest;
  return 'WorkoutPlanRequest(name: ${_this.name}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $WorkoutPlanRequestCopyWith<$Res>  {
  factory $WorkoutPlanRequestCopyWith(WorkoutPlanRequest value, $Res Function(WorkoutPlanRequest) _then) = _$WorkoutPlanRequestCopyWithImpl;
@useResult
$Res call({
 String name, String? description
});




}
/// @nodoc
class _$WorkoutPlanRequestCopyWithImpl<$Res>
    implements $WorkoutPlanRequestCopyWith<$Res> {
  _$WorkoutPlanRequestCopyWithImpl(this._self, this._then);

  final WorkoutPlanRequest _self;
  final $Res Function(WorkoutPlanRequest) _then;

/// Create a copy of WorkoutPlanRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? description = freezed,}) {
  return _then(WorkoutPlanRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutPlanRequest].
extension WorkoutPlanRequestPatterns on WorkoutPlanRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutPlanRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutPlanRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutPlanRequest value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutPlanRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutPlanRequest value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutPlanRequest() when $default != null:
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
case _WorkoutPlanRequest() when $default != null:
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
case _WorkoutPlanRequest():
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
case _WorkoutPlanRequest() when $default != null:
return $default(_that.name,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutPlanRequest implements WorkoutPlanRequest {
  const _WorkoutPlanRequest({required this.name, this.description});
  factory _WorkoutPlanRequest.fromJson(Map<String, dynamic> json) => _$WorkoutPlanRequestFromJson(json);

/// Trimmed; 1 to 120 characters after trimming.
@override final  String name;
/// Trimmed; blank is stored as null.
@override final  String? description;

/// Create a copy of WorkoutPlanRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutPlanRequestCopyWith<_WorkoutPlanRequest> get copyWith => __$WorkoutPlanRequestCopyWithImpl<_WorkoutPlanRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutPlanRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutPlanRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,description);
}

@override
String toString() {
    return 'WorkoutPlanRequest(name: $name, description: $description)';
}


}

/// @nodoc
abstract mixin class _$WorkoutPlanRequestCopyWith<$Res> implements $WorkoutPlanRequestCopyWith<$Res> {
  factory _$WorkoutPlanRequestCopyWith(_WorkoutPlanRequest value, $Res Function(_WorkoutPlanRequest) _then) = __$WorkoutPlanRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, String? description
});




}
/// @nodoc
class __$WorkoutPlanRequestCopyWithImpl<$Res>
    implements _$WorkoutPlanRequestCopyWith<$Res> {
  __$WorkoutPlanRequestCopyWithImpl(this._self, this._then);

  final _WorkoutPlanRequest _self;
  final $Res Function(_WorkoutPlanRequest) _then;

/// Create a copy of WorkoutPlanRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? description = freezed,}) {
  return _then(_WorkoutPlanRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
