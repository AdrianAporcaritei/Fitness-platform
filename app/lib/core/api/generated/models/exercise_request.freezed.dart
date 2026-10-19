// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exercise_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExerciseRequest {

/// Trimmed; 1 to 120 characters after trimming.
 String get name; MuscleGroup get primaryMuscleGroup;/// No duplicates and not containing the primary group. Defaults to empty.
 List<MuscleGroup>? get secondaryMuscleGroups; Equipment? get equipment;/// Defaults to empty.
 String? get instructions;
/// Create a copy of ExerciseRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExerciseRequestCopyWith<ExerciseRequest> get copyWith => _$ExerciseRequestCopyWithImpl<ExerciseRequest>(this as ExerciseRequest, _$identity);

  /// Serializes this ExerciseRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExerciseRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExerciseRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.primaryMuscleGroup, _this.primaryMuscleGroup) || other.primaryMuscleGroup == _this.primaryMuscleGroup)&&const DeepCollectionEquality().equals(other.secondaryMuscleGroups, _this.secondaryMuscleGroups)&&(identical(other.equipment, _this.equipment) || other.equipment == _this.equipment)&&(identical(other.instructions, _this.instructions) || other.instructions == _this.instructions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExerciseRequest;
  return Object.hash(runtimeType,_this.name,_this.primaryMuscleGroup,const DeepCollectionEquality().hash(_this.secondaryMuscleGroups),_this.equipment,_this.instructions);
}

@override
String toString() {
  final _this = this as ExerciseRequest;
  return 'ExerciseRequest(name: ${_this.name}, primaryMuscleGroup: ${_this.primaryMuscleGroup}, secondaryMuscleGroups: ${_this.secondaryMuscleGroups}, equipment: ${_this.equipment}, instructions: ${_this.instructions})';
}


}

