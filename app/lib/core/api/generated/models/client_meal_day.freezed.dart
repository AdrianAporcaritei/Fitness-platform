// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_meal_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientMealDay {

 DateTime get date;/// The client's today.
 DateTime get today; String get planId; String get planName; ClientMealDayPlanStatus get planStatus;/// Zero-based, startDate + dayIndex = date.
 int get dayIndex; String? get notes;/// Whether the caller can edit this day now (write access, own plan, and inside the edit window).
 bool get editable; List<Meal> get meals; Nutrients get totals;/// The nutrition target in force on `date`; null when none covers it.
 DayTarget? get target;
/// Create a copy of ClientMealDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientMealDayCopyWith<ClientMealDay> get copyWith => _$ClientMealDayCopyWithImpl<ClientMealDay>(this as ClientMealDay, _$identity);

  /// Serializes this ClientMealDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientMealDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientMealDay&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.planId, _this.planId) || other.planId == _this.planId)&&(identical(other.planName, _this.planName) || other.planName == _this.planName)&&(identical(other.planStatus, _this.planStatus) || other.planStatus == _this.planStatus)&&(identical(other.dayIndex, _this.dayIndex) || other.dayIndex == _this.dayIndex)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.editable, _this.editable) || other.editable == _this.editable)&&const DeepCollectionEquality().equals(other.meals, _this.meals)&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&(identical(other.target, _this.target) || other.target == _this.target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientMealDay;
  return Object.hash(runtimeType,_this.date,_this.today,_this.planId,_this.planName,_this.planStatus,_this.dayIndex,_this.notes,_this.editable,const DeepCollectionEquality().hash(_this.meals),_this.totals,_this.target);
}

@override
String toString() {
  final _this = this as ClientMealDay;
  return 'ClientMealDay(date: ${_this.date}, today: ${_this.today}, planId: ${_this.planId}, planName: ${_this.planName}, planStatus: ${_this.planStatus}, dayIndex: ${_this.dayIndex}, notes: ${_this.notes}, editable: ${_this.editable}, meals: ${_this.meals}, totals: ${_this.totals}, target: ${_this.target})';
}


}

/// @nodoc
abstract mixin class $ClientMealDayCopyWith<$Res>  {
  factory $ClientMealDayCopyWith(ClientMealDay value, $Res Function(ClientMealDay) _then) = _$ClientMealDayCopyWithImpl;
@useResult
$Res call({
 DateTime date, DateTime today, String planId, String planName, ClientMealDayPlanStatus planStatus, int dayIndex, String? notes, bool editable, List<Meal> meals, Nutrients totals, DayTarget? target
});


$NutrientsCopyWith<$Res> get totals;$DayTargetCopyWith<$Res>? get target;

}
/// @nodoc
class _$ClientMealDayCopyWithImpl<$Res>
    implements $ClientMealDayCopyWith<$Res> {
  _$ClientMealDayCopyWithImpl(this._self, this._then);

  final ClientMealDay _self;
  final $Res Function(ClientMealDay) _then;

/// Create a copy of ClientMealDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? today = null,Object? planId = null,Object? planName = null,Object? planStatus = null,Object? dayIndex = null,Object? notes = freezed,Object? editable = null,Object? meals = null,Object? totals = null,Object? target = freezed,}) {
  return _then(ClientMealDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,planStatus: null == planStatus ? _self.planStatus : planStatus // ignore: cast_nullable_to_non_nullable
as ClientMealDayPlanStatus,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,editable: null == editable ? _self.editable : editable // ignore: cast_nullable_to_non_nullable
as bool,meals: null == meals ? _self.meals : meals // ignore: cast_nullable_to_non_nullable
as List<Meal>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Nutrients,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as DayTarget?,
  ));
}
/// Create a copy of ClientMealDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get totals {
  
  return $NutrientsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of ClientMealDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayTargetCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $DayTargetCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClientMealDay].
