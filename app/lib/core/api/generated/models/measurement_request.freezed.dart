// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'measurement_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MeasurementRequest {

/// Not after the client's today.
 DateTime get measuredOn; num? get weightKg; num? get bodyFatPct; num? get fatMassKg; num? get musclePct; num? get muscleMassKg; num? get waistCm; num? get hipsCm; num? get chestCm; num? get armCm; num? get thighCm;/// Trimmed; blank is stored as null.
 String? get notes;
/// Create a copy of MeasurementRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeasurementRequestCopyWith<MeasurementRequest> get copyWith => _$MeasurementRequestCopyWithImpl<MeasurementRequest>(this as MeasurementRequest, _$identity);

  /// Serializes this MeasurementRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MeasurementRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeasurementRequest&&(identical(other.measuredOn, _this.measuredOn) || other.measuredOn == _this.measuredOn)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.bodyFatPct, _this.bodyFatPct) || other.bodyFatPct == _this.bodyFatPct)&&(identical(other.fatMassKg, _this.fatMassKg) || other.fatMassKg == _this.fatMassKg)&&(identical(other.musclePct, _this.musclePct) || other.musclePct == _this.musclePct)&&(identical(other.muscleMassKg, _this.muscleMassKg) || other.muscleMassKg == _this.muscleMassKg)&&(identical(other.waistCm, _this.waistCm) || other.waistCm == _this.waistCm)&&(identical(other.hipsCm, _this.hipsCm) || other.hipsCm == _this.hipsCm)&&(identical(other.chestCm, _this.chestCm) || other.chestCm == _this.chestCm)&&(identical(other.armCm, _this.armCm) || other.armCm == _this.armCm)&&(identical(other.thighCm, _this.thighCm) || other.thighCm == _this.thighCm)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MeasurementRequest;
  return Object.hash(runtimeType,_this.measuredOn,_this.weightKg,_this.bodyFatPct,_this.fatMassKg,_this.musclePct,_this.muscleMassKg,_this.waistCm,_this.hipsCm,_this.chestCm,_this.armCm,_this.thighCm,_this.notes);
}

