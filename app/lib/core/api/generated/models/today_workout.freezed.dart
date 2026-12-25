// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'today_workout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TodayWorkout {

 String get clientId; String get clientName; ClientWorkoutSummary get workout; String? get clientAvatar;
/// Create a copy of TodayWorkout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodayWorkoutCopyWith<TodayWorkout> get copyWith => _$TodayWorkoutCopyWithImpl<TodayWorkout>(this as TodayWorkout, _$identity);

  /// Serializes this TodayWorkout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TodayWorkout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodayWorkout&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.clientName, _this.clientName) || other.clientName == _this.clientName)&&(identical(other.workout, _this.workout) || other.workout == _this.workout)&&(identical(other.clientAvatar, _this.clientAvatar) || other.clientAvatar == _this.clientAvatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TodayWorkout;
  return Object.hash(runtimeType,_this.clientId,_this.clientName,_this.workout,_this.clientAvatar);
}

@override
String toString() {
  final _this = this as TodayWorkout;
  return 'TodayWorkout(clientId: ${_this.clientId}, clientName: ${_this.clientName}, workout: ${_this.workout}, clientAvatar: ${_this.clientAvatar})';
}


}

/// @nodoc
abstract mixin class $TodayWorkoutCopyWith<$Res>  {
  factory $TodayWorkoutCopyWith(TodayWorkout value, $Res Function(TodayWorkout) _then) = _$TodayWorkoutCopyWithImpl;
@useResult
$Res call({
 String clientId, String clientName, ClientWorkoutSummary workout, String? clientAvatar
});


$ClientWorkoutSummaryCopyWith<$Res> get workout;

}
/// @nodoc
class _$TodayWorkoutCopyWithImpl<$Res>
    implements $TodayWorkoutCopyWith<$Res> {
  _$TodayWorkoutCopyWithImpl(this._self, this._then);

  final TodayWorkout _self;
  final $Res Function(TodayWorkout) _then;

/// Create a copy of TodayWorkout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? clientName = null,Object? workout = null,Object? clientAvatar = freezed,}) {
  return _then(TodayWorkout(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientName: null == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String,workout: null == workout ? _self.workout : workout // ignore: cast_nullable_to_non_nullable
as ClientWorkoutSummary,clientAvatar: freezed == clientAvatar ? _self.clientAvatar : clientAvatar // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TodayWorkout
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<$Res> get workout {
  
  return $ClientWorkoutSummaryCopyWith<$Res>(_self.workout, (value) {
    return _then(_self.copyWith(workout: value));
  });
}
}


/// Adds pattern-matching-related methods to [TodayWorkout].
extension TodayWorkoutPatterns on TodayWorkout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodayWorkout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodayWorkout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodayWorkout value)  $default,){
final _that = this;
switch (_that) {
case _TodayWorkout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodayWorkout value)?  $default,){
final _that = this;
switch (_that) {
case _TodayWorkout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientId,  String clientName,  ClientWorkoutSummary workout,  String? clientAvatar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodayWorkout() when $default != null:
return $default(_that.clientId,_that.clientName,_that.workout,_that.clientAvatar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientId,  String clientName,  ClientWorkoutSummary workout,  String? clientAvatar)  $default,) {final _that = this;
switch (_that) {
case _TodayWorkout():
return $default(_that.clientId,_that.clientName,_that.workout,_that.clientAvatar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientId,  String clientName,  ClientWorkoutSummary workout,  String? clientAvatar)?  $default,) {final _that = this;
switch (_that) {
case _TodayWorkout() when $default != null:
return $default(_that.clientId,_that.clientName,_that.workout,_that.clientAvatar);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TodayWorkout implements TodayWorkout {
  const _TodayWorkout({required this.clientId, required this.clientName, required this.workout, this.clientAvatar});
  factory _TodayWorkout.fromJson(Map<String, dynamic> json) => _$TodayWorkoutFromJson(json);

@override final  String clientId;
@override final  String clientName;
@override final  ClientWorkoutSummary workout;
@override final  String? clientAvatar;

/// Create a copy of TodayWorkout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodayWorkoutCopyWith<_TodayWorkout> get copyWith => __$TodayWorkoutCopyWithImpl<_TodayWorkout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TodayWorkoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodayWorkout&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.workout, workout) || other.workout == workout)&&(identical(other.clientAvatar, clientAvatar) || other.clientAvatar == clientAvatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clientId,clientName,workout,clientAvatar);
}

@override
String toString() {
    return 'TodayWorkout(clientId: $clientId, clientName: $clientName, workout: $workout, clientAvatar: $clientAvatar)';
}


}

/// @nodoc
abstract mixin class _$TodayWorkoutCopyWith<$Res> implements $TodayWorkoutCopyWith<$Res> {
  factory _$TodayWorkoutCopyWith(_TodayWorkout value, $Res Function(_TodayWorkout) _then) = __$TodayWorkoutCopyWithImpl;
@override @useResult
$Res call({
 String clientId, String clientName, ClientWorkoutSummary workout, String? clientAvatar
});


@override $ClientWorkoutSummaryCopyWith<$Res> get workout;

}
/// @nodoc
class __$TodayWorkoutCopyWithImpl<$Res>
    implements _$TodayWorkoutCopyWith<$Res> {
  __$TodayWorkoutCopyWithImpl(this._self, this._then);

  final _TodayWorkout _self;
  final $Res Function(_TodayWorkout) _then;

/// Create a copy of TodayWorkout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? clientName = null,Object? workout = null,Object? clientAvatar = freezed,}) {
  return _then(_TodayWorkout(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,clientName: null == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String,workout: null == workout ? _self.workout : workout // ignore: cast_nullable_to_non_nullable
as ClientWorkoutSummary,clientAvatar: freezed == clientAvatar ? _self.clientAvatar : clientAvatar // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TodayWorkout
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<$Res> get workout {
  
  return $ClientWorkoutSummaryCopyWith<$Res>(_self.workout, (value) {
    return _then(_self.copyWith(workout: value));
  });
}
}

// dart format on
