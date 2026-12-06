// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_day.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryDay {

 DateTime get date;/// The client's today.
 DateTime get today;/// True when the caller is the client and `today - 7 <= date <= today`.
 bool get loggable;/// True when the caller is the client, the date is loggable, the day has a plan, and the client's current relationship is ACTIVE with that plan's coach.
 bool get mealsTickable;/// The plan day; null when no plan day is visible on that date.
 ClientMealDay? get mealDay;/// Ordered by meal type (BREAKFAST, LUNCH, DINNER, SNACK) then position.
 List<DiaryEntry> get extras; String? get notes; DiaryTotals get totals;/// The nutrition target in force on `date`; null when none covers it.
 DayTarget? get target;
/// Create a copy of DiaryDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryDayCopyWith<DiaryDay> get copyWith => _$DiaryDayCopyWithImpl<DiaryDay>(this as DiaryDay, _$identity);

  /// Serializes this DiaryDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryDay&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.today, _this.today) || other.today == _this.today)&&(identical(other.loggable, _this.loggable) || other.loggable == _this.loggable)&&(identical(other.mealsTickable, _this.mealsTickable) || other.mealsTickable == _this.mealsTickable)&&(identical(other.mealDay, _this.mealDay) || other.mealDay == _this.mealDay)&&const DeepCollectionEquality().equals(other.extras, _this.extras)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&(identical(other.target, _this.target) || other.target == _this.target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryDay;
  return Object.hash(runtimeType,_this.date,_this.today,_this.loggable,_this.mealsTickable,_this.mealDay,const DeepCollectionEquality().hash(_this.extras),_this.notes,_this.totals,_this.target);
}

@override
String toString() {
  final _this = this as DiaryDay;
  return 'DiaryDay(date: ${_this.date}, today: ${_this.today}, loggable: ${_this.loggable}, mealsTickable: ${_this.mealsTickable}, mealDay: ${_this.mealDay}, extras: ${_this.extras}, notes: ${_this.notes}, totals: ${_this.totals}, target: ${_this.target})';
}


}

/// @nodoc
abstract mixin class $DiaryDayCopyWith<$Res>  {
  factory $DiaryDayCopyWith(DiaryDay value, $Res Function(DiaryDay) _then) = _$DiaryDayCopyWithImpl;
@useResult
$Res call({
 DateTime date, DateTime today, bool loggable, bool mealsTickable, ClientMealDay? mealDay, List<DiaryEntry> extras, String? notes, DiaryTotals totals, DayTarget? target
});


$ClientMealDayCopyWith<$Res>? get mealDay;$DiaryTotalsCopyWith<$Res> get totals;$DayTargetCopyWith<$Res>? get target;

}
/// @nodoc
class _$DiaryDayCopyWithImpl<$Res>
    implements $DiaryDayCopyWith<$Res> {
  _$DiaryDayCopyWithImpl(this._self, this._then);

  final DiaryDay _self;
  final $Res Function(DiaryDay) _then;

/// Create a copy of DiaryDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? today = null,Object? loggable = null,Object? mealsTickable = null,Object? mealDay = freezed,Object? extras = null,Object? notes = freezed,Object? totals = null,Object? target = freezed,}) {
  return _then(DiaryDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,loggable: null == loggable ? _self.loggable : loggable // ignore: cast_nullable_to_non_nullable
as bool,mealsTickable: null == mealsTickable ? _self.mealsTickable : mealsTickable // ignore: cast_nullable_to_non_nullable
as bool,mealDay: freezed == mealDay ? _self.mealDay : mealDay // ignore: cast_nullable_to_non_nullable
as ClientMealDay?,extras: null == extras ? _self.extras : extras // ignore: cast_nullable_to_non_nullable
as List<DiaryEntry>,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as DiaryTotals,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as DayTarget?,
  ));
}
/// Create a copy of DiaryDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientMealDayCopyWith<$Res>? get mealDay {
    if (_self.mealDay == null) {
    return null;
  }

  return $ClientMealDayCopyWith<$Res>(_self.mealDay!, (value) {
    return _then(_self.copyWith(mealDay: value));
  });
}/// Create a copy of DiaryDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiaryTotalsCopyWith<$Res> get totals {
  
  return $DiaryTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of DiaryDay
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