@override
String toString() {
  final _this = this as MeasurementRequest;
  return 'MeasurementRequest(measuredOn: ${_this.measuredOn}, weightKg: ${_this.weightKg}, bodyFatPct: ${_this.bodyFatPct}, fatMassKg: ${_this.fatMassKg}, musclePct: ${_this.musclePct}, muscleMassKg: ${_this.muscleMassKg}, waistCm: ${_this.waistCm}, hipsCm: ${_this.hipsCm}, chestCm: ${_this.chestCm}, armCm: ${_this.armCm}, thighCm: ${_this.thighCm}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $MeasurementRequestCopyWith<$Res>  {
  factory $MeasurementRequestCopyWith(MeasurementRequest value, $Res Function(MeasurementRequest) _then) = _$MeasurementRequestCopyWithImpl;
@useResult
$Res call({
 DateTime measuredOn, num? weightKg, num? bodyFatPct, num? fatMassKg, num? musclePct, num? muscleMassKg, num? waistCm, num? hipsCm, num? chestCm, num? armCm, num? thighCm, String? notes
});




}
/// @nodoc
class _$MeasurementRequestCopyWithImpl<$Res>
    implements $MeasurementRequestCopyWith<$Res> {
  _$MeasurementRequestCopyWithImpl(this._self, this._then);

  final MeasurementRequest _self;
  final $Res Function(MeasurementRequest) _then;

/// Create a copy of MeasurementRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? measuredOn = null,Object? weightKg = freezed,Object? bodyFatPct = freezed,Object? fatMassKg = freezed,Object? musclePct = freezed,Object? muscleMassKg = freezed,Object? waistCm = freezed,Object? hipsCm = freezed,Object? chestCm = freezed,Object? armCm = freezed,Object? thighCm = freezed,Object? notes = freezed,}) {
  return _then(MeasurementRequest(
measuredOn: null == measuredOn ? _self.measuredOn : measuredOn // ignore: cast_nullable_to_non_nullable
as DateTime,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num?,bodyFatPct: freezed == bodyFatPct ? _self.bodyFatPct : bodyFatPct // ignore: cast_nullable_to_non_nullable
as num?,fatMassKg: freezed == fatMassKg ? _self.fatMassKg : fatMassKg // ignore: cast_nullable_to_non_nullable
as num?,musclePct: freezed == musclePct ? _self.musclePct : musclePct // ignore: cast_nullable_to_non_nullable
as num?,muscleMassKg: freezed == muscleMassKg ? _self.muscleMassKg : muscleMassKg // ignore: cast_nullable_to_non_nullable
as num?,waistCm: freezed == waistCm ? _self.waistCm : waistCm // ignore: cast_nullable_to_non_nullable
as num?,hipsCm: freezed == hipsCm ? _self.hipsCm : hipsCm // ignore: cast_nullable_to_non_nullable
as num?,chestCm: freezed == chestCm ? _self.chestCm : chestCm // ignore: cast_nullable_to_non_nullable
as num?,armCm: freezed == armCm ? _self.armCm : armCm // ignore: cast_nullable_to_non_nullable
as num?,thighCm: freezed == thighCm ? _self.thighCm : thighCm // ignore: cast_nullable_to_non_nullable
as num?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MeasurementRequest].
extension MeasurementRequestPatterns on MeasurementRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeasurementRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeasurementRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeasurementRequest value)  $default,){
final _that = this;
switch (_that) {
case _MeasurementRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeasurementRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MeasurementRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime measuredOn,  num? weightKg,  num? bodyFatPct,  num? fatMassKg,  num? musclePct,  num? muscleMassKg,  num? waistCm,  num? hipsCm,  num? chestCm,  num? armCm,  num? thighCm,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeasurementRequest() when $default != null:
return $default(_that.measuredOn,_that.weightKg,_that.bodyFatPct,_that.fatMassKg,_that.musclePct,_that.muscleMassKg,_that.waistCm,_that.hipsCm,_that.chestCm,_that.armCm,_that.thighCm,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime measuredOn,  num? weightKg,  num? bodyFatPct,  num? fatMassKg,  num? musclePct,  num? muscleMassKg,  num? waistCm,  num? hipsCm,  num? chestCm,  num? armCm,  num? thighCm,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _MeasurementRequest():
return $default(_that.measuredOn,_that.weightKg,_that.bodyFatPct,_that.fatMassKg,_that.musclePct,_that.muscleMassKg,_that.waistCm,_that.hipsCm,_that.chestCm,_that.armCm,_that.thighCm,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime measuredOn,  num? weightKg,  num? bodyFatPct,  num? fatMassKg,  num? musclePct,  num? muscleMassKg,  num? waistCm,  num? hipsCm,  num? chestCm,  num? armCm,  num? thighCm,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _MeasurementRequest() when $default != null:
return $default(_that.measuredOn,_that.weightKg,_that.bodyFatPct,_that.fatMassKg,_that.musclePct,_that.muscleMassKg,_that.waistCm,_that.hipsCm,_that.chestCm,_that.armCm,_that.thighCm,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MeasurementRequest implements MeasurementRequest {
  const _MeasurementRequest({required this.measuredOn, this.weightKg, this.bodyFatPct, this.fatMassKg, this.musclePct, this.muscleMassKg, this.waistCm, this.hipsCm, this.chestCm, this.armCm, this.thighCm, this.notes});
  factory _MeasurementRequest.fromJson(Map<String, dynamic> json) => _$MeasurementRequestFromJson(json);

/// Not after the client's today.
@override final  DateTime measuredOn;
@override final  num? weightKg;
@override final  num? bodyFatPct;
@override final  num? fatMassKg;
@override final  num? musclePct;
@override final  num? muscleMassKg;
@override final  num? waistCm;
@override final  num? hipsCm;
@override final  num? chestCm;
@override final  num? armCm;
@override final  num? thighCm;
/// Trimmed; blank is stored as null.
@override final  String? notes;

/// Create a copy of MeasurementRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeasurementRequestCopyWith<_MeasurementRequest> get copyWith => __$MeasurementRequestCopyWithImpl<_MeasurementRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MeasurementRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeasurementRequest&&(identical(other.measuredOn, measuredOn) || other.measuredOn == measuredOn)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.bodyFatPct, bodyFatPct) || other.bodyFatPct == bodyFatPct)&&(identical(other.fatMassKg, fatMassKg) || other.fatMassKg == fatMassKg)&&(identical(other.musclePct, musclePct) || other.musclePct == musclePct)&&(identical(other.muscleMassKg, muscleMassKg) || other.muscleMassKg == muscleMassKg)&&(identical(other.waistCm, waistCm) || other.waistCm == waistCm)&&(identical(other.hipsCm, hipsCm) || other.hipsCm == hipsCm)&&(identical(other.chestCm, chestCm) || other.chestCm == chestCm)&&(identical(other.armCm, armCm) || other.armCm == armCm)&&(identical(other.thighCm, thighCm) || other.thighCm == thighCm)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,measuredOn,weightKg,bodyFatPct,fatMassKg,musclePct,muscleMassKg,waistCm,hipsCm,chestCm,armCm,thighCm,notes);
}

@override
String toString() {
    return 'MeasurementRequest(measuredOn: $measuredOn, weightKg: $weightKg, bodyFatPct: $bodyFatPct, fatMassKg: $fatMassKg, musclePct: $musclePct, muscleMassKg: $muscleMassKg, waistCm: $waistCm, hipsCm: $hipsCm, chestCm: $chestCm, armCm: $armCm, thighCm: $thighCm, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$MeasurementRequestCopyWith<$Res> implements $MeasurementRequestCopyWith<$Res> {
  factory _$MeasurementRequestCopyWith(_MeasurementRequest value, $Res Function(_MeasurementRequest) _then) = __$MeasurementRequestCopyWithImpl;
@override @useResult
$Res call({
 DateTime measuredOn, num? weightKg, num? bodyFatPct, num? fatMassKg, num? musclePct, num? muscleMassKg, num? waistCm, num? hipsCm, num? chestCm, num? armCm, num? thighCm, String? notes
});




}
/// @nodoc
class __$MeasurementRequestCopyWithImpl<$Res>
    implements _$MeasurementRequestCopyWith<$Res> {
  __$MeasurementRequestCopyWithImpl(this._self, this._then);

  final _MeasurementRequest _self;
  final $Res Function(_MeasurementRequest) _then;

/// Create a copy of MeasurementRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? measuredOn = null,Object? weightKg = freezed,Object? bodyFatPct = freezed,Object? fatMassKg = freezed,Object? musclePct = freezed,Object? muscleMassKg = freezed,Object? waistCm = freezed,Object? hipsCm = freezed,Object? chestCm = freezed,Object? armCm = freezed,Object? thighCm = freezed,Object? notes = freezed,}) {
  return _then(_MeasurementRequest(
measuredOn: null == measuredOn ? _self.measuredOn : measuredOn // ignore: cast_nullable_to_non_nullable
as DateTime,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as num?,bodyFatPct: freezed == bodyFatPct ? _self.bodyFatPct : bodyFatPct // ignore: cast_nullable_to_non_nullable
as num?,fatMassKg: freezed == fatMassKg ? _self.fatMassKg : fatMassKg // ignore: cast_nullable_to_non_nullable
as num?,musclePct: freezed == musclePct ? _self.musclePct : musclePct // ignore: cast_nullable_to_non_nullable
as num?,muscleMassKg: freezed == muscleMassKg ? _self.muscleMassKg : muscleMassKg // ignore: cast_nullable_to_non_nullable
as num?,waistCm: freezed == waistCm ? _self.waistCm : waistCm // ignore: cast_nullable_to_non_nullable
as num?,hipsCm: freezed == hipsCm ? _self.hipsCm : hipsCm // ignore: cast_nullable_to_non_nullable
as num?,chestCm: freezed == chestCm ? _self.chestCm : chestCm // ignore: cast_nullable_to_non_nullable
as num?,armCm: freezed == armCm ? _self.armCm : armCm // ignore: cast_nullable_to_non_nullable
as num?,thighCm: freezed == thighCm ? _self.thighCm : thighCm // ignore: cast_nullable_to_non_nullable
as num?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
