// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overview_weight.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OverviewWeight {

 num get kg; DateTime get measuredOn;/// Against the latest weigh-in at least 30 days before `measuredOn`; null when there is none.
 num? get changeKg;/// Date of the weigh-in `changeKg` compares against.
 DateTime? get comparedOn;
/// Create a copy of OverviewWeight
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverviewWeightCopyWith<OverviewWeight> get copyWith => _$OverviewWeightCopyWithImpl<OverviewWeight>(this as OverviewWeight, _$identity);

  /// Serializes this OverviewWeight to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OverviewWeight;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverviewWeight&&(identical(other.kg, _this.kg) || other.kg == _this.kg)&&(identical(other.measuredOn, _this.measuredOn) || other.measuredOn == _this.measuredOn)&&(identical(other.changeKg, _this.changeKg) || other.changeKg == _this.changeKg)&&(identical(other.comparedOn, _this.comparedOn) || other.comparedOn == _this.comparedOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OverviewWeight;
  return Object.hash(runtimeType,_this.kg,_this.measuredOn,_this.changeKg,_this.comparedOn);
}

@override
String toString() {
  final _this = this as OverviewWeight;
  return 'OverviewWeight(kg: ${_this.kg}, measuredOn: ${_this.measuredOn}, changeKg: ${_this.changeKg}, comparedOn: ${_this.comparedOn})';
}


}

/// @nodoc
abstract mixin class $OverviewWeightCopyWith<$Res>  {
  factory $OverviewWeightCopyWith(OverviewWeight value, $Res Function(OverviewWeight) _then) = _$OverviewWeightCopyWithImpl;
@useResult
$Res call({
 num kg, DateTime measuredOn, num? changeKg, DateTime? comparedOn
});




}
/// @nodoc
class _$OverviewWeightCopyWithImpl<$Res>
    implements $OverviewWeightCopyWith<$Res> {
  _$OverviewWeightCopyWithImpl(this._self, this._then);

  final OverviewWeight _self;
  final $Res Function(OverviewWeight) _then;

/// Create a copy of OverviewWeight
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kg = null,Object? measuredOn = null,Object? changeKg = freezed,Object? comparedOn = freezed,}) {
  return _then(OverviewWeight(
kg: null == kg ? _self.kg : kg // ignore: cast_nullable_to_non_nullable
as num,measuredOn: null == measuredOn ? _self.measuredOn : measuredOn // ignore: cast_nullable_to_non_nullable
as DateTime,changeKg: freezed == changeKg ? _self.changeKg : changeKg // ignore: cast_nullable_to_non_nullable
as num?,comparedOn: freezed == comparedOn ? _self.comparedOn : comparedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OverviewWeight].
extension OverviewWeightPatterns on OverviewWeight {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverviewWeight value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverviewWeight() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverviewWeight value)  $default,){
final _that = this;
switch (_that) {
case _OverviewWeight():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverviewWeight value)?  $default,){
final _that = this;
switch (_that) {
case _OverviewWeight() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( num kg,  DateTime measuredOn,  num? changeKg,  DateTime? comparedOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverviewWeight() when $default != null:
return $default(_that.kg,_that.measuredOn,_that.changeKg,_that.comparedOn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( num kg,  DateTime measuredOn,  num? changeKg,  DateTime? comparedOn)  $default,) {final _that = this;
switch (_that) {
case _OverviewWeight():
return $default(_that.kg,_that.measuredOn,_that.changeKg,_that.comparedOn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( num kg,  DateTime measuredOn,  num? changeKg,  DateTime? comparedOn)?  $default,) {final _that = this;
switch (_that) {
case _OverviewWeight() when $default != null:
return $default(_that.kg,_that.measuredOn,_that.changeKg,_that.comparedOn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OverviewWeight implements OverviewWeight {
  const _OverviewWeight({required this.kg, required this.measuredOn, required this.changeKg, required this.comparedOn});
  factory _OverviewWeight.fromJson(Map<String, dynamic> json) => _$OverviewWeightFromJson(json);

@override final  num kg;
@override final  DateTime measuredOn;
/// Against the latest weigh-in at least 30 days before `measuredOn`; null when there is none.
@override final  num? changeKg;
/// Date of the weigh-in `changeKg` compares against.
@override final  DateTime? comparedOn;

/// Create a copy of OverviewWeight
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverviewWeightCopyWith<_OverviewWeight> get copyWith => __$OverviewWeightCopyWithImpl<_OverviewWeight>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OverviewWeightToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverviewWeight&&(identical(other.kg, kg) || other.kg == kg)&&(identical(other.measuredOn, measuredOn) || other.measuredOn == measuredOn)&&(identical(other.changeKg, changeKg) || other.changeKg == changeKg)&&(identical(other.comparedOn, comparedOn) || other.comparedOn == comparedOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kg,measuredOn,changeKg,comparedOn);
}

@override
String toString() {
    return 'OverviewWeight(kg: $kg, measuredOn: $measuredOn, changeKg: $changeKg, comparedOn: $comparedOn)';
}


}

/// @nodoc
abstract mixin class _$OverviewWeightCopyWith<$Res> implements $OverviewWeightCopyWith<$Res> {
  factory _$OverviewWeightCopyWith(_OverviewWeight value, $Res Function(_OverviewWeight) _then) = __$OverviewWeightCopyWithImpl;
@override @useResult
$Res call({
 num kg, DateTime measuredOn, num? changeKg, DateTime? comparedOn
});




}
/// @nodoc
class __$OverviewWeightCopyWithImpl<$Res>
    implements _$OverviewWeightCopyWith<$Res> {
  __$OverviewWeightCopyWithImpl(this._self, this._then);

  final _OverviewWeight _self;
  final $Res Function(_OverviewWeight) _then;

/// Create a copy of OverviewWeight
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kg = null,Object? measuredOn = null,Object? changeKg = freezed,Object? comparedOn = freezed,}) {
  return _then(_OverviewWeight(
kg: null == kg ? _self.kg : kg // ignore: cast_nullable_to_non_nullable
as num,measuredOn: null == measuredOn ? _self.measuredOn : measuredOn // ignore: cast_nullable_to_non_nullable
as DateTime,changeKg: freezed == changeKg ? _self.changeKg : changeKg // ignore: cast_nullable_to_non_nullable
as num?,comparedOn: freezed == comparedOn ? _self.comparedOn : comparedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
