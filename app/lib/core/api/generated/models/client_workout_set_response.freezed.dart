// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_workout_set_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientWorkoutSetResponse {

 String get id; int get setNumber; SetType get setType; int get plannedReps; num? get plannedWeightKg; num? get plannedRpe; bool get done; int? get actualReps; num? get actualWeightKg; num? get actualRpe; DateTime? get completedAt;
/// Create a copy of ClientWorkoutSetResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientWorkoutSetResponseCopyWith<ClientWorkoutSetResponse> get copyWith => _$ClientWorkoutSetResponseCopyWithImpl<ClientWorkoutSetResponse>(this as ClientWorkoutSetResponse, _$identity);

  /// Serializes this ClientWorkoutSetResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientWorkoutSetResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientWorkoutSetResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.setNumber, _this.setNumber) || other.setNumber == _this.setNumber)&&(identical(other.setType, _this.setType) || other.setType == _this.setType)&&(identical(other.plannedReps, _this.plannedReps) || other.plannedReps == _this.plannedReps)&&(identical(other.plannedWeightKg, _this.plannedWeightKg) || other.plannedWeightKg == _this.plannedWeightKg)&&(identical(other.plannedRpe, _this.plannedRpe) || other.plannedRpe == _this.plannedRpe)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.actualReps, _this.actualReps) || other.actualReps == _this.actualReps)&&(identical(other.actualWeightKg, _this.actualWeightKg) || other.actualWeightKg == _this.actualWeightKg)&&(identical(other.actualRpe, _this.actualRpe) || other.actualRpe == _this.actualRpe)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientWorkoutSetResponse;
  return Object.hash(runtimeType,_this.id,_this.setNumber,_this.setType,_this.plannedReps,_this.plannedWeightKg,_this.plannedRpe,_this.done,_this.actualReps,_this.actualWeightKg,_this.actualRpe,_this.completedAt);
}

@override
String toString() {
  final _this = this as ClientWorkoutSetResponse;
  return 'ClientWorkoutSetResponse(id: ${_this.id}, setNumber: ${_this.setNumber}, setType: ${_this.setType}, plannedReps: ${_this.plannedReps}, plannedWeightKg: ${_this.plannedWeightKg}, plannedRpe: ${_this.plannedRpe}, done: ${_this.done}, actualReps: ${_this.actualReps}, actualWeightKg: ${_this.actualWeightKg}, actualRpe: ${_this.actualRpe}, completedAt: ${_this.completedAt})';
}


}

