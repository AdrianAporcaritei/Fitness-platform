// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayTarget {

 int get kcal; num get proteinG; num get carbsG; num get fatG;
/// Create a copy of DayTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayTargetCopyWith<DayTarget> get copyWith => _$DayTargetCopyWithImpl<DayTarget>(this as DayTarget, _$identity);

  /// Serializes this DayTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayTarget&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbsG, _this.carbsG) || other.carbsG == _this.carbsG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayTarget;
  return Object.hash(runtimeType,_this.kcal,_this.proteinG,_this.carbsG,_this.fatG);
}

@override
String toString() {
  final _this = this as DayTarget;
  return 'DayTarget(kcal: ${_this.kcal}, proteinG: ${_this.proteinG}, carbsG: ${_this.carbsG}, fatG: ${_this.fatG})';
}


}

/// @nodoc
abstract mixin class $DayTargetCopyWith<$Res>  {
  factory $DayTargetCopyWith(DayTarget value, $Res Function(DayTarget) _then) = _$DayTargetCopyWithImpl;
@useResult
$Res call({
 int kcal, num proteinG, num carbsG, num fatG
});




}
/// @nodoc
class _$DayTargetCopyWithImpl<$Res>
    implements $DayTargetCopyWith<$Res> {
  _$DayTargetCopyWithImpl(this._self, this._then);

  final DayTarget _self;
  final $Res Function(DayTarget) _then;

/// Create a copy of DayTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,}) {
  return _then(DayTarget(
kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [DayTarget].
extension DayTargetPatterns on DayTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayTarget value)  $default,){
final _that = this;
switch (_that) {
case _DayTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayTarget value)?  $default,){
final _that = this;
switch (_that) {
case _DayTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int kcal,  num proteinG,  num carbsG,  num fatG)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayTarget() when $default != null:
return $default(_that.kcal,_that.proteinG,_that.carbsG,_that.fatG);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int kcal,  num proteinG,  num carbsG,  num fatG)  $default,) {final _that = this;
switch (_that) {
case _DayTarget():
return $default(_that.kcal,_that.proteinG,_that.carbsG,_that.fatG);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int kcal,  num proteinG,  num carbsG,  num fatG)?  $default,) {final _that = this;
switch (_that) {
case _DayTarget() when $default != null:
return $default(_that.kcal,_that.proteinG,_that.carbsG,_that.fatG);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DayTarget implements DayTarget {
  const _DayTarget({required this.kcal, required this.proteinG, required this.carbsG, required this.fatG});
  factory _DayTarget.fromJson(Map<String, dynamic> json) => _$DayTargetFromJson(json);

@override final  int kcal;
@override final  num proteinG;
@override final  num carbsG;
@override final  num fatG;

/// Create a copy of DayTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayTargetCopyWith<_DayTarget> get copyWith => __$DayTargetCopyWithImpl<_DayTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayTarget&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kcal,proteinG,carbsG,fatG);
}

@override
String toString() {
    return 'DayTarget(kcal: $kcal, proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG)';
}


}

/// @nodoc
abstract mixin class _$DayTargetCopyWith<$Res> implements $DayTargetCopyWith<$Res> {
  factory _$DayTargetCopyWith(_DayTarget value, $Res Function(_DayTarget) _then) = __$DayTargetCopyWithImpl;
@override @useResult
$Res call({
 int kcal, num proteinG, num carbsG, num fatG
});




}
/// @nodoc
class __$DayTargetCopyWithImpl<$Res>
    implements _$DayTargetCopyWith<$Res> {
  __$DayTargetCopyWithImpl(this._self, this._then);

  final _DayTarget _self;
  final $Res Function(_DayTarget) _then;

/// Create a copy of DayTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,}) {
  return _then(_DayTarget(
kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}

// dart format on
