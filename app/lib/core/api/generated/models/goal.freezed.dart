// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'goal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Goal {

 String get id; GoalType get type; String? get description; num? get startValue; num? get targetValue; GoalUnit? get unit; DateTime? get targetDate; GoalStatus get status; Author? get setBy; DateTime get createdAt; DateTime get updatedAt; DateTime? get closedAt;/// The caller is the author, has write access and the goal is ACTIVE.
 bool get canEdit;/// The caller has write access and the goal is ACTIVE.
 bool get canChangeStatus;
/// Create a copy of Goal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoalCopyWith<Goal> get copyWith => _$GoalCopyWithImpl<Goal>(this as Goal, _$identity);

  /// Serializes this Goal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Goal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Goal&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.startValue, _this.startValue) || other.startValue == _this.startValue)&&(identical(other.targetValue, _this.targetValue) || other.targetValue == _this.targetValue)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.targetDate, _this.targetDate) || other.targetDate == _this.targetDate)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.setBy, _this.setBy) || other.setBy == _this.setBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.canChangeStatus, _this.canChangeStatus) || other.canChangeStatus == _this.canChangeStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Goal;
  return Object.hash(runtimeType,_this.id,_this.type,_this.description,_this.startValue,_this.targetValue,_this.unit,_this.targetDate,_this.status,_this.setBy,_this.createdAt,_this.updatedAt,_this.closedAt,_this.canEdit,_this.canChangeStatus);
}

@override
String toString() {
  final _this = this as Goal;
  return 'Goal(id: ${_this.id}, type: ${_this.type}, description: ${_this.description}, startValue: ${_this.startValue}, targetValue: ${_this.targetValue}, unit: ${_this.unit}, targetDate: ${_this.targetDate}, status: ${_this.status}, setBy: ${_this.setBy}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, closedAt: ${_this.closedAt}, canEdit: ${_this.canEdit}, canChangeStatus: ${_this.canChangeStatus})';
}


}