extension ClientMealDayPatterns on ClientMealDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientMealDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientMealDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientMealDay value)  $default,){
final _that = this;
switch (_that) {
case _ClientMealDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientMealDay value)?  $default,){
final _that = this;
switch (_that) {
case _ClientMealDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  DateTime today,  String planId,  String planName,  ClientMealDayPlanStatus planStatus,  int dayIndex,  String? notes,  bool editable,  List<Meal> meals,  Nutrients totals,  DayTarget? target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientMealDay() when $default != null:
return $default(_that.date,_that.today,_that.planId,_that.planName,_that.planStatus,_that.dayIndex,_that.notes,_that.editable,_that.meals,_that.totals,_that.target);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  DateTime today,  String planId,  String planName,  ClientMealDayPlanStatus planStatus,  int dayIndex,  String? notes,  bool editable,  List<Meal> meals,  Nutrients totals,  DayTarget? target)  $default,) {final _that = this;
switch (_that) {
case _ClientMealDay():
return $default(_that.date,_that.today,_that.planId,_that.planName,_that.planStatus,_that.dayIndex,_that.notes,_that.editable,_that.meals,_that.totals,_that.target);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  DateTime today,  String planId,  String planName,  ClientMealDayPlanStatus planStatus,  int dayIndex,  String? notes,  bool editable,  List<Meal> meals,  Nutrients totals,  DayTarget? target)?  $default,) {final _that = this;
switch (_that) {
case _ClientMealDay() when $default != null:
return $default(_that.date,_that.today,_that.planId,_that.planName,_that.planStatus,_that.dayIndex,_that.notes,_that.editable,_that.meals,_that.totals,_that.target);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientMealDay implements ClientMealDay {
  const _ClientMealDay({required this.date, required this.today, required this.planId, required this.planName, required this.planStatus, required this.dayIndex, required this.notes, required this.editable, required  List<Meal> meals, required this.totals, this.target}): _meals = meals;
  factory _ClientMealDay.fromJson(Map<String, dynamic> json) => _$ClientMealDayFromJson(json);

@override final  DateTime date;
/// The client's today.
@override final  DateTime today;
@override final  String planId;
@override final  String planName;
@override final  ClientMealDayPlanStatus planStatus;
/// Zero-based, startDate + dayIndex = date.
@override final  int dayIndex;
@override final  String? notes;
/// Whether the caller can edit this day now (write access, own plan, and inside the edit window).
@override final  bool editable;
 final  List<Meal> _meals;
@override List<Meal> get meals {
  if (_meals is EqualUnmodifiableListView) return _meals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_meals);
}

@override final  Nutrients totals;
/// The nutrition target in force on `date`; null when none covers it.
@override final  DayTarget? target;

/// Create a copy of ClientMealDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientMealDayCopyWith<_ClientMealDay> get copyWith => __$ClientMealDayCopyWithImpl<_ClientMealDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientMealDayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientMealDay&&(identical(other.date, date) || other.date == date)&&(identical(other.today, today) || other.today == today)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.planStatus, planStatus) || other.planStatus == planStatus)&&(identical(other.dayIndex, dayIndex) || other.dayIndex == dayIndex)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.editable, editable) || other.editable == editable)&&const DeepCollectionEquality().equals(other.meals, _meals)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.target, target) || other.target == target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,today,planId,planName,planStatus,dayIndex,notes,editable,const DeepCollectionEquality().hash(_meals),totals,target);
}

@override
String toString() {
    return 'ClientMealDay(date: $date, today: $today, planId: $planId, planName: $planName, planStatus: $planStatus, dayIndex: $dayIndex, notes: $notes, editable: $editable, meals: $meals, totals: $totals, target: $target)';
}


}

/// @nodoc
abstract mixin class _$ClientMealDayCopyWith<$Res> implements $ClientMealDayCopyWith<$Res> {
  factory _$ClientMealDayCopyWith(_ClientMealDay value, $Res Function(_ClientMealDay) _then) = __$ClientMealDayCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, DateTime today, String planId, String planName, ClientMealDayPlanStatus planStatus, int dayIndex, String? notes, bool editable, List<Meal> meals, Nutrients totals, DayTarget? target
});


@override $NutrientsCopyWith<$Res> get totals;@override $DayTargetCopyWith<$Res>? get target;

}
/// @nodoc
class __$ClientMealDayCopyWithImpl<$Res>
    implements _$ClientMealDayCopyWith<$Res> {
  __$ClientMealDayCopyWithImpl(this._self, this._then);

  final _ClientMealDay _self;
  final $Res Function(_ClientMealDay) _then;

/// Create a copy of ClientMealDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? today = null,Object? planId = null,Object? planName = null,Object? planStatus = null,Object? dayIndex = null,Object? notes = freezed,Object? editable = null,Object? meals = null,Object? totals = null,Object? target = freezed,}) {
  return _then(_ClientMealDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,planId: null == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,planStatus: null == planStatus ? _self.planStatus : planStatus // ignore: cast_nullable_to_non_nullable
as ClientMealDayPlanStatus,dayIndex: null == dayIndex ? _self.dayIndex : dayIndex // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,editable: null == editable ? _self.editable : editable // ignore: cast_nullable_to_non_nullable
as bool,meals: null == meals ? _self._meals : meals // ignore: cast_nullable_to_non_nullable
as List<Meal>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Nutrients,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as DayTarget?,
  ));
}

/// Create a copy of ClientMealDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get totals {
  
  return $NutrientsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of ClientMealDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DayTargetCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $DayTargetCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}

// dart format on
