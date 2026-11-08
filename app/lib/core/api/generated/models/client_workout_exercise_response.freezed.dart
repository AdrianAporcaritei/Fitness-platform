// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_workout_exercise_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientWorkoutExerciseResponse {

 String get id; String get exerciseId; String get exerciseName; int get position; int? get supersetGroup; int? get restSeconds; String? get coachNotes; LastTime? get lastTime; List<ClientWorkoutSetResponse> get sets;
/// Create a copy of ClientWorkoutExerciseResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientWorkoutExerciseResponseCopyWith<ClientWorkoutExerciseResponse> get copyWith => _$ClientWorkoutExerciseResponseCopyWithImpl<ClientWorkoutExerciseResponse>(this as ClientWorkoutExerciseResponse, _$identity);

  /// Serializes this ClientWorkoutExerciseResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientWorkoutExerciseResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientWorkoutExerciseResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.exerciseId, _this.exerciseId) || other.exerciseId == _this.exerciseId)&&(identical(other.exerciseName, _this.exerciseName) || other.exerciseName == _this.exerciseName)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.supersetGroup, _this.supersetGroup) || other.supersetGroup == _this.supersetGroup)&&(identical(other.restSeconds, _this.restSeconds) || other.restSeconds == _this.restSeconds)&&(identical(other.coachNotes, _this.coachNotes) || other.coachNotes == _this.coachNotes)&&(identical(other.lastTime, _this.lastTime) || other.lastTime == _this.lastTime)&&const DeepCollectionEquality().equals(other.sets, _this.sets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientWorkoutExerciseResponse;
  return Object.hash(runtimeType,_this.id,_this.exerciseId,_this.exerciseName,_this.position,_this.supersetGroup,_this.restSeconds,_this.coachNotes,_this.lastTime,const DeepCollectionEquality().hash(_this.sets));
}

@override
String toString() {
  final _this = this as ClientWorkoutExerciseResponse;
  return 'ClientWorkoutExerciseResponse(id: ${_this.id}, exerciseId: ${_this.exerciseId}, exerciseName: ${_this.exerciseName}, position: ${_this.position}, supersetGroup: ${_this.supersetGroup}, restSeconds: ${_this.restSeconds}, coachNotes: ${_this.coachNotes}, lastTime: ${_this.lastTime}, sets: ${_this.sets})';
}


}