/// @nodoc
abstract mixin class $ExerciseRequestCopyWith<$Res>  {
  factory $ExerciseRequestCopyWith(ExerciseRequest value, $Res Function(ExerciseRequest) _then) = _$ExerciseRequestCopyWithImpl;
@useResult
$Res call({
 String name, MuscleGroup primaryMuscleGroup, List<MuscleGroup>? secondaryMuscleGroups, Equipment? equipment, String? instructions
});




}
/// @nodoc
class _$ExerciseRequestCopyWithImpl<$Res>
    implements $ExerciseRequestCopyWith<$Res> {
  _$ExerciseRequestCopyWithImpl(this._self, this._then);

  final ExerciseRequest _self;
  final $Res Function(ExerciseRequest) _then;

/// Create a copy of ExerciseRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? primaryMuscleGroup = null,Object? secondaryMuscleGroups = freezed,Object? equipment = freezed,Object? instructions = freezed,}) {
  return _then(ExerciseRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,primaryMuscleGroup: null == primaryMuscleGroup ? _self.primaryMuscleGroup : primaryMuscleGroup // ignore: cast_nullable_to_non_nullable
as MuscleGroup,secondaryMuscleGroups: freezed == secondaryMuscleGroups ? _self.secondaryMuscleGroups : secondaryMuscleGroups // ignore: cast_nullable_to_non_nullable
as List<MuscleGroup>?,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as Equipment?,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExerciseRequest].
extension ExerciseRequestPatterns on ExerciseRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExerciseRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExerciseRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExerciseRequest value)  $default,){
final _that = this;
switch (_that) {
case _ExerciseRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExerciseRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ExerciseRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  MuscleGroup primaryMuscleGroup,  List<MuscleGroup>? secondaryMuscleGroups,  Equipment? equipment,  String? instructions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExerciseRequest() when $default != null:
return $default(_that.name,_that.primaryMuscleGroup,_that.secondaryMuscleGroups,_that.equipment,_that.instructions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  MuscleGroup primaryMuscleGroup,  List<MuscleGroup>? secondaryMuscleGroups,  Equipment? equipment,  String? instructions)  $default,) {final _that = this;
switch (_that) {
case _ExerciseRequest():
return $default(_that.name,_that.primaryMuscleGroup,_that.secondaryMuscleGroups,_that.equipment,_that.instructions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  MuscleGroup primaryMuscleGroup,  List<MuscleGroup>? secondaryMuscleGroups,  Equipment? equipment,  String? instructions)?  $default,) {final _that = this;
switch (_that) {
case _ExerciseRequest() when $default != null:
return $default(_that.name,_that.primaryMuscleGroup,_that.secondaryMuscleGroups,_that.equipment,_that.instructions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExerciseRequest implements ExerciseRequest {
  const _ExerciseRequest({required this.name, required this.primaryMuscleGroup,  List<MuscleGroup>? secondaryMuscleGroups, this.equipment, this.instructions}): _secondaryMuscleGroups = secondaryMuscleGroups;
  factory _ExerciseRequest.fromJson(Map<String, dynamic> json) => _$ExerciseRequestFromJson(json);

/// Trimmed; 1 to 120 characters after trimming.
@override final  String name;
@override final  MuscleGroup primaryMuscleGroup;
/// No duplicates and not containing the primary group. Defaults to empty.
 final  List<MuscleGroup>? _secondaryMuscleGroups;
/// No duplicates and not containing the primary group. Defaults to empty.
@override List<MuscleGroup>? get secondaryMuscleGroups {
  final value = _secondaryMuscleGroups;
  if (value == null) return null;
  if (_secondaryMuscleGroups is EqualUnmodifiableListView) return _secondaryMuscleGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  Equipment? equipment;
/// Defaults to empty.
@override final  String? instructions;

/// Create a copy of ExerciseRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExerciseRequestCopyWith<_ExerciseRequest> get copyWith => __$ExerciseRequestCopyWithImpl<_ExerciseRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExerciseRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExerciseRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.primaryMuscleGroup, primaryMuscleGroup) || other.primaryMuscleGroup == primaryMuscleGroup)&&const DeepCollectionEquality().equals(other.secondaryMuscleGroups, _secondaryMuscleGroups)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&(identical(other.instructions, instructions) || other.instructions == instructions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,primaryMuscleGroup,const DeepCollectionEquality().hash(_secondaryMuscleGroups),equipment,instructions);
}

@override
String toString() {
    return 'ExerciseRequest(name: $name, primaryMuscleGroup: $primaryMuscleGroup, secondaryMuscleGroups: $secondaryMuscleGroups, equipment: $equipment, instructions: $instructions)';
}


}

/// @nodoc
abstract mixin class _$ExerciseRequestCopyWith<$Res> implements $ExerciseRequestCopyWith<$Res> {
  factory _$ExerciseRequestCopyWith(_ExerciseRequest value, $Res Function(_ExerciseRequest) _then) = __$ExerciseRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, MuscleGroup primaryMuscleGroup, List<MuscleGroup>? secondaryMuscleGroups, Equipment? equipment, String? instructions
});




}
/// @nodoc
class __$ExerciseRequestCopyWithImpl<$Res>
    implements _$ExerciseRequestCopyWith<$Res> {
  __$ExerciseRequestCopyWithImpl(this._self, this._then);

  final _ExerciseRequest _self;
  final $Res Function(_ExerciseRequest) _then;

/// Create a copy of ExerciseRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? primaryMuscleGroup = null,Object? secondaryMuscleGroups = freezed,Object? equipment = freezed,Object? instructions = freezed,}) {
  return _then(_ExerciseRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,primaryMuscleGroup: null == primaryMuscleGroup ? _self.primaryMuscleGroup : primaryMuscleGroup // ignore: cast_nullable_to_non_nullable
as MuscleGroup,secondaryMuscleGroups: freezed == secondaryMuscleGroups ? _self._secondaryMuscleGroups : secondaryMuscleGroups // ignore: cast_nullable_to_non_nullable
as List<MuscleGroup>?,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as Equipment?,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
