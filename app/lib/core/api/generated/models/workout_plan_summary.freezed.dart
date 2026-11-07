// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_plan_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkoutPlanSummary {

 String get id; String get name; String? get description; int get weeks; int get workoutCount; DateTime get updatedAt;
/// Create a copy of WorkoutPlanSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutPlanSummaryCopyWith<WorkoutPlanSummary> get copyWith => _$WorkoutPlanSummaryCopyWithImpl<WorkoutPlanSummary>(this as WorkoutPlanSummary, _$identity);

  /// Serializes this WorkoutPlanSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutPlanSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutPlanSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.weeks, _this.weeks) || other.weeks == _this.weeks)&&(identical(other.workoutCount, _this.workoutCount) || other.workoutCount == _this.workoutCount)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutPlanSummary;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.weeks,_this.workoutCount,_this.updatedAt);
}

@override
String toString() {
  final _this = this as WorkoutPlanSummary;
  return 'WorkoutPlanSummary(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, weeks: ${_this.weeks}, workoutCount: ${_this.workoutCount}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $WorkoutPlanSummaryCopyWith<$Res>  {
  factory $WorkoutPlanSummaryCopyWith(WorkoutPlanSummary value, $Res Function(WorkoutPlanSummary) _then) = _$WorkoutPlanSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, int weeks, int workoutCount, DateTime updatedAt
});




}
/// @nodoc
class _$WorkoutPlanSummaryCopyWithImpl<$Res>
    implements $WorkoutPlanSummaryCopyWith<$Res> {
  _$WorkoutPlanSummaryCopyWithImpl(this._self, this._then);

  final WorkoutPlanSummary _self;
  final $Res Function(WorkoutPlanSummary) _then;

/// Create a copy of WorkoutPlanSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? weeks = null,Object? workoutCount = null,Object? updatedAt = null,}) {
  return _then(WorkoutPlanSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as int,workoutCount: null == workoutCount ? _self.workoutCount : workoutCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutPlanSummary].
extension WorkoutPlanSummaryPatterns on WorkoutPlanSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutPlanSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutPlanSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutPlanSummary value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutPlanSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutPlanSummary value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutPlanSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int weeks,  int workoutCount,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutPlanSummary() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.weeks,_that.workoutCount,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int weeks,  int workoutCount,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _WorkoutPlanSummary():
return $default(_that.id,_that.name,_that.description,_that.weeks,_that.workoutCount,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  int weeks,  int workoutCount,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutPlanSummary() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.weeks,_that.workoutCount,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutPlanSummary implements WorkoutPlanSummary {
  const _WorkoutPlanSummary({required this.id, required this.name, required this.description, required this.weeks, required this.workoutCount, required this.updatedAt});
  factory _WorkoutPlanSummary.fromJson(Map<String, dynamic> json) => _$WorkoutPlanSummaryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  int weeks;
@override final  int workoutCount;
@override final  DateTime updatedAt;

/// Create a copy of WorkoutPlanSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutPlanSummaryCopyWith<_WorkoutPlanSummary> get copyWith => __$WorkoutPlanSummaryCopyWithImpl<_WorkoutPlanSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutPlanSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutPlanSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.weeks, weeks) || other.weeks == weeks)&&(identical(other.workoutCount, workoutCount) || other.workoutCount == workoutCount)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,weeks,workoutCount,updatedAt);
}

@override
String toString() {
    return 'WorkoutPlanSummary(id: $id, name: $name, description: $description, weeks: $weeks, workoutCount: $workoutCount, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$WorkoutPlanSummaryCopyWith<$Res> implements $WorkoutPlanSummaryCopyWith<$Res> {
  factory _$WorkoutPlanSummaryCopyWith(_WorkoutPlanSummary value, $Res Function(_WorkoutPlanSummary) _then) = __$WorkoutPlanSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, int weeks, int workoutCount, DateTime updatedAt
});




}
/// @nodoc
class __$WorkoutPlanSummaryCopyWithImpl<$Res>
    implements _$WorkoutPlanSummaryCopyWith<$Res> {
  __$WorkoutPlanSummaryCopyWithImpl(this._self, this._then);

  final _WorkoutPlanSummary _self;
  final $Res Function(_WorkoutPlanSummary) _then;

/// Create a copy of WorkoutPlanSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? weeks = null,Object? workoutCount = null,Object? updatedAt = null,}) {
  return _then(_WorkoutPlanSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as int,workoutCount: null == workoutCount ? _self.workoutCount : workoutCount // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
