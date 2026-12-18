// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unread_message_count.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UnreadMessageCount {

 int get count;
/// Create a copy of UnreadMessageCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnreadMessageCountCopyWith<UnreadMessageCount> get copyWith => _$UnreadMessageCountCopyWithImpl<UnreadMessageCount>(this as UnreadMessageCount, _$identity);

  /// Serializes this UnreadMessageCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UnreadMessageCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnreadMessageCount&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UnreadMessageCount;
  return Object.hash(runtimeType,_this.count);
}

@override
String toString() {
  final _this = this as UnreadMessageCount;
  return 'UnreadMessageCount(count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $UnreadMessageCountCopyWith<$Res>  {
  factory $UnreadMessageCountCopyWith(UnreadMessageCount value, $Res Function(UnreadMessageCount) _then) = _$UnreadMessageCountCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$UnreadMessageCountCopyWithImpl<$Res>
    implements $UnreadMessageCountCopyWith<$Res> {
  _$UnreadMessageCountCopyWithImpl(this._self, this._then);

  final UnreadMessageCount _self;
  final $Res Function(UnreadMessageCount) _then;

/// Create a copy of UnreadMessageCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,}) {
  return _then(UnreadMessageCount(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UnreadMessageCount].
extension UnreadMessageCountPatterns on UnreadMessageCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnreadMessageCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnreadMessageCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnreadMessageCount value)  $default,){
final _that = this;
switch (_that) {
case _UnreadMessageCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnreadMessageCount value)?  $default,){
final _that = this;
switch (_that) {
case _UnreadMessageCount() when $default != null:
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
case _UnreadMessageCount() when $default != null:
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
case _UnreadMessageCount():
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
case _UnreadMessageCount() when $default != null:
return $default(_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UnreadMessageCount implements UnreadMessageCount {
  const _UnreadMessageCount({required this.count});
  factory _UnreadMessageCount.fromJson(Map<String, dynamic> json) => _$UnreadMessageCountFromJson(json);

@override final  int count;

/// Create a copy of UnreadMessageCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnreadMessageCountCopyWith<_UnreadMessageCount> get copyWith => __$UnreadMessageCountCopyWithImpl<_UnreadMessageCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnreadMessageCountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnreadMessageCount&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'UnreadMessageCount(count: $count)';
}


}

/// @nodoc
abstract mixin class _$UnreadMessageCountCopyWith<$Res> implements $UnreadMessageCountCopyWith<$Res> {
  factory _$UnreadMessageCountCopyWith(_UnreadMessageCount value, $Res Function(_UnreadMessageCount) _then) = __$UnreadMessageCountCopyWithImpl;
@override @useResult
$Res call({
 int count
});




}
/// @nodoc
class __$UnreadMessageCountCopyWithImpl<$Res>
    implements _$UnreadMessageCountCopyWith<$Res> {
  __$UnreadMessageCountCopyWithImpl(this._self, this._then);

  final _UnreadMessageCount _self;
  final $Res Function(_UnreadMessageCount) _then;

/// Create a copy of UnreadMessageCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(_UnreadMessageCount(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