/// @nodoc
abstract mixin class $ClientWorkoutExerciseResponseCopyWith<$Res>  {
  factory $ClientWorkoutExerciseResponseCopyWith(ClientWorkoutExerciseResponse value, $Res Function(ClientWorkoutExerciseResponse) _then) = _$ClientWorkoutExerciseResponseCopyWithImpl;
@useResult
$Res call({
 String id, String exerciseId, String exerciseName, int position, int? supersetGroup, int? restSeconds, String? coachNotes, LastTime? lastTime, List<ClientWorkoutSetResponse> sets
});


$LastTimeCopyWith<$Res>? get lastTime;

}
/// @nodoc
class _$ClientWorkoutExerciseResponseCopyWithImpl<$Res>
    implements $ClientWorkoutExerciseResponseCopyWith<$Res> {
  _$ClientWorkoutExerciseResponseCopyWithImpl(this._self, this._then);

  final ClientWorkoutExerciseResponse _self;
  final $Res Function(ClientWorkoutExerciseResponse) _then;

/// Create a copy of ClientWorkoutExerciseResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? exerciseId = null,Object? exerciseName = null,Object? position = null,Object? supersetGroup = freezed,Object? restSeconds = freezed,Object? coachNotes = freezed,Object? lastTime = freezed,Object? sets = null,}) {
  return _then(ClientWorkoutExerciseResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,exerciseName: null == exerciseName ? _self.exerciseName : exerciseName // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,supersetGroup: freezed == supersetGroup ? _self.supersetGroup : supersetGroup // ignore: cast_nullable_to_non_nullable
as int?,restSeconds: freezed == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int?,coachNotes: freezed == coachNotes ? _self.coachNotes : coachNotes // ignore: cast_nullable_to_non_nullable
as String?,lastTime: freezed == lastTime ? _self.lastTime : lastTime // ignore: cast_nullable_to_non_nullable
as LastTime?,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as List<ClientWorkoutSetResponse>,
  ));
}
/// Create a copy of ClientWorkoutExerciseResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LastTimeCopyWith<$Res>? get lastTime {
    if (_self.lastTime == null) {
    return null;
  }

  return $LastTimeCopyWith<$Res>(_self.lastTime!, (value) {
    return _then(_self.copyWith(lastTime: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClientWorkoutExerciseResponse].
extension ClientWorkoutExerciseResponsePatterns on ClientWorkoutExerciseResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientWorkoutExerciseResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientWorkoutExerciseResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientWorkoutExerciseResponse value)  $default,){
final _that = this;
switch (_that) {
case _ClientWorkoutExerciseResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientWorkoutExerciseResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ClientWorkoutExerciseResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String exerciseId,  String exerciseName,  int position,  int? supersetGroup,  int? restSeconds,  String? coachNotes,  LastTime? lastTime,  List<ClientWorkoutSetResponse> sets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientWorkoutExerciseResponse() when $default != null:
return $default(_that.id,_that.exerciseId,_that.exerciseName,_that.position,_that.supersetGroup,_that.restSeconds,_that.coachNotes,_that.lastTime,_that.sets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String exerciseId,  String exerciseName,  int position,  int? supersetGroup,  int? restSeconds,  String? coachNotes,  LastTime? lastTime,  List<ClientWorkoutSetResponse> sets)  $default,) {final _that = this;
switch (_that) {
case _ClientWorkoutExerciseResponse():
return $default(_that.id,_that.exerciseId,_that.exerciseName,_that.position,_that.supersetGroup,_that.restSeconds,_that.coachNotes,_that.lastTime,_that.sets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String exerciseId,  String exerciseName,  int position,  int? supersetGroup,  int? restSeconds,  String? coachNotes,  LastTime? lastTime,  List<ClientWorkoutSetResponse> sets)?  $default,) {final _that = this;
switch (_that) {
case _ClientWorkoutExerciseResponse() when $default != null:
return $default(_that.id,_that.exerciseId,_that.exerciseName,_that.position,_that.supersetGroup,_that.restSeconds,_that.coachNotes,_that.lastTime,_that.sets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientWorkoutExerciseResponse implements ClientWorkoutExerciseResponse {
  const _ClientWorkoutExerciseResponse({required this.id, required this.exerciseId, required this.exerciseName, required this.position, required this.supersetGroup, required this.restSeconds, required this.coachNotes, required this.lastTime, required  List<ClientWorkoutSetResponse> sets}): _sets = sets;
  factory _ClientWorkoutExerciseResponse.fromJson(Map<String, dynamic> json) => _$ClientWorkoutExerciseResponseFromJson(json);

@override final  String id;
@override final  String exerciseId;
@override final  String exerciseName;
@override final  int position;
@override final  int? supersetGroup;
@override final  int? restSeconds;
@override final  String? coachNotes;
@override final  LastTime? lastTime;
 final  List<ClientWorkoutSetResponse> _sets;
@override List<ClientWorkoutSetResponse> get sets {
  if (_sets is EqualUnmodifiableListView) return _sets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sets);
}


/// Create a copy of ClientWorkoutExerciseResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientWorkoutExerciseResponseCopyWith<_ClientWorkoutExerciseResponse> get copyWith => __$ClientWorkoutExerciseResponseCopyWithImpl<_ClientWorkoutExerciseResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientWorkoutExerciseResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientWorkoutExerciseResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.exerciseId, exerciseId) || other.exerciseId == exerciseId)&&(identical(other.exerciseName, exerciseName) || other.exerciseName == exerciseName)&&(identical(other.position, position) || other.position == position)&&(identical(other.supersetGroup, supersetGroup) || other.supersetGroup == supersetGroup)&&(identical(other.restSeconds, restSeconds) || other.restSeconds == restSeconds)&&(identical(other.coachNotes, coachNotes) || other.coachNotes == coachNotes)&&(identical(other.lastTime, lastTime) || other.lastTime == lastTime)&&const DeepCollectionEquality().equals(other.sets, _sets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,exerciseId,exerciseName,position,supersetGroup,restSeconds,coachNotes,lastTime,const DeepCollectionEquality().hash(_sets));
}

@override
String toString() {
    return 'ClientWorkoutExerciseResponse(id: $id, exerciseId: $exerciseId, exerciseName: $exerciseName, position: $position, supersetGroup: $supersetGroup, restSeconds: $restSeconds, coachNotes: $coachNotes, lastTime: $lastTime, sets: $sets)';
}


}

/// @nodoc
abstract mixin class _$ClientWorkoutExerciseResponseCopyWith<$Res> implements $ClientWorkoutExerciseResponseCopyWith<$Res> {
  factory _$ClientWorkoutExerciseResponseCopyWith(_ClientWorkoutExerciseResponse value, $Res Function(_ClientWorkoutExerciseResponse) _then) = __$ClientWorkoutExerciseResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String exerciseId, String exerciseName, int position, int? supersetGroup, int? restSeconds, String? coachNotes, LastTime? lastTime, List<ClientWorkoutSetResponse> sets
});


@override $LastTimeCopyWith<$Res>? get lastTime;

}
/// @nodoc
class __$ClientWorkoutExerciseResponseCopyWithImpl<$Res>
    implements _$ClientWorkoutExerciseResponseCopyWith<$Res> {
  __$ClientWorkoutExerciseResponseCopyWithImpl(this._self, this._then);

  final _ClientWorkoutExerciseResponse _self;
  final $Res Function(_ClientWorkoutExerciseResponse) _then;

/// Create a copy of ClientWorkoutExerciseResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? exerciseId = null,Object? exerciseName = null,Object? position = null,Object? supersetGroup = freezed,Object? restSeconds = freezed,Object? coachNotes = freezed,Object? lastTime = freezed,Object? sets = null,}) {
  return _then(_ClientWorkoutExerciseResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,exerciseId: null == exerciseId ? _self.exerciseId : exerciseId // ignore: cast_nullable_to_non_nullable
as String,exerciseName: null == exerciseName ? _self.exerciseName : exerciseName // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,supersetGroup: freezed == supersetGroup ? _self.supersetGroup : supersetGroup // ignore: cast_nullable_to_non_nullable
as int?,restSeconds: freezed == restSeconds ? _self.restSeconds : restSeconds // ignore: cast_nullable_to_non_nullable
as int?,coachNotes: freezed == coachNotes ? _self.coachNotes : coachNotes // ignore: cast_nullable_to_non_nullable
as String?,lastTime: freezed == lastTime ? _self.lastTime : lastTime // ignore: cast_nullable_to_non_nullable
as LastTime?,sets: null == sets ? _self._sets : sets // ignore: cast_nullable_to_non_nullable
as List<ClientWorkoutSetResponse>,
  ));
}

/// Create a copy of ClientWorkoutExerciseResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LastTimeCopyWith<$Res>? get lastTime {
    if (_self.lastTime == null) {
    return null;
  }

  return $LastTimeCopyWith<$Res>(_self.lastTime!, (value) {
    return _then(_self.copyWith(lastTime: value));
  });
}
}

// dart format on