/// @nodoc
abstract mixin class $GoalCopyWith<$Res>  {
  factory $GoalCopyWith(Goal value, $Res Function(Goal) _then) = _$GoalCopyWithImpl;
@useResult
$Res call({
 String id, GoalType type, String? description, num? startValue, num? targetValue, GoalUnit? unit, DateTime? targetDate, GoalStatus status, Author? setBy, DateTime createdAt, DateTime updatedAt, DateTime? closedAt, bool canEdit, bool canChangeStatus
});


$AuthorCopyWith<$Res>? get setBy;

}
/// @nodoc
class _$GoalCopyWithImpl<$Res>
    implements $GoalCopyWith<$Res> {
  _$GoalCopyWithImpl(this._self, this._then);

  final Goal _self;
  final $Res Function(Goal) _then;

/// Create a copy of Goal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? description = freezed,Object? startValue = freezed,Object? targetValue = freezed,Object? unit = freezed,Object? targetDate = freezed,Object? status = null,Object? setBy = freezed,Object? createdAt = null,Object? updatedAt = null,Object? closedAt = freezed,Object? canEdit = null,Object? canChangeStatus = null,}) {
  return _then(Goal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GoalType,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startValue: freezed == startValue ? _self.startValue : startValue // ignore: cast_nullable_to_non_nullable
as num?,targetValue: freezed == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as num?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as GoalUnit?,targetDate: freezed == targetDate ? _self.targetDate : targetDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GoalStatus,setBy: freezed == setBy ? _self.setBy : setBy // ignore: cast_nullable_to_non_nullable
as Author?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canChangeStatus: null == canChangeStatus ? _self.canChangeStatus : canChangeStatus // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Goal
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res>? get setBy {
    if (_self.setBy == null) {
    return null;
  }

  return $AuthorCopyWith<$Res>(_self.setBy!, (value) {
    return _then(_self.copyWith(setBy: value));
  });
}
}


/// Adds pattern-matching-related methods to [Goal].
extension GoalPatterns on Goal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Goal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Goal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Goal value)  $default,){
final _that = this;
switch (_that) {
case _Goal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Goal value)?  $default,){
final _that = this;
switch (_that) {
case _Goal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  GoalType type,  String? description,  num? startValue,  num? targetValue,  GoalUnit? unit,  DateTime? targetDate,  GoalStatus status,  Author? setBy,  DateTime createdAt,  DateTime updatedAt,  DateTime? closedAt,  bool canEdit,  bool canChangeStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Goal() when $default != null:
return $default(_that.id,_that.type,_that.description,_that.startValue,_that.targetValue,_that.unit,_that.targetDate,_that.status,_that.setBy,_that.createdAt,_that.updatedAt,_that.closedAt,_that.canEdit,_that.canChangeStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  GoalType type,  String? description,  num? startValue,  num? targetValue,  GoalUnit? unit,  DateTime? targetDate,  GoalStatus status,  Author? setBy,  DateTime createdAt,  DateTime updatedAt,  DateTime? closedAt,  bool canEdit,  bool canChangeStatus)  $default,) {final _that = this;
switch (_that) {
case _Goal():
return $default(_that.id,_that.type,_that.description,_that.startValue,_that.targetValue,_that.unit,_that.targetDate,_that.status,_that.setBy,_that.createdAt,_that.updatedAt,_that.closedAt,_that.canEdit,_that.canChangeStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  GoalType type,  String? description,  num? startValue,  num? targetValue,  GoalUnit? unit,  DateTime? targetDate,  GoalStatus status,  Author? setBy,  DateTime createdAt,  DateTime updatedAt,  DateTime? closedAt,  bool canEdit,  bool canChangeStatus)?  $default,) {final _that = this;
switch (_that) {
case _Goal() when $default != null:
return $default(_that.id,_that.type,_that.description,_that.startValue,_that.targetValue,_that.unit,_that.targetDate,_that.status,_that.setBy,_that.createdAt,_that.updatedAt,_that.closedAt,_that.canEdit,_that.canChangeStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Goal implements Goal {
  const _Goal({required this.id, required this.type, required this.description, required this.startValue, required this.targetValue, required this.unit, required this.targetDate, required this.status, required this.setBy, required this.createdAt, required this.updatedAt, required this.closedAt, required this.canEdit, required this.canChangeStatus});
  factory _Goal.fromJson(Map<String, dynamic> json) => _$GoalFromJson(json);

@override final  String id;
@override final  GoalType type;
@override final  String? description;
@override final  num? startValue;
@override final  num? targetValue;
@override final  GoalUnit? unit;
@override final  DateTime? targetDate;
@override final  GoalStatus status;
@override final  Author? setBy;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? closedAt;
/// The caller is the author, has write access and the goal is ACTIVE.
@override final  bool canEdit;
/// The caller has write access and the goal is ACTIVE.
@override final  bool canChangeStatus;

/// Create a copy of Goal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GoalCopyWith<_Goal> get copyWith => __$GoalCopyWithImpl<_Goal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Goal&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.startValue, startValue) || other.startValue == startValue)&&(identical(other.targetValue, targetValue) || other.targetValue == targetValue)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.targetDate, targetDate) || other.targetDate == targetDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.setBy, setBy) || other.setBy == setBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canChangeStatus, canChangeStatus) || other.canChangeStatus == canChangeStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,description,startValue,targetValue,unit,targetDate,status,setBy,createdAt,updatedAt,closedAt,canEdit,canChangeStatus);
}

@override
String toString() {
    return 'Goal(id: $id, type: $type, description: $description, startValue: $startValue, targetValue: $targetValue, unit: $unit, targetDate: $targetDate, status: $status, setBy: $setBy, createdAt: $createdAt, updatedAt: $updatedAt, closedAt: $closedAt, canEdit: $canEdit, canChangeStatus: $canChangeStatus)';
}


}

/// @nodoc
abstract mixin class _$GoalCopyWith<$Res> implements $GoalCopyWith<$Res> {
  factory _$GoalCopyWith(_Goal value, $Res Function(_Goal) _then) = __$GoalCopyWithImpl;
@override @useResult
$Res call({
 String id, GoalType type, String? description, num? startValue, num? targetValue, GoalUnit? unit, DateTime? targetDate, GoalStatus status, Author? setBy, DateTime createdAt, DateTime updatedAt, DateTime? closedAt, bool canEdit, bool canChangeStatus
});


@override $AuthorCopyWith<$Res>? get setBy;

}
/// @nodoc
class __$GoalCopyWithImpl<$Res>
    implements _$GoalCopyWith<$Res> {
  __$GoalCopyWithImpl(this._self, this._then);

  final _Goal _self;
  final $Res Function(_Goal) _then;

/// Create a copy of Goal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? description = freezed,Object? startValue = freezed,Object? targetValue = freezed,Object? unit = freezed,Object? targetDate = freezed,Object? status = null,Object? setBy = freezed,Object? createdAt = null,Object? updatedAt = null,Object? closedAt = freezed,Object? canEdit = null,Object? canChangeStatus = null,}) {
  return _then(_Goal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GoalType,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,startValue: freezed == startValue ? _self.startValue : startValue // ignore: cast_nullable_to_non_nullable
as num?,targetValue: freezed == targetValue ? _self.targetValue : targetValue // ignore: cast_nullable_to_non_nullable
as num?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as GoalUnit?,targetDate: freezed == targetDate ? _self.targetDate : targetDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GoalStatus,setBy: freezed == setBy ? _self.setBy : setBy // ignore: cast_nullable_to_non_nullable
as Author?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canChangeStatus: null == canChangeStatus ? _self.canChangeStatus : canChangeStatus // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Goal
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res>? get setBy {
    if (_self.setBy == null) {
    return null;
  }

  return $AuthorCopyWith<$Res>(_self.setBy!, (value) {
    return _then(_self.copyWith(setBy: value));
  });
}
}

// dart format on
