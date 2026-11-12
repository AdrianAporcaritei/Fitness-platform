// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'measurement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Measurement {

 String get id; DateTime get measuredOn; num? get weightKg; num? get bodyFatPct; num? get fatMassKg; num? get musclePct; num? get muscleMassKg; num? get waistCm; num? get hipsCm; num? get chestCm; num? get armCm; num? get thighCm; String? get notes; Author? get recordedBy; DateTime get createdAt; DateTime get updatedAt;/// The caller recorded the entry and has write access.
 bool get canEdit;
/// Create a copy of Measurement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeasurementCopyWith<Measurement> get copyWith => _$MeasurementCopyWithImpl<Measurement>(this as Measurement, _$identity);

  /// Serializes this Measurement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Measurement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Measurement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.measuredOn, _this.measuredOn) || other.measuredOn == _this.measuredOn)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.bodyFatPct, _this.bodyFatPct) || other.bodyFatPct == _this.bodyFatPct)&&(identical(other.fatMassKg, _this.fatMassKg) || other.fatMassKg == _this.fatMassKg)&&(identical(other.musclePct, _this.musclePct) || other.musclePct == _this.musclePct)&&(identical(other.muscleMassKg, _this.muscleMassKg) || other.muscleMassKg == _this.muscleMassKg)&&(identical(other.waistCm, _this.waistCm) || other.waistCm == _this.waistCm)&&(identical(other.hipsCm, _this.hipsCm) || other.hipsCm == _this.hipsCm)&&(identical(other.chestCm, _this.chestCm) || other.chestCm == _this.chestCm)&&(identical(other.armCm, _this.armCm) || other.armCm == _this.armCm)&&(identical(other.thighCm, _this.thighCm) || other.thighCm == _this.thighCm)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.recordedBy, _this.recordedBy) || other.recordedBy == _this.recordedBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Measurement;
  return Object.hash(runtimeType,_this.id,_this.measuredOn,_this.weightKg,_this.bodyFatPct,_this.fatMassKg,_this.musclePct,_this.muscleMassKg,_this.waistCm,_this.hipsCm,_this.chestCm,_this.armCm,_this.thighCm,_this.notes,_this.recordedBy,_this.createdAt,_this.updatedAt,_this.canEdit);
}

@override
String toString() {
  final _this = this as Measurement;
  return 'Measurement(id: ${_this.id}, measuredOn: ${_this.measuredOn}, weightKg: ${_this.weightKg}, bodyFatPct: ${_this.bodyFatPct}, fatMassKg: ${_this.fatMassKg}, musclePct: ${_this.musclePct}, muscleMassKg: ${_this.muscleMassKg}, waistCm: ${_this.waistCm}, hipsCm: ${_this.hipsCm}, chestCm: ${_this.chestCm}, armCm: ${_this.armCm}, thighCm: ${_this.thighCm}, notes: ${_this.notes}, recordedBy: ${_this.recordedBy}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, canEdit: ${_this.canEdit})';
}


}

