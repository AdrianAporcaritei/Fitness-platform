// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assign_meal_plan_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AssignMealPlanRequest {

 String get clientId;/// Not before the client's today.
 DateTime get startDate; int get lengthDays;
/// Create a copy of AssignMealPlanRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssignMealPlanRequestCopyWith<AssignMealPlanRequest> get copyWith => _$AssignMealPlanRequestCopyWithImpl<AssignMealPlanRequest>(this as AssignMealPlanRequest, _$identity);

  /// Serializes this AssignMealPlanRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssignMealPlanRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssignMealPlanRequest&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.lengthDays, _this.lengthDays) || other.lengthDays == _this.lengthDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssignMealPlanRequest;
  return Object.hash(runtimeType,_this.clientId,_this.startDate,_this.lengthDays);
}

@override
String toString() {
  final _this = this as AssignMealPlanRequest;
  return 'AssignMealPlanRequest(clientId: ${_this.clientId}, startDate: ${_this.startDate}, lengthDays: ${_this.lengthDays})';
}


}

/// @nodoc
abstract mixin class $AssignMealPlanRequestCopyWith<$Res>  {
  factory $AssignMealPlanRequestCopyWith(AssignMealPlanRequest value, $Res Function(AssignMealPlanRequest) _then) = _$AssignMealPlanRequestCopyWithImpl;
@useResult
$Res call({
 String clientId, DateTime startDate, int lengthDays
});




}
/// @nodoc
class _$AssignMealPlanRequestCopyWithImpl<$Res>
    implements $AssignMealPlanRequestCopyWith<$Res> {
  _$AssignMealPlanRequestCopyWithImpl(this._self, this._then);

  final AssignMealPlanRequest _self;
  final $Res Function(AssignMealPlanRequest) _then;

/// Create a copy of AssignMealPlanRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = null,Object? startDate = null,Object? lengthDays = null,}) {
  return _then(AssignMealPlanRequest(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,lengthDays: null == lengthDays ? _self.lengthDays : lengthDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AssignMealPlanRequest].
extension AssignMealPlanRequestPatterns on AssignMealPlanRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssignMealPlanRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssignMealPlanRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssignMealPlanRequest value)  $default,){
final _that = this;
switch (_that) {
case _AssignMealPlanRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssignMealPlanRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AssignMealPlanRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientId,  DateTime startDate,  int lengthDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssignMealPlanRequest() when $default != null:
return $default(_that.clientId,_that.startDate,_that.lengthDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientId,  DateTime startDate,  int lengthDays)  $default,) {final _that = this;
switch (_that) {
case _AssignMealPlanRequest():
return $default(_that.clientId,_that.startDate,_that.lengthDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientId,  DateTime startDate,  int lengthDays)?  $default,) {final _that = this;
switch (_that) {
case _AssignMealPlanRequest() when $default != null:
return $default(_that.clientId,_that.startDate,_that.lengthDays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssignMealPlanRequest implements AssignMealPlanRequest {
  const _AssignMealPlanRequest({required this.clientId, required this.startDate, required this.lengthDays});
  factory _AssignMealPlanRequest.fromJson(Map<String, dynamic> json) => _$AssignMealPlanRequestFromJson(json);

@override final  String clientId;
/// Not before the client's today.
@override final  DateTime startDate;
@override final  int lengthDays;

/// Create a copy of AssignMealPlanRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssignMealPlanRequestCopyWith<_AssignMealPlanRequest> get copyWith => __$AssignMealPlanRequestCopyWithImpl<_AssignMealPlanRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssignMealPlanRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssignMealPlanRequest&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.lengthDays, lengthDays) || other.lengthDays == lengthDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clientId,startDate,lengthDays);
}

@override
String toString() {
    return 'AssignMealPlanRequest(clientId: $clientId, startDate: $startDate, lengthDays: $lengthDays)';
}


}

/// @nodoc
abstract mixin class _$AssignMealPlanRequestCopyWith<$Res> implements $AssignMealPlanRequestCopyWith<$Res> {
  factory _$AssignMealPlanRequestCopyWith(_AssignMealPlanRequest value, $Res Function(_AssignMealPlanRequest) _then) = __$AssignMealPlanRequestCopyWithImpl;
@override @useResult
$Res call({
 String clientId, DateTime startDate, int lengthDays
});




}
/// @nodoc
class __$AssignMealPlanRequestCopyWithImpl<$Res>
    implements _$AssignMealPlanRequestCopyWith<$Res> {
  __$AssignMealPlanRequestCopyWithImpl(this._self, this._then);

  final _AssignMealPlanRequest _self;
  final $Res Function(_AssignMealPlanRequest) _then;

/// Create a copy of AssignMealPlanRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = null,Object? startDate = null,Object? lengthDays = null,}) {
  return _then(_AssignMealPlanRequest(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,lengthDays: null == lengthDays ? _self.lengthDays : lengthDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
