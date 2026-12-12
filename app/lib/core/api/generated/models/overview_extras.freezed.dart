// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overview_extras.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OverviewExtras {

 int get count; num get kcal;
/// Create a copy of OverviewExtras
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverviewExtrasCopyWith<OverviewExtras> get copyWith => _$OverviewExtrasCopyWithImpl<OverviewExtras>(this as OverviewExtras, _$identity);

  /// Serializes this OverviewExtras to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverviewExtras;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverviewExtras&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverviewExtras;
  return Object.hash(runtimeType,_this.count,_this.kcal);
}

@override
String toString() {
  final _this = this as OverviewExtras;
  return 'OverviewExtras(count: ${_this.count}, kcal: ${_this.kcal})';
}


}

/// @nodoc
abstract mixin class $OverviewExtrasCopyWith<$Res>  {
  factory $OverviewExtrasCopyWith(OverviewExtras value, $Res Function(OverviewExtras) _then) = _$OverviewExtrasCopyWithImpl;
@useResult
$Res call({
 int count, num kcal
});




}
/// @nodoc
class _$OverviewExtrasCopyWithImpl<$Res>
    implements $OverviewExtrasCopyWith<$Res> {
  _$OverviewExtrasCopyWithImpl(this._self, this._then);

  final OverviewExtras _self;
  final $Res Function(OverviewExtras) _then;

/// Create a copy of OverviewExtras
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,Object? kcal = null,}) {
  return _then(OverviewExtras(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [OverviewExtras].
extension OverviewExtrasPatterns on OverviewExtras {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverviewExtras value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverviewExtras() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverviewExtras value)  $default,){
final _that = this;
switch (_that) {
case _OverviewExtras():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverviewExtras value)?  $default,){
final _that = this;
switch (_that) {
case _OverviewExtras() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count,  num kcal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverviewExtras() when $default != null:
return $default(_that.count,_that.kcal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count,  num kcal)  $default,) {final _that = this;
switch (_that) {
case _OverviewExtras():
return $default(_that.count,_that.kcal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count,  num kcal)?  $default,) {final _that = this;
switch (_that) {
case _OverviewExtras() when $default != null:
return $default(_that.count,_that.kcal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverviewExtras implements OverviewExtras {
  const _OverviewExtras({required this.count, required this.kcal});
  factory _OverviewExtras.fromJson(Map<String, dynamic> json) => _$OverviewExtrasFromJson(json);

@override final  int count;
@override final  num kcal;

/// Create a copy of OverviewExtras
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverviewExtrasCopyWith<_OverviewExtras> get copyWith => __$OverviewExtrasCopyWithImpl<_OverviewExtras>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverviewExtrasToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverviewExtras&&(identical(other.count, count) || other.count == count)&&(identical(other.kcal, kcal) || other.kcal == kcal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,count,kcal);
}

@override
String toString() {
    return 'OverviewExtras(count: $count, kcal: $kcal)';
}


}

/// @nodoc
abstract mixin class _$OverviewExtrasCopyWith<$Res> implements $OverviewExtrasCopyWith<$Res> {
  factory _$OverviewExtrasCopyWith(_OverviewExtras value, $Res Function(_OverviewExtras) _then) = __$OverviewExtrasCopyWithImpl;
@override @useResult
$Res call({
 int count, num kcal
});




}
/// @nodoc
class __$OverviewExtrasCopyWithImpl<$Res>
    implements _$OverviewExtrasCopyWith<$Res> {
  __$OverviewExtrasCopyWithImpl(this._self, this._then);

  final _OverviewExtras _self;
  final $Res Function(_OverviewExtras) _then;

/// Create a copy of OverviewExtras
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,Object? kcal = null,}) {
  return _then(_OverviewExtras(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}

// dart format on