/// Adds pattern-matching-related methods to [DiaryDay].
extension DiaryDayPatterns on DiaryDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryDay value)  $default,){
final _that = this;
switch (_that) {
case _DiaryDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryDay value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  DateTime today,  bool loggable,  bool mealsTickable,  ClientMealDay? mealDay,  List<DiaryEntry> extras,  String? notes,  DiaryTotals totals,  DayTarget? target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryDay() when $default != null:
return $default(_that.date,_that.today,_that.loggable,_that.mealsTickable,_that.mealDay,_that.extras,_that.notes,_that.totals,_that.target);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  DateTime today,  bool loggable,  bool mealsTickable,  ClientMealDay? mealDay,  List<DiaryEntry> extras,  String? notes,  DiaryTotals totals,  DayTarget? target)  $default,) {final _that = this;
switch (_that) {
case _DiaryDay():
return $default(_that.date,_that.today,_that.loggable,_that.mealsTickable,_that.mealDay,_that.extras,_that.notes,_that.totals,_that.target);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  DateTime today,  bool loggable,  bool mealsTickable,  ClientMealDay? mealDay,  List<DiaryEntry> extras,  String? notes,  DiaryTotals totals,  DayTarget? target)?  $default,) {final _that = this;
switch (_that) {
case _DiaryDay() when $default != null:
return $default(_that.date,_that.today,_that.loggable,_that.mealsTickable,_that.mealDay,_that.extras,_that.notes,_that.totals,_that.target);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryDay implements DiaryDay {
  const _DiaryDay({required this.date, required this.today, required this.loggable, required this.mealsTickable, required this.mealDay, required  List<DiaryEntry> extras, required this.notes, required this.totals, required this.target}): _extras = extras;
  factory _DiaryDay.fromJson(Map<String, dynamic> json) => _$DiaryDayFromJson(json);

@override final  DateTime date;
/// The client's today.
@override final  DateTime today;
/// True when the caller is the client and `today - 7 <= date <= today`.
@override final  bool loggable;
/// True when the caller is the client, the date is loggable, the day has a plan, and the client's current relationship is ACTIVE with that plan's coach.
@override final  bool mealsTickable;
/// The plan day; null when no plan day is visible on that date.
@override final  ClientMealDay? mealDay;
/// Ordered by meal type (BREAKFAST, LUNCH, DINNER, SNACK) then position.
 final  List<DiaryEntry> _extras;
/// Ordered by meal type (BREAKFAST, LUNCH, DINNER, SNACK) then position.
@override List<DiaryEntry> get extras {
  if (_extras is EqualUnmodifiableListView) return _extras;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_extras);
}

@override final  String? notes;
@override final  DiaryTotals totals;
/// The nutrition target in force on `date`; null when none covers it.
@override final  DayTarget? target;

/// Create a copy of DiaryDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryDayCopyWith<_DiaryDay> get copyWith => __$DiaryDayCopyWithImpl<_DiaryDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryDayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryDay&&(identical(other.date, date) || other.date == date)&&(identical(other.today, today) || other.today == today)&&(identical(other.loggable, loggable) || other.loggable == loggable)&&(identical(other.mealsTickable, mealsTickable) || other.mealsTickable == mealsTickable)&&(identical(other.mealDay, mealDay) || other.mealDay == mealDay)&&const DeepCollectionEquality().equals(other.extras, _extras)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.target, target) || other.target == target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,today,loggable,mealsTickable,mealDay,const DeepCollectionEquality().hash(_extras),notes,totals,target);
}

@override
String toString() {
    return 'DiaryDay(date: $date, today: $today, loggable: $loggable, mealsTickable: $mealsTickable, mealDay: $mealDay, extras: $extras, notes: $notes, totals: $totals, target: $target)';
}


}

/// @nodoc
abstract mixin class _$DiaryDayCopyWith<$Res> implements $DiaryDayCopyWith<$Res> {
  factory _$DiaryDayCopyWith(_DiaryDay value, $Res Function(_DiaryDay) _then) = __$DiaryDayCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, DateTime today, bool loggable, bool mealsTickable, ClientMealDay? mealDay, List<DiaryEntry> extras, String? notes, DiaryTotals totals, DayTarget? target
});


@override $ClientMealDayCopyWith<$Res>? get mealDay;@override $DiaryTotalsCopyWith<$Res> get totals;@override $DayTargetCopyWith<$Res>? get target;

}
/// @nodoc
class __$DiaryDayCopyWithImpl<$Res>
    implements _$DiaryDayCopyWith<$Res> {
  __$DiaryDayCopyWithImpl(this._self, this._then);

  final _DiaryDay _self;
  final $Res Function(_DiaryDay) _then;

/// Create a copy of DiaryDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? today = null,Object? loggable = null,Object? mealsTickable = null,Object? mealDay = freezed,Object? extras = null,Object? notes = freezed,Object? totals = null,Object? target = freezed,}) {
  return _then(_DiaryDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,loggable: null == loggable ? _self.loggable : loggable // ignore: cast_nullable_to_non_nullable
as bool,mealsTickable: null == mealsTickable ? _self.mealsTickable : mealsTickable // ignore: cast_nullable_to_non_nullable
as bool,mealDay: freezed == mealDay ? _self.mealDay : mealDay // ignore: cast_nullable_to_non_nullable
as ClientMealDay?,extras: null == extras ? _self._extras : extras // ignore: cast_nullable_to_non_nullable
as List<DiaryEntry>,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as DiaryTotals,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as DayTarget?,
  ));
}

/// Create a copy of DiaryDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientMealDayCopyWith<$Res>? get mealDay {
    if (_self.mealDay == null) {
    return null;
  }

  return $ClientMealDayCopyWith<$Res>(_self.mealDay!, (value) {
    return _then(_self.copyWith(mealDay: value));
  });
}/// Create a copy of DiaryDay
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DiaryTotalsCopyWith<$Res> get totals {
  
  return $DiaryTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of DiaryDay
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
