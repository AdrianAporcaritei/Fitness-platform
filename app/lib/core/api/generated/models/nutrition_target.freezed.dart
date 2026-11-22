// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nutrition_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NutritionTarget {

 String get id; DateTime get validFrom; int get kcal; num get proteinG; num get carbsG; num get fatG; NutritionTargetOrigin get origin; DateTime get createdAt;/// Null while the target is in force.
 DateTime? get validTo;/// The coach who set it; null after their account was deleted.
 Author? get setBy;/// Null for a hand-typed target.
 NutritionCalculation? get calculation;
/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NutritionTargetCopyWith<NutritionTarget> get copyWith => _$NutritionTargetCopyWithImpl<NutritionTarget>(this as NutritionTarget, _$identity);

  /// Serializes this NutritionTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NutritionTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NutritionTarget&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.validFrom, _this.validFrom) || other.validFrom == _this.validFrom)&&(identical(other.kcal, _this.kcal) || other.kcal == _this.kcal)&&(identical(other.proteinG, _this.proteinG) || other.proteinG == _this.proteinG)&&(identical(other.carbsG, _this.carbsG) || other.carbsG == _this.carbsG)&&(identical(other.fatG, _this.fatG) || other.fatG == _this.fatG)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.validTo, _this.validTo) || other.validTo == _this.validTo)&&(identical(other.setBy, _this.setBy) || other.setBy == _this.setBy)&&(identical(other.calculation, _this.calculation) || other.calculation == _this.calculation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NutritionTarget;
  return Object.hash(runtimeType,_this.id,_this.validFrom,_this.kcal,_this.proteinG,_this.carbsG,_this.fatG,_this.origin,_this.createdAt,_this.validTo,_this.setBy,_this.calculation);
}

@override
String toString() {
  final _this = this as NutritionTarget;
  return 'NutritionTarget(id: ${_this.id}, validFrom: ${_this.validFrom}, kcal: ${_this.kcal}, proteinG: ${_this.proteinG}, carbsG: ${_this.carbsG}, fatG: ${_this.fatG}, origin: ${_this.origin}, createdAt: ${_this.createdAt}, validTo: ${_this.validTo}, setBy: ${_this.setBy}, calculation: ${_this.calculation})';
}


}

/// @nodoc
abstract mixin class $NutritionTargetCopyWith<$Res>  {
  factory $NutritionTargetCopyWith(NutritionTarget value, $Res Function(NutritionTarget) _then) = _$NutritionTargetCopyWithImpl;
@useResult
$Res call({
 String id, DateTime validFrom, int kcal, num proteinG, num carbsG, num fatG, NutritionTargetOrigin origin, DateTime createdAt, DateTime? validTo, Author? setBy, NutritionCalculation? calculation
});


$AuthorCopyWith<$Res>? get setBy;$NutritionCalculationCopyWith<$Res>? get calculation;

}
/// @nodoc
class _$NutritionTargetCopyWithImpl<$Res>
    implements $NutritionTargetCopyWith<$Res> {
  _$NutritionTargetCopyWithImpl(this._self, this._then);

  final NutritionTarget _self;
  final $Res Function(NutritionTarget) _then;

/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? validFrom = null,Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,Object? origin = null,Object? createdAt = null,Object? validTo = freezed,Object? setBy = freezed,Object? calculation = freezed,}) {
  return _then(NutritionTarget(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,validFrom: null == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as NutritionTargetOrigin,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,validTo: freezed == validTo ? _self.validTo : validTo // ignore: cast_nullable_to_non_nullable
as DateTime?,setBy: freezed == setBy ? _self.setBy : setBy // ignore: cast_nullable_to_non_nullable
as Author?,calculation: freezed == calculation ? _self.calculation : calculation // ignore: cast_nullable_to_non_nullable
as NutritionCalculation?,
  ));
}
/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res>? get setBy {
    if (_self.setBy == null) {
    return null;
  }

  return $AuthorCopyWith<$Res>(_self.setBy!, (value) {
    return _then(_self.copyWith(setBy: value));
  });
}/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutritionCalculationCopyWith<$Res>? get calculation {
    if (_self.calculation == null) {
    return null;
  }

  return $NutritionCalculationCopyWith<$Res>(_self.calculation!, (value) {
    return _then(_self.copyWith(calculation: value));
  });
}
}