/// @nodoc
abstract mixin class $MeasurementCopyWith<$Res>  {
  factory $MeasurementCopyWith(Measurement value, $Res Function(Measurement) _then) = _$MeasurementCopyWithImpl;
@useResult
$Res call({
 String id, DateTime measuredOn, num? weightKg, num? bodyFatPct, num? fatMassKg, num? musclePct, num? muscleMassKg, num? waistCm, num? hipsCm, num? chestCm, num? armCm, num? thighCm, String? notes, Author? recordedBy, DateTime createdAt, DateTime updatedAt, bool canEdit
});


$AuthorCopyWith<$Res>? get recordedBy;

}
/// @nodoc
class _$MeasurementCopyWithImpl<$Res>
    implements $MeasurementCopyWith<$Res> {
  _$MeasurementCopyWithImpl(this._self, this._then);

  final Measurement _self;
  final $Res Function(Measurement) _then;

/// Create a copy of Measurement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? measuredOn = null,Object? weightKg = freezed,Object? bodyFatPct = freezed,Object? fatMassKg = freezed,Object? musclePct = freezed,Object? muscleMassKg = freezed,Object? waistCm = freezed,Object? hipsCm = freezed,Object? chestCm = freezed,Object? armCm = freezed,Object? thighCm = freezed,Object? notes = freezed,Object? recordedBy = freezed,Object? createdAt = null,Object? updatedAt = null,Object? canEdit = null,}) {
  return _then(Measurement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,measuredOn: null == measuredOn ? _self.measuredOn : measuredOn // ignore: cast_nullable_to_non_nullable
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
as String?,recordedBy: freezed == recordedBy ? _self.recordedBy : recordedBy // ignore: cast_nullable_to_non_nullable
as Author?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Measurement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res>? get recordedBy {
    if (_self.recordedBy == null) {
    return null;
  }

  return $AuthorCopyWith<$Res>(_self.recordedBy!, (value) {
    return _then(_self.copyWith(recordedBy: value));
  });
}
}


/// Adds pattern-matching-related methods to [Measurement].
extension MeasurementPatterns on Measurement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Measurement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Measurement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Measurement value)  $default,){
final _that = this;
switch (_that) {
case _Measurement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Measurement value)?  $default,){
final _that = this;
switch (_that) {
case _Measurement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime measuredOn,  num? weightKg,  num? bodyFatPct,  num? fatMassKg,  num? musclePct,  num? muscleMassKg,  num? waistCm,  num? hipsCm,  num? chestCm,  num? armCm,  num? thighCm,  String? notes,  Author? recordedBy,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Measurement() when $default != null:
return $default(_that.id,_that.measuredOn,_that.weightKg,_that.bodyFatPct,_that.fatMassKg,_that.musclePct,_that.muscleMassKg,_that.waistCm,_that.hipsCm,_that.chestCm,_that.armCm,_that.thighCm,_that.notes,_that.recordedBy,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime measuredOn,  num? weightKg,  num? bodyFatPct,  num? fatMassKg,  num? musclePct,  num? muscleMassKg,  num? waistCm,  num? hipsCm,  num? chestCm,  num? armCm,  num? thighCm,  String? notes,  Author? recordedBy,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)  $default,) {final _that = this;
switch (_that) {
case _Measurement():
return $default(_that.id,_that.measuredOn,_that.weightKg,_that.bodyFatPct,_that.fatMassKg,_that.musclePct,_that.muscleMassKg,_that.waistCm,_that.hipsCm,_that.chestCm,_that.armCm,_that.thighCm,_that.notes,_that.recordedBy,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime measuredOn,  num? weightKg,  num? bodyFatPct,  num? fatMassKg,  num? musclePct,  num? muscleMassKg,  num? waistCm,  num? hipsCm,  num? chestCm,  num? armCm,  num? thighCm,  String? notes,  Author? recordedBy,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)?  $default,) {final _that = this;
switch (_that) {
case _Measurement() when $default != null:
return $default(_that.id,_that.measuredOn,_that.weightKg,_that.bodyFatPct,_that.fatMassKg,_that.musclePct,_that.muscleMassKg,_that.waistCm,_that.hipsCm,_that.chestCm,_that.armCm,_that.thighCm,_that.notes,_that.recordedBy,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Measurement implements Measurement {
  const _Measurement({required this.id, required this.measuredOn, required this.weightKg, required this.bodyFatPct, required this.fatMassKg, required this.musclePct, required this.muscleMassKg, required this.waistCm, required this.hipsCm, required this.chestCm, required this.armCm, required this.thighCm, required this.notes, required this.recordedBy, required this.createdAt, required this.updatedAt, required this.canEdit});
  factory _Measurement.fromJson(Map<String, dynamic> json) => _$MeasurementFromJson(json);

@override final  String id;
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
@override final  String? notes;
@override final  Author? recordedBy;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
/// The caller recorded the entry and has write access.
@override final  bool canEdit;

/// Create a copy of Measurement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeasurementCopyWith<_Measurement> get copyWith => __$MeasurementCopyWithImpl<_Measurement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MeasurementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Measurement&&(identical(other.id, id) || other.id == id)&&(identical(other.measuredOn, measuredOn) || other.measuredOn == measuredOn)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.bodyFatPct, bodyFatPct) || other.bodyFatPct == bodyFatPct)&&(identical(other.fatMassKg, fatMassKg) || other.fatMassKg == fatMassKg)&&(identical(other.musclePct, musclePct) || other.musclePct == musclePct)&&(identical(other.muscleMassKg, muscleMassKg) || other.muscleMassKg == muscleMassKg)&&(identical(other.waistCm, waistCm) || other.waistCm == waistCm)&&(identical(other.hipsCm, hipsCm) || other.hipsCm == hipsCm)&&(identical(other.chestCm, chestCm) || other.chestCm == chestCm)&&(identical(other.armCm, armCm) || other.armCm == armCm)&&(identical(other.thighCm, thighCm) || other.thighCm == thighCm)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.recordedBy, recordedBy) || other.recordedBy == recordedBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,measuredOn,weightKg,bodyFatPct,fatMassKg,musclePct,muscleMassKg,waistCm,hipsCm,chestCm,armCm,thighCm,notes,recordedBy,createdAt,updatedAt,canEdit);
}

@override
String toString() {
    return 'Measurement(id: $id, measuredOn: $measuredOn, weightKg: $weightKg, bodyFatPct: $bodyFatPct, fatMassKg: $fatMassKg, musclePct: $musclePct, muscleMassKg: $muscleMassKg, waistCm: $waistCm, hipsCm: $hipsCm, chestCm: $chestCm, armCm: $armCm, thighCm: $thighCm, notes: $notes, recordedBy: $recordedBy, createdAt: $createdAt, updatedAt: $updatedAt, canEdit: $canEdit)';
}


}

/// @nodoc
abstract mixin class _$MeasurementCopyWith<$Res> implements $MeasurementCopyWith<$Res> {
  factory _$MeasurementCopyWith(_Measurement value, $Res Function(_Measurement) _then) = __$MeasurementCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime measuredOn, num? weightKg, num? bodyFatPct, num? fatMassKg, num? musclePct, num? muscleMassKg, num? waistCm, num? hipsCm, num? chestCm, num? armCm, num? thighCm, String? notes, Author? recordedBy, DateTime createdAt, DateTime updatedAt, bool canEdit
});


@override $AuthorCopyWith<$Res>? get recordedBy;

}
/// @nodoc
class __$MeasurementCopyWithImpl<$Res>
    implements _$MeasurementCopyWith<$Res> {
  __$MeasurementCopyWithImpl(this._self, this._then);

  final _Measurement _self;
  final $Res Function(_Measurement) _then;

/// Create a copy of Measurement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? measuredOn = null,Object? weightKg = freezed,Object? bodyFatPct = freezed,Object? fatMassKg = freezed,Object? musclePct = freezed,Object? muscleMassKg = freezed,Object? waistCm = freezed,Object? hipsCm = freezed,Object? chestCm = freezed,Object? armCm = freezed,Object? thighCm = freezed,Object? notes = freezed,Object? recordedBy = freezed,Object? createdAt = null,Object? updatedAt = null,Object? canEdit = null,}) {
  return _then(_Measurement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,measuredOn: null == measuredOn ? _self.measuredOn : measuredOn // ignore: cast_nullable_to_non_nullable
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
as String?,recordedBy: freezed == recordedBy ? _self.recordedBy : recordedBy // ignore: cast_nullable_to_non_nullable
as Author?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Measurement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res>? get recordedBy {
    if (_self.recordedBy == null) {
    return null;
  }

  return $AuthorCopyWith<$Res>(_self.recordedBy!, (value) {
    return _then(_self.copyWith(recordedBy: value));
  });
}
}

// dart format on
