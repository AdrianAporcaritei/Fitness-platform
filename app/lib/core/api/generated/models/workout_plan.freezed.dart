// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkoutPlan {

 String get id; String get name; String? get description; int get weeks; DateTime get createdAt; DateTime get updatedAt;/// Ordered by dayIndex, then createdAt, then id.
 List<PlanWorkoutSummary> get workouts;/// The client of a client plan; null on a template.
 String? get clientId; String? get clientFirstName; String? get clientLastName;/// First day (a Monday) of a client plan; null on a template.
 DateTime? get startDate;/// startDate + weeks * 7 - 1 (a Sunday); null on a template. Computed, unchanged when the plan is ended.
 DateTime? get endDate; WorkoutPlanStatus? get status;/// The template the client plan was copied from; null on a template, or when that template was deleted.
 String? get sourceTemplateId;/// The coach-client relationship of a client plan; null on a template.
 CurrentRelationshipStatus? get relationshipStatus;
/// Create a copy of WorkoutPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutPlanCopyWith<WorkoutPlan> get copyWith => _$WorkoutPlanCopyWithImpl<WorkoutPlan>(this as WorkoutPlan, _$identity);

  /// Serializes this WorkoutPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkoutPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutPlan&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.weeks, _this.weeks) || other.weeks == _this.weeks)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.workouts, _this.workouts)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.clientFirstName, _this.clientFirstName) || other.clientFirstName == _this.clientFirstName)&&(identical(other.clientLastName, _this.clientLastName) || other.clientLastName == _this.clientLastName)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sourceTemplateId, _this.sourceTemplateId) || other.sourceTemplateId == _this.sourceTemplateId)&&(identical(other.relationshipStatus, _this.relationshipStatus) || other.relationshipStatus == _this.relationshipStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkoutPlan;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.weeks,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.workouts),_this.clientId,_this.clientFirstName,_this.clientLastName,_this.startDate,_this.endDate,_this.status,_this.sourceTemplateId,_this.relationshipStatus);
}

@override
String toString() {
  final _this = this as WorkoutPlan;
  return 'WorkoutPlan(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, weeks: ${_this.weeks}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, workouts: ${_this.workouts}, clientId: ${_this.clientId}, clientFirstName: ${_this.clientFirstName}, clientLastName: ${_this.clientLastName}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, status: ${_this.status}, sourceTemplateId: ${_this.sourceTemplateId}, relationshipStatus: ${_this.relationshipStatus})';
}


}

