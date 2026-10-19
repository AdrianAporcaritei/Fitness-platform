// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'save_goal_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SaveGoalRequest {

 GoalType get type;/// Trimmed; blank is stored as null. Required for a CUSTOM goal.
 String? get description; num? get startValue; num? get targetValue;/// startValue, targetValue and unit must be all set or all null.
 GoalUnit? get unit; DateTime? get targetDate;
/// Create a copy of SaveGoalRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaveGoalRequestCopyWith<SaveGoalRequest> get copyWith => _$SaveGoalRequestCopyWithImpl<SaveGoalRequest>(this as SaveGoalRequest, _$identity);

  /// Serializes this SaveGoalRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SaveGoalRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaveGoalRequest&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.startValue, _this.startValue) || other.startValue == _this.startValue)&&(identical(other.targetValue, _this.targetValue) || other.targetValue == _this.targetValue)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.targetDate, _this.targetDate) || other.targetDate == _this.targetDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SaveGoalRequest;
  return Object.hash(runtimeType,_this.type,_this.description,_this.startValue,_this.targetValue,_this.unit,_this.targetDate);
}

@override
String toString() {
  final _this = this as SaveGoalRequest;
  return 'SaveGoalRequest(type: ${_this.type}, description: ${_this.description}, startValue: ${_this.startValue}, targetValue: ${_this.targetValue}, unit: ${_this.unit}, targetDate: ${_this.targetDate})';
}


}

/// @nodoc
abstract mixin class $SaveGoalRequestCopyWith<$Res>  {
  factory $SaveGoalRequestCopyWith(SaveGoalRequest value, $Res Function(SaveGoalRequest) _then) = _$SaveGoalRequestCopyWithImpl;
@useResult
$Res call({
 GoalType type, String? description, num? startValue, num? targetValue, GoalUnit? unit, DateTime? targetDate
});




}
/// @nodoc
class _$SaveGoalRequestCopyWithImpl<$Res>
    implements $SaveGoalRequestCopyWith<$Res> {
  _$SaveGoalRequestCopyWithImpl(this._self, this._then);

  final SaveGoalRequest _self;
  final $Res Function(SaveGoalRequest) _then;

/// Create a copy of SaveGoalRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? description = freezed,Object? startValue = freezed,Object? targetValue = freezed,Object? unit = freezed,Object? targetDate = freezed,}) {
  return _then(SaveGoalRequest(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GoalType,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startValue: freezed == startValue ? _self.startValue : startValue // ignore: cast_nullable_to_non_nullable
as num?,targetValue: freezed == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as num?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as GoalUnit?,targetDate: freezed == targetDate ? _self.targetDate : targetDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SaveGoalRequest].
extension SaveGoalRequestPatterns on SaveGoalRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SaveGoalRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SaveGoalRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SaveGoalRequest value)  $default,){
final _that = this;
switch (_that) {
case _SaveGoalRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SaveGoalRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SaveGoalRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GoalType type,  String? description,  num? startValue,  num? targetValue,  GoalUnit? unit,  DateTime? targetDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SaveGoalRequest() when $default != null:
return $default(_that.type,_that.description,_that.startValue,_that.targetValue,_that.unit,_that.targetDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GoalType type,  String? description,  num? startValue,  num? targetValue,  GoalUnit? unit,  DateTime? targetDate)  $default,) {final _that = this;
switch (_that) {
case _SaveGoalRequest():
return $default(_that.type,_that.description,_that.startValue,_that.targetValue,_that.unit,_that.targetDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GoalType type,  String? description,  num? startValue,  num? targetValue,  GoalUnit? unit,  DateTime? targetDate)?  $default,) {final _that = this;
switch (_that) {
case _SaveGoalRequest() when $default != null:
return $default(_that.type,_that.description,_that.startValue,_that.targetValue,_that.unit,_that.targetDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SaveGoalRequest implements SaveGoalRequest {
  const _SaveGoalRequest({required this.type, this.description, this.startValue, this.targetValue, this.unit, this.targetDate});
  factory _SaveGoalRequest.fromJson(Map<String, dynamic> json) => _$SaveGoalRequestFromJson(json);

@override final  GoalType type;
/// Trimmed; blank is stored as null. Required for a CUSTOM goal.
@override final  String? description;
@override final  num? startValue;
@override final  num? targetValue;
/// startValue, targetValue and unit must be all set or all null.
@override final  GoalUnit? unit;
@override final  DateTime? targetDate;

/// Create a copy of SaveGoalRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaveGoalRequestCopyWith<_SaveGoalRequest> get copyWith => __$SaveGoalRequestCopyWithImpl<_SaveGoalRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaveGoalRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaveGoalRequest&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.startValue, startValue) || other.startValue == startValue)&&(identical(other.targetValue, targetValue) || other.targetValue == targetValue)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.targetDate, targetDate) || other.targetDate == targetDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,description,startValue,targetValue,unit,targetDate);
}

@override
String toString() {
    return 'SaveGoalRequest(type: $type, description: $description, startValue: $startValue, targetValue: $targetValue, unit: $unit, targetDate: $targetDate)';
}


}

/// @nodoc
abstract mixin class _$SaveGoalRequestCopyWith<$Res> implements $SaveGoalRequestCopyWith<$Res> {
  factory _$SaveGoalRequestCopyWith(_SaveGoalRequest value, $Res Function(_SaveGoalRequest) _then) = __$SaveGoalRequestCopyWithImpl;
@override @useResult
$Res call({
 GoalType type, String? description, num? startValue, num? targetValue, GoalUnit? unit, DateTime? targetDate
});




}
/// @nodoc
class __$SaveGoalRequestCopyWithImpl<$Res>
    implements _$SaveGoalRequestCopyWith<$Res> {
  __$SaveGoalRequestCopyWithImpl(this._self, this._then);

  final _SaveGoalRequest _self;
  final $Res Function(_SaveGoalRequest) _then;

/// Create a copy of SaveGoalRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? description = freezed,Object? startValue = freezed,Object? targetValue = freezed,Object? unit = freezed,Object? targetDate = freezed,}) {
  return _then(_SaveGoalRequest(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GoalType,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startValue: freezed == startValue ? _self.startValue : startValue // ignore: cast_nullable_to_non_nullable
as num?,targetValue: freezed == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as num?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as GoalUnit?,targetDate: freezed == targetDate ? _self.targetDate : targetDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
