// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overview_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OverviewDay {

 Nutrients get eaten;/// The nutrition target in force on `date`; null when none covers it.
 DayTarget? get target;/// On a day with a plan, one entry per plan meal. Without a plan, one per meal type that has diary entries.
 List<OverviewMeal> get meals; OverviewExtras get extras;/// The day's workouts, by start time (untimed last), then creation order. For the client viewer the one in progress is left out (it is `inProgress`); for a coach it is included.
 List<OverviewWorkout> get workouts;/// Missed workouts (PLANNED in the past). Empty unless the viewer is the client and `date` is the client's today.
 List<OverviewWorkout> get missed;
/// Create a copy of OverviewDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverviewDayCopyWith<OverviewDay> get copyWith => _$OverviewDayCopyWithImpl<OverviewDay>(this as OverviewDay, _$identity);

  /// Serializes this OverviewDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverviewDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverviewDay&&(identical(other.eaten, _this.eaten) || other.eaten == _this.eaten)&&(identical(other.target, _this.target) || other.target == _this.target)&&const DeepCollectionEquality().equals(other.meals, _this.meals)&&(identical(other.extras, _this.extras) || other.extras == _this.extras)&&const DeepCollectionEquality().equals(other.workouts, _this.workouts)&&const DeepCollectionEquality().equals(other.missed, _this.missed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverviewDay;
  return Object.hash(runtimeType,_this.eaten,_this.target,const DeepCollectionEquality().hash(_this.meals),_this.extras,const DeepCollectionEquality().hash(_this.workouts),const DeepCollectionEquality().hash(_this.missed));
}

@override
String toString() {
  final _this = this as OverviewDay;
  return 'OverviewDay(eaten: ${_this.eaten}, target: ${_this.target}, meals: ${_this.meals}, extras: ${_this.extras}, workouts: ${_this.workouts}, missed: ${_this.missed})';
}


}

/// @nodoc
abstract mixin class $OverviewDayCopyWith<$Res>  {
  factory $OverviewDayCopyWith(OverviewDay value, $Res Function(OverviewDay) _then) = _$OverviewDayCopyWithImpl;
@useResult
$Res call({
 Nutrients eaten, DayTarget? target, List<OverviewMeal> meals, OverviewExtras extras, List<OverviewWorkout> workouts, List<OverviewWorkout> missed
});


$NutrientsCopyWith<$Res> get eaten;$DayTargetCopyWith<$Res>? get target;$OverviewExtrasCopyWith<$Res> get extras;

}
/// @nodoc
class _$OverviewDayCopyWithImpl<$Res>
    implements $OverviewDayCopyWith<$Res> {
  _$OverviewDayCopyWithImpl(this._self, this._then);

  final OverviewDay _self;
  final $Res Function(OverviewDay) _then;

/// Create a copy of OverviewDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eaten = null,Object? target = freezed,Object? meals = null,Object? extras = null,Object? workouts = null,Object? missed = null,}) {
  return _then(OverviewDay(
eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as Nutrients,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as DayTarget?,meals: null == meals ? _self.meals : meals // ignore: cast_nullable_to_non_nullable
as List<OverviewMeal>,extras: null == extras ? _self.extras : extras // ignore: cast_nullable_to_non_nullable
as OverviewExtras,workouts: null == workouts ? _self.workouts : workouts // ignore: cast_nullable_to_non_nullable
as List<OverviewWorkout>,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as List<OverviewWorkout>,
  ));
}
/// Create a copy of OverviewDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get eaten {
  
  return $NutrientsCopyWith<$Res>(_self.eaten, (value) {
    return _then(_self.copyWith(eaten: value));
  });
}/// Create a copy of OverviewDay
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
}/// Create a copy of OverviewDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewExtrasCopyWith<$Res> get extras {
  
  return $OverviewExtrasCopyWith<$Res>(_self.extras, (value) {
    return _then(_self.copyWith(extras: value));
  });
}
}


