// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attention_reason.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttentionReason {

 AttentionReasonType get type;/// MISSED_WORKOUTS the number of missed workouts; NO_FOOD_LOGGED the days without food (3); OFF_TARGET the on-target days. Null otherwise.
 int? get count;/// OFF_TARGET only, the days counted. Null otherwise.
 int? get ofDays;/// MISSED_WORKOUTS the earliest missed date; NO_FOOD_LOGGED the last day with food logged in the last 14 days (null when none); INVITATION_EXPIRED the expiry date (UTC). Null otherwise.
 DateTime? get since;
/// Create a copy of AttentionReason
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttentionReasonCopyWith<AttentionReason> get copyWith => _$AttentionReasonCopyWithImpl<AttentionReason>(this as AttentionReason, _$identity);

  /// Serializes this AttentionReason to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AttentionReason;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttentionReason&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.ofDays, _this.ofDays) || other.ofDays == _this.ofDays)&&(identical(other.since, _this.since) || other.since == _this.since));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AttentionReason;
  return Object.hash(runtimeType,_this.type,_this.count,_this.ofDays,_this.since);
}

@override
String toString() {
  final _this = this as AttentionReason;
  return 'AttentionReason(type: ${_this.type}, count: ${_this.count}, ofDays: ${_this.ofDays}, since: ${_this.since})';
}


}

/// @nodoc
abstract mixin class $AttentionReasonCopyWith<$Res>  {
  factory $AttentionReasonCopyWith(AttentionReason value, $Res Function(AttentionReason) _then) = _$AttentionReasonCopyWithImpl;
@useResult
$Res call({
 AttentionReasonType type, int? count, int? ofDays, DateTime? since
});




}
/// @nodoc
class _$AttentionReasonCopyWithImpl<$Res>
    implements $AttentionReasonCopyWith<$Res> {
  _$AttentionReasonCopyWithImpl(this._self, this._then);

  final AttentionReason _self;
  final $Res Function(AttentionReason) _then;

/// Create a copy of AttentionReason
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? count = freezed,Object? ofDays = freezed,Object? since = freezed,}) {
  return _then(AttentionReason(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AttentionReasonType,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,ofDays: freezed == ofDays ? _self.ofDays : ofDays // ignore: cast_nullable_to_non_nullable
as int?,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AttentionReason].
extension AttentionReasonPatterns on AttentionReason {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttentionReason value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttentionReason() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttentionReason value)  $default,){
final _that = this;
switch (_that) {
case _AttentionReason():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttentionReason value)?  $default,){
final _that = this;
switch (_that) {
case _AttentionReason() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AttentionReasonType type,  int? count,  int? ofDays,  DateTime? since)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttentionReason() when $default != null:
return $default(_that.type,_that.count,_that.ofDays,_that.since);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AttentionReasonType type,  int? count,  int? ofDays,  DateTime? since)  $default,) {final _that = this;
switch (_that) {
case _AttentionReason():
return $default(_that.type,_that.count,_that.ofDays,_that.since);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AttentionReasonType type,  int? count,  int? ofDays,  DateTime? since)?  $default,) {final _that = this;
switch (_that) {
case _AttentionReason() when $default != null:
return $default(_that.type,_that.count,_that.ofDays,_that.since);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttentionReason implements AttentionReason {
  const _AttentionReason({required this.type, required this.count, required this.ofDays, required this.since});
  factory _AttentionReason.fromJson(Map<String, dynamic> json) => _$AttentionReasonFromJson(json);

@override final  AttentionReasonType type;
/// MISSED_WORKOUTS the number of missed workouts; NO_FOOD_LOGGED the days without food (3); OFF_TARGET the on-target days. Null otherwise.
@override final  int? count;
/// OFF_TARGET only, the days counted. Null otherwise.
@override final  int? ofDays;
/// MISSED_WORKOUTS the earliest missed date; NO_FOOD_LOGGED the last day with food logged in the last 14 days (null when none); INVITATION_EXPIRED the expiry date (UTC). Null otherwise.
@override final  DateTime? since;

/// Create a copy of AttentionReason
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttentionReasonCopyWith<_AttentionReason> get copyWith => __$AttentionReasonCopyWithImpl<_AttentionReason>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttentionReasonToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttentionReason&&(identical(other.type, type) || other.type == type)&&(identical(other.count, count) || other.count == count)&&(identical(other.ofDays, ofDays) || other.ofDays == ofDays)&&(identical(other.since, since) || other.since == since));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,count,ofDays,since);
}

@override
String toString() {
    return 'AttentionReason(type: $type, count: $count, ofDays: $ofDays, since: $since)';
}


}

/// @nodoc
abstract mixin class _$AttentionReasonCopyWith<$Res> implements $AttentionReasonCopyWith<$Res> {
  factory _$AttentionReasonCopyWith(_AttentionReason value, $Res Function(_AttentionReason) _then) = __$AttentionReasonCopyWithImpl;
@override @useResult
$Res call({
 AttentionReasonType type, int? count, int? ofDays, DateTime? since
});




}
/// @nodoc
class __$AttentionReasonCopyWithImpl<$Res>
    implements _$AttentionReasonCopyWith<$Res> {
  __$AttentionReasonCopyWithImpl(this._self, this._then);

  final _AttentionReason _self;
  final $Res Function(_AttentionReason) _then;

/// Create a copy of AttentionReason
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? count = freezed,Object? ofDays = freezed,Object? since = freezed,}) {
  return _then(_AttentionReason(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AttentionReasonType,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,ofDays: freezed == ofDays ? _self.ofDays : ofDays // ignore: cast_nullable_to_non_nullable
as int?,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
