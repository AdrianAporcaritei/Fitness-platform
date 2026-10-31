// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_exercise_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkoutExerciseRequest {

/// A global exercise or one of the coach's own, not deleted.
 String get exerciseId;/// 1 to 20 entries, in order.
 List<WorkoutSetRequest> get sets;/// Consecutive entries sharing a number form a superset; a group needs at least two entries.
 int? get supersetGroup; int? get restSeconds;/// Trimmed; blank is stored as null.
 String? get coachNotes;
/// Create a copy of WorkoutExerciseRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutExerciseRequestCopyWith<WorkoutExerciseRequest> get copyWith => _$WorkoutExerciseRequestCopyWithImpl<WorkoutExerciseRequest>(this as WorkoutExerciseRequest, _$identity);

  /// Serializes this WorkoutExerciseRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutExerciseRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutExerciseRequest&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&const DeepCollectionEquality().equals(other.sets, _this.sets)&&(identical(other.supersetGroup, _this.supersetGroup) || other.supersetGroup == _this.supersetGroup)&&(identical(other.restSeconds, _this.restSeconds) || other.restSeconds == _this.restSeconds)&&(identical(other.coachNotes, _this.coachNotes) || other.coachNotes == _this.coachNotes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutExerciseRequest;
  return Object.hash(runtimeType,_this.exerciseId,const DeepCollectionEquality().hash(_this.sets),_this.supersetGroup,_this.restSeconds,_this.coachNotes);
}

@override
String toString() {
  final _this = this as WorkoutExerciseRequest;
  return 'WorkoutExerciseRequest(exerciseId: ${_this.exerciseId}, sets: ${_this.sets}, supersetGroup: ${_this.supersetGroup}, restSeconds: ${_this.restSeconds}, coachNotes: ${_this.coachNotes})';
}


}