/// Adds pattern-matching-related methods to [OverviewDay].
extension OverviewDayPatterns on OverviewDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverviewDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverviewDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverviewDay value)  $default,){
final _that = this;
switch (_that) {
case _OverviewDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverviewDay value)?  $default,){
final _that = this;
switch (_that) {
case _OverviewDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Nutrients eaten,  DayTarget? target,  List<OverviewMeal> meals,  OverviewExtras extras,  List<OverviewWorkout> workouts,  List<OverviewWorkout> missed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverviewDay() when $default != null:
return $default(_that.eaten,_that.target,_that.meals,_that.extras,_that.workouts,_that.missed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Nutrients eaten,  DayTarget? target,  List<OverviewMeal> meals,  OverviewExtras extras,  List<OverviewWorkout> workouts,  List<OverviewWorkout> missed)  $default,) {final _that = this;
switch (_that) {
case _OverviewDay():
return $default(_that.eaten,_that.target,_that.meals,_that.extras,_that.workouts,_that.missed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Nutrients eaten,  DayTarget? target,  List<OverviewMeal> meals,  OverviewExtras extras,  List<OverviewWorkout> workouts,  List<OverviewWorkout> missed)?  $default,) {final _that = this;
switch (_that) {
case _OverviewDay() when $default != null:
return $default(_that.eaten,_that.target,_that.meals,_that.extras,_that.workouts,_that.missed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverviewDay implements OverviewDay {
  const _OverviewDay({required this.eaten, required this.target, required  List<OverviewMeal> meals, required this.extras, required  List<OverviewWorkout> workouts, required  List<OverviewWorkout> missed}): _meals = meals,_workouts = workouts,_missed = missed;
  factory _OverviewDay.fromJson(Map<String, dynamic> json) => _$OverviewDayFromJson(json);

@override final  Nutrients eaten;
/// The nutrition target in force on `date`; null when none covers it.
@override final  DayTarget? target;
/// On a day with a plan, one entry per plan meal. Without a plan, one per meal type that has diary entries.
 final  List<OverviewMeal> _meals;
/// On a day with a plan, one entry per plan meal. Without a plan, one per meal type that has diary entries.
@override List<OverviewMeal> get meals {
  if (_meals is EqualUnmodifiableListView) return _meals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_meals);
}

@override final  OverviewExtras extras;
/// The day's workouts, by start time (untimed last), then creation order. For the client viewer the one in progress is left out (it is `inProgress`); for a coach it is included.
 final  List<OverviewWorkout> _workouts;
/// The day's workouts, by start time (untimed last), then creation order. For the client viewer the one in progress is left out (it is `inProgress`); for a coach it is included.
@override List<OverviewWorkout> get workouts {
  if (_workouts is EqualUnmodifiableListView) return _workouts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_workouts);
}

/// Missed workouts (PLANNED in the past). Empty unless the viewer is the client and `date` is the client's today.
 final  List<OverviewWorkout> _missed;
/// Missed workouts (PLANNED in the past). Empty unless the viewer is the client and `date` is the client's today.
@override List<OverviewWorkout> get missed {
  if (_missed is EqualUnmodifiableListView) return _missed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missed);
}


/// Create a copy of OverviewDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverviewDayCopyWith<_OverviewDay> get copyWith => __$OverviewDayCopyWithImpl<_OverviewDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverviewDayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverviewDay&&(identical(other.eaten, eaten) || other.eaten == eaten)&&(identical(other.target, target) || other.target == target)&&const DeepCollectionEquality().equals(other.meals, _meals)&&(identical(other.extras, extras) || other.extras == extras)&&const DeepCollectionEquality().equals(other.workouts, _workouts)&&const DeepCollectionEquality().equals(other.missed, _missed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eaten,target,const DeepCollectionEquality().hash(_meals),extras,const DeepCollectionEquality().hash(_workouts),const DeepCollectionEquality().hash(_missed));
}

@override
String toString() {
    return 'OverviewDay(eaten: $eaten, target: $target, meals: $meals, extras: $extras, workouts: $workouts, missed: $missed)';
}


}

/// @nodoc
abstract mixin class _$OverviewDayCopyWith<$Res> implements $OverviewDayCopyWith<$Res> {
  factory _$OverviewDayCopyWith(_OverviewDay value, $Res Function(_OverviewDay) _then) = __$OverviewDayCopyWithImpl;
@override @useResult
$Res call({
 Nutrients eaten, DayTarget? target, List<OverviewMeal> meals, OverviewExtras extras, List<OverviewWorkout> workouts, List<OverviewWorkout> missed
});


@override $NutrientsCopyWith<$Res> get eaten;@override $DayTargetCopyWith<$Res>? get target;@override $OverviewExtrasCopyWith<$Res> get extras;

}
/// @nodoc
class __$OverviewDayCopyWithImpl<$Res>
    implements _$OverviewDayCopyWith<$Res> {
  __$OverviewDayCopyWithImpl(this._self, this._then);

  final _OverviewDay _self;
  final $Res Function(_OverviewDay) _then;

/// Create a copy of OverviewDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eaten = null,Object? target = freezed,Object? meals = null,Object? extras = null,Object? workouts = null,Object? missed = null,}) {
  return _then(_OverviewDay(
eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as Nutrients,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as DayTarget?,meals: null == meals ? _self._meals : meals // ignore: cast_nullable_to_non_nullable
as List<OverviewMeal>,extras: null == extras ? _self.extras : extras // ignore: cast_nullable_to_non_nullable
as OverviewExtras,workouts: null == workouts ? _self._workouts : workouts // ignore: cast_nullable_to_non_nullable
as List<OverviewWorkout>,missed: null == missed ? _self._missed : missed // ignore: cast_nullable_to_non_nullable
as List<OverviewWorkout>,
  ));
}

/// Create a copy of OverviewDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get eaten {
  
  return $NutrientsCopyWith<$Res>(_self.eaten, (value) {
    return _then(_self.copyWith(eaten: value));
  });
}/// Create a copy of OverviewDay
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
}/// Create a copy of OverviewDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OverviewExtrasCopyWith<$Res> get extras {
  
  return $OverviewExtrasCopyWith<$Res>(_self.extras, (value) {
    return _then(_self.copyWith(extras: value));
  });
}
}

// dart format on