/// Adds pattern-matching-related methods to [NutritionTarget].
extension NutritionTargetPatterns on NutritionTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NutritionTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NutritionTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NutritionTarget value)  $default,){
final _that = this;
switch (_that) {
case _NutritionTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NutritionTarget value)?  $default,){
final _that = this;
switch (_that) {
case _NutritionTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime validFrom,  int kcal,  num proteinG,  num carbsG,  num fatG,  NutritionTargetOrigin origin,  DateTime createdAt,  DateTime? validTo,  Author? setBy,  NutritionCalculation? calculation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NutritionTarget() when $default != null:
return $default(_that.id,_that.validFrom,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.origin,_that.createdAt,_that.validTo,_that.setBy,_that.calculation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime validFrom,  int kcal,  num proteinG,  num carbsG,  num fatG,  NutritionTargetOrigin origin,  DateTime createdAt,  DateTime? validTo,  Author? setBy,  NutritionCalculation? calculation)  $default,) {final _that = this;
switch (_that) {
case _NutritionTarget():
return $default(_that.id,_that.validFrom,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.origin,_that.createdAt,_that.validTo,_that.setBy,_that.calculation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime validFrom,  int kcal,  num proteinG,  num carbsG,  num fatG,  NutritionTargetOrigin origin,  DateTime createdAt,  DateTime? validTo,  Author? setBy,  NutritionCalculation? calculation)?  $default,) {final _that = this;
switch (_that) {
case _NutritionTarget() when $default != null:
return $default(_that.id,_that.validFrom,_that.kcal,_that.proteinG,_that.carbsG,_that.fatG,_that.origin,_that.createdAt,_that.validTo,_that.setBy,_that.calculation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NutritionTarget implements NutritionTarget {
  const _NutritionTarget({required this.id, required this.validFrom, required this.kcal, required this.proteinG, required this.carbsG, required this.fatG, required this.origin, required this.createdAt, this.validTo, this.setBy, this.calculation});
  factory _NutritionTarget.fromJson(Map<String, dynamic> json) => _$NutritionTargetFromJson(json);

@override final  String id;
@override final  DateTime validFrom;
@override final  int kcal;
@override final  num proteinG;
@override final  num carbsG;
@override final  num fatG;
@override final  NutritionTargetOrigin origin;
@override final  DateTime createdAt;
/// Null while the target is in force.
@override final  DateTime? validTo;
/// The coach who set it; null after their account was deleted.
@override final  Author? setBy;
/// Null for a hand-typed target.
@override final  NutritionCalculation? calculation;

/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NutritionTargetCopyWith<_NutritionTarget> get copyWith => __$NutritionTargetCopyWithImpl<_NutritionTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NutritionTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NutritionTarget&&(identical(other.id, id) || other.id == id)&&(identical(other.validFrom, validFrom) || other.validFrom == validFrom)&&(identical(other.kcal, kcal) || other.kcal == kcal)&&(identical(other.proteinG, proteinG) || other.proteinG == proteinG)&&(identical(other.carbsG, carbsG) || other.carbsG == carbsG)&&(identical(other.fatG, fatG) || other.fatG == fatG)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.validTo, validTo) || other.validTo == validTo)&&(identical(other.setBy, setBy) || other.setBy == setBy)&&(identical(other.calculation, calculation) || other.calculation == calculation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,validFrom,kcal,proteinG,carbsG,fatG,origin,createdAt,validTo,setBy,calculation);
}

@override
String toString() {
    return 'NutritionTarget(id: $id, validFrom: $validFrom, kcal: $kcal, proteinG: $proteinG, carbsG: $carbsG, fatG: $fatG, origin: $origin, createdAt: $createdAt, validTo: $validTo, setBy: $setBy, calculation: $calculation)';
}


}

/// @nodoc
abstract mixin class _$NutritionTargetCopyWith<$Res> implements $NutritionTargetCopyWith<$Res> {
  factory _$NutritionTargetCopyWith(_NutritionTarget value, $Res Function(_NutritionTarget) _then) = __$NutritionTargetCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime validFrom, int kcal, num proteinG, num carbsG, num fatG, NutritionTargetOrigin origin, DateTime createdAt, DateTime? validTo, Author? setBy, NutritionCalculation? calculation
});


@override $AuthorCopyWith<$Res>? get setBy;@override $NutritionCalculationCopyWith<$Res>? get calculation;

}
/// @nodoc
class __$NutritionTargetCopyWithImpl<$Res>
    implements _$NutritionTargetCopyWith<$Res> {
  __$NutritionTargetCopyWithImpl(this._self, this._then);

  final _NutritionTarget _self;
  final $Res Function(_NutritionTarget) _then;

/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? validFrom = null,Object? kcal = null,Object? proteinG = null,Object? carbsG = null,Object? fatG = null,Object? origin = null,Object? createdAt = null,Object? validTo = freezed,Object? setBy = freezed,Object? calculation = freezed,}) {
  return _then(_NutritionTarget(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,validFrom: null == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime,kcal: null == kcal ? _self.kcal : kcal // ignore: cast_nullable_to_non_nullable
as int,proteinG: null == proteinG ? _self.proteinG : proteinG // ignore: cast_nullable_to_non_nullable
as num,carbsG: null == carbsG ? _self.carbsG : carbsG // ignore: cast_nullable_to_non_nullable
as num,fatG: null == fatG ? _self.fatG : fatG // ignore: cast_nullable_to_non_nullable
as num,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as NutritionTargetOrigin,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,validTo: freezed == validTo ? _self.validTo : validTo // ignore: cast_nullable_to_non_nullable
as DateTime?,setBy: freezed == setBy ? _self.setBy : setBy // ignore: cast_nullable_to_non_nullable
as Author?,calculation: freezed == calculation ? _self.calculation : calculation // ignore: cast_nullable_to_non_nullable
as NutritionCalculation?,
  ));
}

/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res>? get setBy {
    if (_self.setBy == null) {
    return null;
  }

  return $AuthorCopyWith<$Res>(_self.setBy!, (value) {
    return _then(_self.copyWith(setBy: value));
  });
}/// Create a copy of NutritionTarget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NutritionCalculationCopyWith<$Res>? get calculation {
    if (_self.calculation == null) {
    return null;
  }

  return $NutritionCalculationCopyWith<$Res>(_self.calculation!, (value) {
    return _then(_self.copyWith(calculation: value));
  });
}
}

// dart format on