/// @nodoc
abstract mixin class $WorkoutExerciseRequestCopyWith<$Res>  {
  factory $WorkoutExerciseRequestCopyWith(WorkoutExerciseRequest value, $Res Function(WorkoutExerciseRequest) _then) = _$WorkoutExerciseRequestCopyWithImpl;
@useResult
$Res call({
 String exerciseId, List<WorkoutSetRequest> sets, int? supersetGroup, int? restSeconds, String? coachNotes
});




}
/// @nodoc
class _$WorkoutExerciseRequestCopyWithImpl<$Res>
    implements $WorkoutExerciseRequestCopyWith<$Res> {
  _$WorkoutExerciseRequestCopyWithImpl(this._self, this._then);

  final WorkoutExerciseRequest _self;
  final $Res Function(WorkoutExerciseRequest) _then;

/// Create a copy of WorkoutExerciseRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exerciseId = null,Object? sets = null,Object? supersetGroup = freezed,Object? restSeconds = freezed,Object? coachNotes = freezed,}) {
  return _then(WorkoutExerciseRequest(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as List<WorkoutSetRequest>,supersetGroup: freezed == supersetGroup ? _self.supersetGroup : supersetGroup // ignore: cast_nullable_to_non_nullable
as int?,restSeconds: freezed == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int?,coachNotes: freezed == coachNotes ? _self.coachNotes : coachNotes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutExerciseRequest].
extension WorkoutExerciseRequestPatterns on WorkoutExerciseRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutExerciseRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutExerciseRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutExerciseRequest value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutExerciseRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutExerciseRequest value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutExerciseRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String exerciseId,  List<WorkoutSetRequest> sets,  int? supersetGroup,  int? restSeconds,  String? coachNotes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutExerciseRequest() when $default != null:
return $default(_that.exerciseId,_that.sets,_that.supersetGroup,_that.restSeconds,_that.coachNotes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String exerciseId,  List<WorkoutSetRequest> sets,  int? supersetGroup,  int? restSeconds,  String? coachNotes)  $default,) {final _that = this;
switch (_that) {
case _WorkoutExerciseRequest():
return $default(_that.exerciseId,_that.sets,_that.supersetGroup,_that.restSeconds,_that.coachNotes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String exerciseId,  List<WorkoutSetRequest> sets,  int? supersetGroup,  int? restSeconds,  String? coachNotes)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutExerciseRequest() when $default != null:
return $default(_that.exerciseId,_that.sets,_that.supersetGroup,_that.restSeconds,_that.coachNotes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutExerciseRequest implements WorkoutExerciseRequest {
  const _WorkoutExerciseRequest({required this.exerciseId, required  List<WorkoutSetRequest> sets, this.supersetGroup, this.restSeconds, this.coachNotes}): _sets = sets;
  factory _WorkoutExerciseRequest.fromJson(Map<String, dynamic> json) => _$WorkoutExerciseRequestFromJson(json);

/// A global exercise or one of the coach's own, not deleted.
@override final  String exerciseId;
/// 1 to 20 entries, in order.
 final  List<WorkoutSetRequest> _sets;
/// 1 to 20 entries, in order.
@override List<WorkoutSetRequest> get sets {
  if (_sets is EqualUnmodifiableListView) return _sets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sets);
}

/// Consecutive entries sharing a number form a superset; a group needs at least two entries.
@override final  int? supersetGroup;
@override final  int? restSeconds;
/// Trimmed; blank is stored as null.
@override final  String? coachNotes;

/// Create a copy of WorkoutExerciseRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutExerciseRequestCopyWith<_WorkoutExerciseRequest> get copyWith => __$WorkoutExerciseRequestCopyWithImpl<_WorkoutExerciseRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutExerciseRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutExerciseRequest&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&const DeepCollectionEquality().equals(other.sets, _sets)&&(identical(other.supersetGroup, supersetGroup) || other.supersetGroup == supersetGroup)&&(identical(other.restSeconds, restSeconds) || other.restSeconds == restSeconds)&&(identical(other.coachNotes, coachNotes) || other.coachNotes == coachNotes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,exerciseId,const DeepCollectionEquality().hash(_sets),supersetGroup,restSeconds,coachNotes);
}

@override
String toString() {
    return 'WorkoutExerciseRequest(exerciseId: $exerciseId, sets: $sets, supersetGroup: $supersetGroup, restSeconds: $restSeconds, coachNotes: $coachNotes)';
}


}

/// @nodoc
abstract mixin class _$WorkoutExerciseRequestCopyWith<$Res> implements $WorkoutExerciseRequestCopyWith<$Res> {
  factory _$WorkoutExerciseRequestCopyWith(_WorkoutExerciseRequest value, $Res Function(_WorkoutExerciseRequest) _then) = __$WorkoutExerciseRequestCopyWithImpl;
@override @useResult
$Res call({
 String exerciseId, List<WorkoutSetRequest> sets, int? supersetGroup, int? restSeconds, String? coachNotes
});




}
/// @nodoc
class __$WorkoutExerciseRequestCopyWithImpl<$Res>
    implements _$WorkoutExerciseRequestCopyWith<$Res> {
  __$WorkoutExerciseRequestCopyWithImpl(this._self, this._then);

  final _WorkoutExerciseRequest _self;
  final $Res Function(_WorkoutExerciseRequest) _then;

/// Create a copy of WorkoutExerciseRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exerciseId = null,Object? sets = null,Object? supersetGroup = freezed,Object? restSeconds = freezed,Object? coachNotes = freezed,}) {
  return _then(_WorkoutExerciseRequest(
exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,sets: null == sets ? _self._sets : sets // ignore: cast_nullable_to_non_nullable
as List<WorkoutSetRequest>,supersetGroup: freezed == supersetGroup ? _self.supersetGroup : supersetGroup // ignore: cast_nullable_to_non_nullable
as int?,restSeconds: freezed == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int?,coachNotes: freezed == coachNotes ? _self.coachNotes : coachNotes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