/// @nodoc
abstract mixin class $ClientWorkoutSetResponseCopyWith<$Res>  {
  factory $ClientWorkoutSetResponseCopyWith(ClientWorkoutSetResponse value, $Res Function(ClientWorkoutSetResponse) _then) = _$ClientWorkoutSetResponseCopyWithImpl;
@useResult
$Res call({
 String id, int setNumber, SetType setType, int plannedReps, num? plannedWeightKg, num? plannedRpe, bool done, int? actualReps, num? actualWeightKg, num? actualRpe, DateTime? completedAt
});




}
/// @nodoc
class _$ClientWorkoutSetResponseCopyWithImpl<$Res>
    implements $ClientWorkoutSetResponseCopyWith<$Res> {
  _$ClientWorkoutSetResponseCopyWithImpl(this._self, this._then);

  final ClientWorkoutSetResponse _self;
  final $Res Function(ClientWorkoutSetResponse) _then;

/// Create a copy of ClientWorkoutSetResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? setNumber = null,Object? setType = null,Object? plannedReps = null,Object? plannedWeightKg = freezed,Object? plannedRpe = freezed,Object? done = null,Object? actualReps = freezed,Object? actualWeightKg = freezed,Object? actualRpe = freezed,Object? completedAt = freezed,}) {
  return _then(ClientWorkoutSetResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,setNumber: null == setNumber ? _self.setNumber : setNumber // ignore: cast_nullable_to_non_nullable
as int,setType: null == setType ? _self.setType : setType // ignore: cast_nullable_to_non_nullable
as SetType,plannedReps: null == plannedReps ? _self.plannedReps : plannedReps // ignore: cast_nullable_to_non_nullable
as int,plannedWeightKg: freezed == plannedWeightKg ? _self.plannedWeightKg : plannedWeightKg // ignore: cast_nullable_to_non_nullable
as num?,plannedRpe: freezed == plannedRpe ? _self.plannedRpe : plannedRpe // ignore: cast_nullable_to_non_nullable
as num?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,actualReps: freezed == actualReps ? _self.actualReps : actualReps // ignore: cast_nullable_to_non_nullable
as int?,actualWeightKg: freezed == actualWeightKg ? _self.actualWeightKg : actualWeightKg // ignore: cast_nullable_to_non_nullable
as num?,actualRpe: freezed == actualRpe ? _self.actualRpe : actualRpe // ignore: cast_nullable_to_non_nullable
as num?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientWorkoutSetResponse].
extension ClientWorkoutSetResponsePatterns on ClientWorkoutSetResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientWorkoutSetResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientWorkoutSetResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientWorkoutSetResponse value)  $default,){
final _that = this;
switch (_that) {
case _ClientWorkoutSetResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientWorkoutSetResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ClientWorkoutSetResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int setNumber,  SetType setType,  int plannedReps,  num? plannedWeightKg,  num? plannedRpe,  bool done,  int? actualReps,  num? actualWeightKg,  num? actualRpe,  DateTime? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientWorkoutSetResponse() when $default != null:
return $default(_that.id,_that.setNumber,_that.setType,_that.plannedReps,_that.plannedWeightKg,_that.plannedRpe,_that.done,_that.actualReps,_that.actualWeightKg,_that.actualRpe,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int setNumber,  SetType setType,  int plannedReps,  num? plannedWeightKg,  num? plannedRpe,  bool done,  int? actualReps,  num? actualWeightKg,  num? actualRpe,  DateTime? completedAt)  $default,) {final _that = this;
switch (_that) {
case _ClientWorkoutSetResponse():
return $default(_that.id,_that.setNumber,_that.setType,_that.plannedReps,_that.plannedWeightKg,_that.plannedRpe,_that.done,_that.actualReps,_that.actualWeightKg,_that.actualRpe,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int setNumber,  SetType setType,  int plannedReps,  num? plannedWeightKg,  num? plannedRpe,  bool done,  int? actualReps,  num? actualWeightKg,  num? actualRpe,  DateTime? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _ClientWorkoutSetResponse() when $default != null:
return $default(_that.id,_that.setNumber,_that.setType,_that.plannedReps,_that.plannedWeightKg,_that.plannedRpe,_that.done,_that.actualReps,_that.actualWeightKg,_that.actualRpe,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientWorkoutSetResponse implements ClientWorkoutSetResponse {
  const _ClientWorkoutSetResponse({required this.id, required this.setNumber, required this.setType, required this.plannedReps, required this.plannedWeightKg, required this.plannedRpe, required this.done, required this.actualReps, required this.actualWeightKg, required this.actualRpe, required this.completedAt});
  factory _ClientWorkoutSetResponse.fromJson(Map<String, dynamic> json) => _$ClientWorkoutSetResponseFromJson(json);

@override final  String id;
@override final  int setNumber;
@override final  SetType setType;
@override final  int plannedReps;
@override final  num? plannedWeightKg;
@override final  num? plannedRpe;
@override final  bool done;
@override final  int? actualReps;
@override final  num? actualWeightKg;
@override final  num? actualRpe;
@override final  DateTime? completedAt;

/// Create a copy of ClientWorkoutSetResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientWorkoutSetResponseCopyWith<_ClientWorkoutSetResponse> get copyWith => __$ClientWorkoutSetResponseCopyWithImpl<_ClientWorkoutSetResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientWorkoutSetResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientWorkoutSetResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.setNumber, setNumber) || other.setNumber == setNumber)&&(identical(other.setType, setType) || other.setType == setType)&&(identical(other.plannedReps, plannedReps) || other.plannedReps == plannedReps)&&(identical(other.plannedWeightKg, plannedWeightKg) || other.plannedWeightKg == plannedWeightKg)&&(identical(other.plannedRpe, plannedRpe) || other.plannedRpe == plannedRpe)&&(identical(other.done, done) || other.done == done)&&(identical(other.actualReps, actualReps) || other.actualReps == actualReps)&&(identical(other.actualWeightKg, actualWeightKg) || other.actualWeightKg == actualWeightKg)&&(identical(other.actualRpe, actualRpe) || other.actualRpe == actualRpe)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,setNumber,setType,plannedReps,plannedWeightKg,plannedRpe,done,actualReps,actualWeightKg,actualRpe,completedAt);
}

@override
String toString() {
    return 'ClientWorkoutSetResponse(id: $id, setNumber: $setNumber, setType: $setType, plannedReps: $plannedReps, plannedWeightKg: $plannedWeightKg, plannedRpe: $plannedRpe, done: $done, actualReps: $actualReps, actualWeightKg: $actualWeightKg, actualRpe: $actualRpe, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$ClientWorkoutSetResponseCopyWith<$Res> implements $ClientWorkoutSetResponseCopyWith<$Res> {
  factory _$ClientWorkoutSetResponseCopyWith(_ClientWorkoutSetResponse value, $Res Function(_ClientWorkoutSetResponse) _then) = __$ClientWorkoutSetResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, int setNumber, SetType setType, int plannedReps, num? plannedWeightKg, num? plannedRpe, bool done, int? actualReps, num? actualWeightKg, num? actualRpe, DateTime? completedAt
});




}
/// @nodoc
class __$ClientWorkoutSetResponseCopyWithImpl<$Res>
    implements _$ClientWorkoutSetResponseCopyWith<$Res> {
  __$ClientWorkoutSetResponseCopyWithImpl(this._self, this._then);

  final _ClientWorkoutSetResponse _self;
  final $Res Function(_ClientWorkoutSetResponse) _then;

/// Create a copy of ClientWorkoutSetResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? setNumber = null,Object? setType = null,Object? plannedReps = null,Object? plannedWeightKg = freezed,Object? plannedRpe = freezed,Object? done = null,Object? actualReps = freezed,Object? actualWeightKg = freezed,Object? actualRpe = freezed,Object? completedAt = freezed,}) {
  return _then(_ClientWorkoutSetResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,setNumber: null == setNumber ? _self.setNumber : setNumber // ignore: cast_nullable_to_non_nullable
as int,setType: null == setType ? _self.setType : setType // ignore: cast_nullable_to_non_nullable
as SetType,plannedReps: null == plannedReps ? _self.plannedReps : plannedReps // ignore: cast_nullable_to_non_nullable
as int,plannedWeightKg: freezed == plannedWeightKg ? _self.plannedWeightKg : plannedWeightKg // ignore: cast_nullable_to_non_nullable
as num?,plannedRpe: freezed == plannedRpe ? _self.plannedRpe : plannedRpe // ignore: cast_nullable_to_non_nullable
as num?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,actualReps: freezed == actualReps ? _self.actualReps : actualReps // ignore: cast_nullable_to_non_nullable
as int?,actualWeightKg: freezed == actualWeightKg ? _self.actualWeightKg : actualWeightKg // ignore: cast_nullable_to_non_nullable
as num?,actualRpe: freezed == actualRpe ? _self.actualRpe : actualRpe // ignore: cast_nullable_to_non_nullable
as num?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
