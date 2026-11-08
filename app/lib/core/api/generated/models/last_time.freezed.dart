// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'last_time.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LastTime {

 DateTime get date; List<LastTimeSet> get sets;
/// Create a copy of LastTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LastTimeCopyWith<LastTime> get copyWith => _$LastTimeCopyWithImpl<LastTime>(this as LastTime, _$identity);

  /// Serializes this LastTime to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LastTime;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LastTime&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.sets, _this.sets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LastTime;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.sets));
}

@override
String toString() {
  final _this = this as LastTime;
  return 'LastTime(date: ${_this.date}, sets: ${_this.sets})';
}


}

/// @nodoc
abstract mixin class $LastTimeCopyWith<$Res>  {
  factory $LastTimeCopyWith(LastTime value, $Res Function(LastTime) _then) = _$LastTimeCopyWithImpl;
@useResult
$Res call({
 DateTime date, List<LastTimeSet> sets
});




}
/// @nodoc
class _$LastTimeCopyWithImpl<$Res>
    implements $LastTimeCopyWith<$Res> {
  _$LastTimeCopyWithImpl(this._self, this._then);

  final LastTime _self;
  final $Res Function(LastTime) _then;

/// Create a copy of LastTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? sets = null,}) {
  return _then(LastTime(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,sets: null == sets ? _self.sets : sets // ignore: cast_nullable_to_non_nullable
as List<LastTimeSet>,
  ));
}

}


/// Adds pattern-matching-related methods to [LastTime].
extension LastTimePatterns on LastTime {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LastTime value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LastTime() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LastTime value)  $default,){
final _that = this;
switch (_that) {
case _LastTime():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LastTime value)?  $default,){
final _that = this;
switch (_that) {
case _LastTime() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  List<LastTimeSet> sets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LastTime() when $default != null:
return $default(_that.date,_that.sets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  List<LastTimeSet> sets)  $default,) {final _that = this;
switch (_that) {
case _LastTime():
return $default(_that.date,_that.sets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  List<LastTimeSet> sets)?  $default,) {final _that = this;
switch (_that) {
case _LastTime() when $default != null:
return $default(_that.date,_that.sets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LastTime implements LastTime {
  const _LastTime({required this.date, required  List<LastTimeSet> sets}): _sets = sets;
  factory _LastTime.fromJson(Map<String, dynamic> json) => _$LastTimeFromJson(json);

@override final  DateTime date;
 final  List<LastTimeSet> _sets;
@override List<LastTimeSet> get sets {
  if (_sets is EqualUnmodifiableListView) return _sets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sets);
}


/// Create a copy of LastTime
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LastTimeCopyWith<_LastTime> get copyWith => __$LastTimeCopyWithImpl<_LastTime>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LastTimeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LastTime&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.sets, _sets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_sets));
}

@override
String toString() {
    return 'LastTime(date: $date, sets: $sets)';
}


}

/// @nodoc
abstract mixin class _$LastTimeCopyWith<$Res> implements $LastTimeCopyWith<$Res> {
  factory _$LastTimeCopyWith(_LastTime value, $Res Function(_LastTime) _then) = __$LastTimeCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, List<LastTimeSet> sets
});




}
/// @nodoc
class __$LastTimeCopyWithImpl<$Res>
    implements _$LastTimeCopyWith<$Res> {
  __$LastTimeCopyWithImpl(this._self, this._then);

  final _LastTime _self;
  final $Res Function(_LastTime) _then;

/// Create a copy of LastTime
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? sets = null,}) {
  return _then(_LastTime(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,sets: null == sets ? _self._sets : sets // ignore: cast_nullable_to_non_nullable
as List<LastTimeSet>,
  ));
}


}

// dart format on
