// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_day_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryDaySummary {

 DateTime get date; Nutrients get eaten; DayTarget? get target;
/// Create a copy of DiaryDaySummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryDaySummaryCopyWith<DiaryDaySummary> get copyWith => _$DiaryDaySummaryCopyWithImpl<DiaryDaySummary>(this as DiaryDaySummary, _$identity);

  /// Serializes this DiaryDaySummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryDaySummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryDaySummary&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.eaten, _this.eaten) || other.eaten == _this.eaten)&&(identical(other.target, _this.target) || other.target == _this.target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryDaySummary;
  return Object.hash(runtimeType,_this.date,_this.eaten,_this.target);
}

@override
String toString() {
  final _this = this as DiaryDaySummary;
  return 'DiaryDaySummary(date: ${_this.date}, eaten: ${_this.eaten}, target: ${_this.target})';
}


}

/// @nodoc
abstract mixin class $DiaryDaySummaryCopyWith<$Res>  {
  factory $DiaryDaySummaryCopyWith(DiaryDaySummary value, $Res Function(DiaryDaySummary) _then) = _$DiaryDaySummaryCopyWithImpl;
@useResult
$Res call({
 DateTime date, Nutrients eaten, DayTarget? target
});


$NutrientsCopyWith<$Res> get eaten;$DayTargetCopyWith<$Res>? get target;

}
/// @nodoc
class _$DiaryDaySummaryCopyWithImpl<$Res>
    implements $DiaryDaySummaryCopyWith<$Res> {
  _$DiaryDaySummaryCopyWithImpl(this._self, this._then);

  final DiaryDaySummary _self;
  final $Res Function(DiaryDaySummary) _then;

/// Create a copy of DiaryDaySummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? eaten = null,Object? target = freezed,}) {
  return _then(DiaryDaySummary(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as Nutrients,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as DayTarget?,
  ));
}
/// Create a copy of DiaryDaySummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get eaten {
  
  return $NutrientsCopyWith<$Res>(_self.eaten, (value) {
    return _then(_self.copyWith(eaten: value));
  });
}/// Create a copy of DiaryDaySummary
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


/// Adds pattern-matching-related methods to [DiaryDaySummary].
extension DiaryDaySummaryPatterns on DiaryDaySummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryDaySummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryDaySummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryDaySummary value)  $default,){
final _that = this;
switch (_that) {
case _DiaryDaySummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryDaySummary value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryDaySummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  Nutrients eaten,  DayTarget? target)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryDaySummary() when $default != null:
return $default(_that.date,_that.eaten,_that.target);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  Nutrients eaten,  DayTarget? target)  $default,) {final _that = this;
switch (_that) {
case _DiaryDaySummary():
return $default(_that.date,_that.eaten,_that.target);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  Nutrients eaten,  DayTarget? target)?  $default,) {final _that = this;
switch (_that) {
case _DiaryDaySummary() when $default != null:
return $default(_that.date,_that.eaten,_that.target);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryDaySummary implements DiaryDaySummary {
  const _DiaryDaySummary({required this.date, required this.eaten, required this.target});
  factory _DiaryDaySummary.fromJson(Map<String, dynamic> json) => _$DiaryDaySummaryFromJson(json);

@override final  DateTime date;
@override final  Nutrients eaten;
@override final  DayTarget? target;

/// Create a copy of DiaryDaySummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryDaySummaryCopyWith<_DiaryDaySummary> get copyWith => __$DiaryDaySummaryCopyWithImpl<_DiaryDaySummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryDaySummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryDaySummary&&(identical(other.date, date) || other.date == date)&&(identical(other.eaten, eaten) || other.eaten == eaten)&&(identical(other.target, target) || other.target == target));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,eaten,target);
}

@override
String toString() {
    return 'DiaryDaySummary(date: $date, eaten: $eaten, target: $target)';
}


}

/// @nodoc
abstract mixin class _$DiaryDaySummaryCopyWith<$Res> implements $DiaryDaySummaryCopyWith<$Res> {
  factory _$DiaryDaySummaryCopyWith(_DiaryDaySummary value, $Res Function(_DiaryDaySummary) _then) = __$DiaryDaySummaryCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, Nutrients eaten, DayTarget? target
});


@override $NutrientsCopyWith<$Res> get eaten;@override $DayTargetCopyWith<$Res>? get target;

}
/// @nodoc
class __$DiaryDaySummaryCopyWithImpl<$Res>
    implements _$DiaryDaySummaryCopyWith<$Res> {
  __$DiaryDaySummaryCopyWithImpl(this._self, this._then);

  final _DiaryDaySummary _self;
  final $Res Function(_DiaryDaySummary) _then;

/// Create a copy of DiaryDaySummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? eaten = null,Object? target = freezed,}) {
  return _then(_DiaryDaySummary(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as Nutrients,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as DayTarget?,
  ));
}

/// Create a copy of DiaryDaySummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get eaten {
  
  return $NutrientsCopyWith<$Res>(_self.eaten, (value) {
    return _then(_self.copyWith(eaten: value));
  });
}/// Create a copy of DiaryDaySummary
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
