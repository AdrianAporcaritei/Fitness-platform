// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'close_goal_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CloseGoalRequest {

 GoalStatus get status;
/// Create a copy of CloseGoalRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CloseGoalRequestCopyWith<CloseGoalRequest> get copyWith => _$CloseGoalRequestCopyWithImpl<CloseGoalRequest>(this as CloseGoalRequest, _$identity);

  /// Serializes this CloseGoalRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CloseGoalRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CloseGoalRequest&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CloseGoalRequest;
  return Object.hash(runtimeType,_this.status);
}

@override
String toString() {
  final _this = this as CloseGoalRequest;
  return 'CloseGoalRequest(status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $CloseGoalRequestCopyWith<$Res>  {
  factory $CloseGoalRequestCopyWith(CloseGoalRequest value, $Res Function(CloseGoalRequest) _then) = _$CloseGoalRequestCopyWithImpl;
@useResult
$Res call({
 GoalStatus status
});




}
/// @nodoc
class _$CloseGoalRequestCopyWithImpl<$Res>
    implements $CloseGoalRequestCopyWith<$Res> {
  _$CloseGoalRequestCopyWithImpl(this._self, this._then);

  final CloseGoalRequest _self;
  final $Res Function(CloseGoalRequest) _then;

/// Create a copy of CloseGoalRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,}) {
  return _then(CloseGoalRequest(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GoalStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [CloseGoalRequest].
extension CloseGoalRequestPatterns on CloseGoalRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CloseGoalRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CloseGoalRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CloseGoalRequest value)  $default,){
final _that = this;
switch (_that) {
case _CloseGoalRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CloseGoalRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CloseGoalRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GoalStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CloseGoalRequest() when $default != null:
return $default(_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GoalStatus status)  $default,) {final _that = this;
switch (_that) {
case _CloseGoalRequest():
return $default(_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GoalStatus status)?  $default,) {final _that = this;
switch (_that) {
case _CloseGoalRequest() when $default != null:
return $default(_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CloseGoalRequest implements CloseGoalRequest {
  const _CloseGoalRequest({required this.status});
  factory _CloseGoalRequest.fromJson(Map<String, dynamic> json) => _$CloseGoalRequestFromJson(json);

@override final  GoalStatus status;

/// Create a copy of CloseGoalRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CloseGoalRequestCopyWith<_CloseGoalRequest> get copyWith => __$CloseGoalRequestCopyWithImpl<_CloseGoalRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CloseGoalRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CloseGoalRequest&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status);
}

@override
String toString() {
    return 'CloseGoalRequest(status: $status)';
}


}

/// @nodoc
abstract mixin class _$CloseGoalRequestCopyWith<$Res> implements $CloseGoalRequestCopyWith<$Res> {
  factory _$CloseGoalRequestCopyWith(_CloseGoalRequest value, $Res Function(_CloseGoalRequest) _then) = __$CloseGoalRequestCopyWithImpl;
@override @useResult
$Res call({
 GoalStatus status
});




}
/// @nodoc
class __$CloseGoalRequestCopyWithImpl<$Res>
    implements _$CloseGoalRequestCopyWith<$Res> {
  __$CloseGoalRequestCopyWithImpl(this._self, this._then);

  final _CloseGoalRequest _self;
  final $Res Function(_CloseGoalRequest) _then;

/// Create a copy of CloseGoalRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,}) {
  return _then(_CloseGoalRequest(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GoalStatus,
  ));
}


}

// dart format on
