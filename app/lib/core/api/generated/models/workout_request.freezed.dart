// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkoutRequest {

/// Trimmed; 1 to 120 characters after trimming.
 String get name;/// 1 to 30 entries, in order.
 List<WorkoutExerciseRequest> get exercises;/// Trimmed; blank is stored as null.
 String? get description;
/// Create a copy of WorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutRequestCopyWith<WorkoutRequest> get copyWith => _$WorkoutRequestCopyWithImpl<WorkoutRequest>(this as WorkoutRequest, _$identity);

  /// Serializes this WorkoutRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.exercises, _this.exercises)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutRequest;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.exercises),_this.description);
}

@override
String toString() {
  final _this = this as WorkoutRequest;
  return 'WorkoutRequest(name: ${_this.name}, exercises: ${_this.exercises}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $WorkoutRequestCopyWith<$Res>  {
  factory $WorkoutRequestCopyWith(WorkoutRequest value, $Res Function(WorkoutRequest) _then) = _$WorkoutRequestCopyWithImpl;
@useResult
$Res call({
 String name, List<WorkoutExerciseRequest> exercises, String? description
});




}
/// @nodoc
class _$WorkoutRequestCopyWithImpl<$Res>
    implements $WorkoutRequestCopyWith<$Res> {
  _$WorkoutRequestCopyWithImpl(this._self, this._then);

  final WorkoutRequest _self;
  final $Res Function(WorkoutRequest) _then;

/// Create a copy of WorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? exercises = null,Object? description = freezed,}) {
  return _then(WorkoutRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self.exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExerciseRequest>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutRequest].
extension WorkoutRequestPatterns on WorkoutRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutRequest value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutRequest value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<WorkoutExerciseRequest> exercises,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutRequest() when $default != null:
return $default(_that.name,_that.exercises,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<WorkoutExerciseRequest> exercises,  String? description)  $default,) {final _that = this;
switch (_that) {
case _WorkoutRequest():
return $default(_that.name,_that.exercises,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<WorkoutExerciseRequest> exercises,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutRequest() when $default != null:
return $default(_that.name,_that.exercises,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutRequest implements WorkoutRequest {
  const _WorkoutRequest({required this.name, required  List<WorkoutExerciseRequest> exercises, this.description}): _exercises = exercises;
  factory _WorkoutRequest.fromJson(Map<String, dynamic> json) => _$WorkoutRequestFromJson(json);

/// Trimmed; 1 to 120 characters after trimming.
@override final  String name;
/// 1 to 30 entries, in order.
 final  List<WorkoutExerciseRequest> _exercises;
/// 1 to 30 entries, in order.
@override List<WorkoutExerciseRequest> get exercises {
  if (_exercises is EqualUnmodifiableListView) return _exercises;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exercises);
}

/// Trimmed; blank is stored as null.
@override final  String? description;

/// Create a copy of WorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutRequestCopyWith<_WorkoutRequest> get copyWith => __$WorkoutRequestCopyWithImpl<_WorkoutRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutRequest&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.exercises, _exercises)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_exercises),description);
}

@override
String toString() {
    return 'WorkoutRequest(name: $name, exercises: $exercises, description: $description)';
}


}

/// @nodoc
abstract mixin class _$WorkoutRequestCopyWith<$Res> implements $WorkoutRequestCopyWith<$Res> {
  factory _$WorkoutRequestCopyWith(_WorkoutRequest value, $Res Function(_WorkoutRequest) _then) = __$WorkoutRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, List<WorkoutExerciseRequest> exercises, String? description
});




}
/// @nodoc
class __$WorkoutRequestCopyWithImpl<$Res>
    implements _$WorkoutRequestCopyWith<$Res> {
  __$WorkoutRequestCopyWithImpl(this._self, this._then);

  final _WorkoutRequest _self;
  final $Res Function(_WorkoutRequest) _then;

/// Create a copy of WorkoutRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? exercises = null,Object? description = freezed,}) {
  return _then(_WorkoutRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exercises: null == exercises ? _self._exercises : exercises // ignore: cast_nullable_to_non_nullable
as List<WorkoutExerciseRequest>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
