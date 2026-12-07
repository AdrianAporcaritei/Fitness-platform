// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_totals.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryTotals {

/// Non-removed items of ticked meals on the date plus the extras.
 Nutrients get eaten;/// The plan day totals; null without a plan day.
 Nutrients? get planned;
/// Create a copy of DiaryTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryTotalsCopyWith<DiaryTotals> get copyWith => _$DiaryTotalsCopyWithImpl<DiaryTotals>(this as DiaryTotals, _$identity);

  /// Serializes this DiaryTotals to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryTotals&&(identical(other.eaten, _this.eaten) || other.eaten == _this.eaten)&&(identical(other.planned, _this.planned) || other.planned == _this.planned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryTotals;
  return Object.hash(runtimeType,_this.eaten,_this.planned);
}

@override
String toString() {
  final _this = this as DiaryTotals;
  return 'DiaryTotals(eaten: ${_this.eaten}, planned: ${_this.planned})';
}


}

/// @nodoc
abstract mixin class $DiaryTotalsCopyWith<$Res>  {
  factory $DiaryTotalsCopyWith(DiaryTotals value, $Res Function(DiaryTotals) _then) = _$DiaryTotalsCopyWithImpl;
@useResult
$Res call({
 Nutrients eaten, Nutrients? planned
});


$NutrientsCopyWith<$Res> get eaten;$NutrientsCopyWith<$Res>? get planned;

}
/// @nodoc
class _$DiaryTotalsCopyWithImpl<$Res>
    implements $DiaryTotalsCopyWith<$Res> {
  _$DiaryTotalsCopyWithImpl(this._self, this._then);

  final DiaryTotals _self;
  final $Res Function(DiaryTotals) _then;

/// Create a copy of DiaryTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eaten = null,Object? planned = freezed,}) {
  return _then(DiaryTotals(
eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as Nutrients,planned: freezed == planned ? _self.planned : planned // ignore: cast_nullable_to_non_nullable
as Nutrients?,
  ));
}
/// Create a copy of DiaryTotals
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get eaten {
  
  return $NutrientsCopyWith<$Res>(_self.eaten, (value) {
    return _then(_self.copyWith(eaten: value));
  });
}/// Create a copy of DiaryTotals
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res>? get planned {
    if (_self.planned == null) {
    return null;
  }

  return $NutrientsCopyWith<$Res>(_self.planned!, (value) {
    return _then(_self.copyWith(planned: value));
  });
}
}


/// Adds pattern-matching-related methods to [DiaryTotals].
extension DiaryTotalsPatterns on DiaryTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryTotals value)  $default,){
final _that = this;
switch (_that) {
case _DiaryTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryTotals value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Nutrients eaten,  Nutrients? planned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryTotals() when $default != null:
return $default(_that.eaten,_that.planned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Nutrients eaten,  Nutrients? planned)  $default,) {final _that = this;
switch (_that) {
case _DiaryTotals():
return $default(_that.eaten,_that.planned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Nutrients eaten,  Nutrients? planned)?  $default,) {final _that = this;
switch (_that) {
case _DiaryTotals() when $default != null:
return $default(_that.eaten,_that.planned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryTotals implements DiaryTotals {
  const _DiaryTotals({required this.eaten, required this.planned});
  factory _DiaryTotals.fromJson(Map<String, dynamic> json) => _$DiaryTotalsFromJson(json);

/// Non-removed items of ticked meals on the date plus the extras.
@override final  Nutrients eaten;
/// The plan day totals; null without a plan day.
@override final  Nutrients? planned;

/// Create a copy of DiaryTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryTotalsCopyWith<_DiaryTotals> get copyWith => __$DiaryTotalsCopyWithImpl<_DiaryTotals>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryTotalsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryTotals&&(identical(other.eaten, eaten) || other.eaten == eaten)&&(identical(other.planned, planned) || other.planned == planned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eaten,planned);
}

@override
String toString() {
    return 'DiaryTotals(eaten: $eaten, planned: $planned)';
}


}

/// @nodoc
abstract mixin class _$DiaryTotalsCopyWith<$Res> implements $DiaryTotalsCopyWith<$Res> {
  factory _$DiaryTotalsCopyWith(_DiaryTotals value, $Res Function(_DiaryTotals) _then) = __$DiaryTotalsCopyWithImpl;
@override @useResult
$Res call({
 Nutrients eaten, Nutrients? planned
});


@override $NutrientsCopyWith<$Res> get eaten;@override $NutrientsCopyWith<$Res>? get planned;

}
/// @nodoc
class __$DiaryTotalsCopyWithImpl<$Res>
    implements _$DiaryTotalsCopyWith<$Res> {
  __$DiaryTotalsCopyWithImpl(this._self, this._then);

  final _DiaryTotals _self;
  final $Res Function(_DiaryTotals) _then;

/// Create a copy of DiaryTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eaten = null,Object? planned = freezed,}) {
  return _then(_DiaryTotals(
eaten: null == eaten ? _self.eaten : eaten // ignore: cast_nullable_to_non_nullable
as Nutrients,planned: freezed == planned ? _self.planned : planned // ignore: cast_nullable_to_non_nullable
as Nutrients?,
  ));
}

/// Create a copy of DiaryTotals
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res> get eaten {
  
  return $NutrientsCopyWith<$Res>(_self.eaten, (value) {
    return _then(_self.copyWith(eaten: value));
  });
}/// Create a copy of DiaryTotals
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutrientsCopyWith<$Res>? get planned {
    if (_self.planned == null) {
    return null;
  }

  return $NutrientsCopyWith<$Res>(_self.planned!, (value) {
    return _then(_self.copyWith(planned: value));
  });
}
}

// dart format on
