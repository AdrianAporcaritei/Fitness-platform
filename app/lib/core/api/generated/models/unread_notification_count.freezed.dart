// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unread_notification_count.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UnreadNotificationCount {

 int get count;
/// Create a copy of UnreadNotificationCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnreadNotificationCountCopyWith<UnreadNotificationCount> get copyWith => _$UnreadNotificationCountCopyWithImpl<UnreadNotificationCount>(this as UnreadNotificationCount, _$identity);

  /// Serializes this UnreadNotificationCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UnreadNotificationCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnreadNotificationCount&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UnreadNotificationCount;
  return Object.hash(runtimeType,_this.count);
}

@override
String toString() {
  final _this = this as UnreadNotificationCount;
  return 'UnreadNotificationCount(count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $UnreadNotificationCountCopyWith<$Res>  {
  factory $UnreadNotificationCountCopyWith(UnreadNotificationCount value, $Res Function(UnreadNotificationCount) _then) = _$UnreadNotificationCountCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$UnreadNotificationCountCopyWithImpl<$Res>
    implements $UnreadNotificationCountCopyWith<$Res> {
  _$UnreadNotificationCountCopyWithImpl(this._self, this._then);

  final UnreadNotificationCount _self;
  final $Res Function(UnreadNotificationCount) _then;

/// Create a copy of UnreadNotificationCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,}) {
  return _then(UnreadNotificationCount(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UnreadNotificationCount].
extension UnreadNotificationCountPatterns on UnreadNotificationCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnreadNotificationCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnreadNotificationCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnreadNotificationCount value)  $default,){
final _that = this;
switch (_that) {
case _UnreadNotificationCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnreadNotificationCount value)?  $default,){
final _that = this;
switch (_that) {
case _UnreadNotificationCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnreadNotificationCount() when $default != null:
return $default(_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count)  $default,) {final _that = this;
switch (_that) {
case _UnreadNotificationCount():
return $default(_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count)?  $default,) {final _that = this;
switch (_that) {
case _UnreadNotificationCount() when $default != null:
return $default(_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UnreadNotificationCount implements UnreadNotificationCount {
  const _UnreadNotificationCount({required this.count});
  factory _UnreadNotificationCount.fromJson(Map<String, dynamic> json) => _$UnreadNotificationCountFromJson(json);

@override final  int count;

/// Create a copy of UnreadNotificationCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnreadNotificationCountCopyWith<_UnreadNotificationCount> get copyWith => __$UnreadNotificationCountCopyWithImpl<_UnreadNotificationCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnreadNotificationCountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnreadNotificationCount&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'UnreadNotificationCount(count: $count)';
}


}

/// @nodoc
abstract mixin class _$UnreadNotificationCountCopyWith<$Res> implements $UnreadNotificationCountCopyWith<$Res> {
  factory _$UnreadNotificationCountCopyWith(_UnreadNotificationCount value, $Res Function(_UnreadNotificationCount) _then) = __$UnreadNotificationCountCopyWithImpl;
@override @useResult
$Res call({
 int count
});




}
/// @nodoc
class __$UnreadNotificationCountCopyWithImpl<$Res>
    implements _$UnreadNotificationCountCopyWith<$Res> {
  __$UnreadNotificationCountCopyWithImpl(this._self, this._then);

  final _UnreadNotificationCount _self;
  final $Res Function(_UnreadNotificationCount) _then;

/// Create a copy of UnreadNotificationCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(_UnreadNotificationCount(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