/// @nodoc
abstract mixin class $WorkoutPlanCopyWith<$Res>  {
  factory $WorkoutPlanCopyWith(WorkoutPlan value, $Res Function(WorkoutPlan) _then) = _$WorkoutPlanCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, int weeks, DateTime createdAt, DateTime updatedAt, List<PlanWorkoutSummary> workouts, String? clientId, String? clientFirstName, String? clientLastName, DateTime? startDate, DateTime? endDate, WorkoutPlanStatus? status, String? sourceTemplateId, CurrentRelationshipStatus? relationshipStatus
});




}
/// @nodoc
class _$WorkoutPlanCopyWithImpl<$Res>
    implements $WorkoutPlanCopyWith<$Res> {
  _$WorkoutPlanCopyWithImpl(this._self, this._then);

  final WorkoutPlan _self;
  final $Res Function(WorkoutPlan) _then;

/// Create a copy of WorkoutPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? weeks = null,Object? createdAt = null,Object? updatedAt = null,Object? workouts = null,Object? clientId = freezed,Object? clientFirstName = freezed,Object? clientLastName = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? status = freezed,Object? sourceTemplateId = freezed,Object? relationshipStatus = freezed,}) {
  return _then(WorkoutPlan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,workouts: null == workouts ? _self.workouts : workouts // ignore: cast_nullable_to_non_nullable
as List<PlanWorkoutSummary>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,clientFirstName: freezed == clientFirstName ? _self.clientFirstName : clientFirstName // ignore: cast_nullable_to_non_nullable
as String?,clientLastName: freezed == clientLastName ? _self.clientLastName : clientLastName // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutPlanStatus?,sourceTemplateId: freezed == sourceTemplateId ? _self.sourceTemplateId : sourceTemplateId // ignore: cast_nullable_to_non_nullable
as String?,relationshipStatus: freezed == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as CurrentRelationshipStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutPlan].
extension WorkoutPlanPatterns on WorkoutPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutPlan value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutPlan value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int weeks,  DateTime createdAt,  DateTime updatedAt,  List<PlanWorkoutSummary> workouts,  String? clientId,  String? clientFirstName,  String? clientLastName,  DateTime? startDate,  DateTime? endDate,  WorkoutPlanStatus? status,  String? sourceTemplateId,  CurrentRelationshipStatus? relationshipStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutPlan() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.weeks,_that.createdAt,_that.updatedAt,_that.workouts,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.startDate,_that.endDate,_that.status,_that.sourceTemplateId,_that.relationshipStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int weeks,  DateTime createdAt,  DateTime updatedAt,  List<PlanWorkoutSummary> workouts,  String? clientId,  String? clientFirstName,  String? clientLastName,  DateTime? startDate,  DateTime? endDate,  WorkoutPlanStatus? status,  String? sourceTemplateId,  CurrentRelationshipStatus? relationshipStatus)  $default,) {final _that = this;
switch (_that) {
case _WorkoutPlan():
return $default(_that.id,_that.name,_that.description,_that.weeks,_that.createdAt,_that.updatedAt,_that.workouts,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.startDate,_that.endDate,_that.status,_that.sourceTemplateId,_that.relationshipStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  int weeks,  DateTime createdAt,  DateTime updatedAt,  List<PlanWorkoutSummary> workouts,  String? clientId,  String? clientFirstName,  String? clientLastName,  DateTime? startDate,  DateTime? endDate,  WorkoutPlanStatus? status,  String? sourceTemplateId,  CurrentRelationshipStatus? relationshipStatus)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutPlan() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.weeks,_that.createdAt,_that.updatedAt,_that.workouts,_that.clientId,_that.clientFirstName,_that.clientLastName,_that.startDate,_that.endDate,_that.status,_that.sourceTemplateId,_that.relationshipStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkoutPlan implements WorkoutPlan {
  const _WorkoutPlan({required this.id, required this.name, required this.description, required this.weeks, required this.createdAt, required this.updatedAt, required  List<PlanWorkoutSummary> workouts, required this.clientId, required this.clientFirstName, required this.clientLastName, required this.startDate, required this.endDate, required this.status, required this.sourceTemplateId, required this.relationshipStatus}): _workouts = workouts;
  factory _WorkoutPlan.fromJson(Map<String, dynamic> json) => _$WorkoutPlanFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  int weeks;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
/// Ordered by dayIndex, then createdAt, then id.
 final  List<PlanWorkoutSummary> _workouts;
/// Ordered by dayIndex, then createdAt, then id.
@override List<PlanWorkoutSummary> get workouts {
  if (_workouts is EqualUnmodifiableListView) return _workouts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_workouts);
}

/// The client of a client plan; null on a template.
@override final  String? clientId;
@override final  String? clientFirstName;
@override final  String? clientLastName;
/// First day (a Monday) of a client plan; null on a template.
@override final  DateTime? startDate;
/// startDate + weeks * 7 - 1 (a Sunday); null on a template. Computed, unchanged when the plan is ended.
@override final  DateTime? endDate;
@override final  WorkoutPlanStatus? status;
/// The template the client plan was copied from; null on a template, or when that template was deleted.
@override final  String? sourceTemplateId;
/// The coach-client relationship of a client plan; null on a template.
@override final  CurrentRelationshipStatus? relationshipStatus;

/// Create a copy of WorkoutPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutPlanCopyWith<_WorkoutPlan> get copyWith => __$WorkoutPlanCopyWithImpl<_WorkoutPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkoutPlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutPlan&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.weeks, weeks) || other.weeks == weeks)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.workouts, _workouts)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientFirstName, clientFirstName) || other.clientFirstName == clientFirstName)&&(identical(other.clientLastName, clientLastName) || other.clientLastName == clientLastName)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.sourceTemplateId, sourceTemplateId) || other.sourceTemplateId == sourceTemplateId)&&(identical(other.relationshipStatus, relationshipStatus) || other.relationshipStatus == relationshipStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,weeks,createdAt,updatedAt,const DeepCollectionEquality().hash(_workouts),clientId,clientFirstName,clientLastName,startDate,endDate,status,sourceTemplateId,relationshipStatus);
}

@override
String toString() {
    return 'WorkoutPlan(id: $id, name: $name, description: $description, weeks: $weeks, createdAt: $createdAt, updatedAt: $updatedAt, workouts: $workouts, clientId: $clientId, clientFirstName: $clientFirstName, clientLastName: $clientLastName, startDate: $startDate, endDate: $endDate, status: $status, sourceTemplateId: $sourceTemplateId, relationshipStatus: $relationshipStatus)';
}


}

/// @nodoc
abstract mixin class _$WorkoutPlanCopyWith<$Res> implements $WorkoutPlanCopyWith<$Res> {
  factory _$WorkoutPlanCopyWith(_WorkoutPlan value, $Res Function(_WorkoutPlan) _then) = __$WorkoutPlanCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, int weeks, DateTime createdAt, DateTime updatedAt, List<PlanWorkoutSummary> workouts, String? clientId, String? clientFirstName, String? clientLastName, DateTime? startDate, DateTime? endDate, WorkoutPlanStatus? status, String? sourceTemplateId, CurrentRelationshipStatus? relationshipStatus
});




}
/// @nodoc
class __$WorkoutPlanCopyWithImpl<$Res>
    implements _$WorkoutPlanCopyWith<$Res> {
  __$WorkoutPlanCopyWithImpl(this._self, this._then);

  final _WorkoutPlan _self;
  final $Res Function(_WorkoutPlan) _then;

/// Create a copy of WorkoutPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? weeks = null,Object? createdAt = null,Object? updatedAt = null,Object? workouts = null,Object? clientId = freezed,Object? clientFirstName = freezed,Object? clientLastName = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? status = freezed,Object? sourceTemplateId = freezed,Object? relationshipStatus = freezed,}) {
  return _then(_WorkoutPlan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,weeks: null == weeks ? _self.weeks : weeks // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,workouts: null == workouts ? _self._workouts : workouts // ignore: cast_nullable_to_non_nullable
as List<PlanWorkoutSummary>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,clientFirstName: freezed == clientFirstName ? _self.clientFirstName : clientFirstName // ignore: cast_nullable_to_non_nullable
as String?,clientLastName: freezed == clientLastName ? _self.clientLastName : clientLastName // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkoutPlanStatus?,sourceTemplateId: freezed == sourceTemplateId ? _self.sourceTemplateId : sourceTemplateId // ignore: cast_nullable_to_non_nullable
as String?,relationshipStatus: freezed == relationshipStatus ? _self.relationshipStatus : relationshipStatus // ignore: cast_nullable_to_non_nullable
as CurrentRelationshipStatus?,
  ));
}


}

// dart format on
