// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_plan_day_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealPlanDayRequest {

/// In order; a day may have no meals.
 List<MealRequest> get meals;/// Trimmed; blank is stored as null.
 String? get notes;
/// Create a copy of MealPlanDayRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealPlanDayRequestCopyWith<MealPlanDayRequest> get copyWith => _$MealPlanDayRequestCopyWithImpl<MealPlanDayRequest>(this as MealPlanDayRequest, _$identity);

  /// Serializes this MealPlanDayRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealPlanDayRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealPlanDayRequest&&const DeepCollectionEquality().equals(other.meals, _this.meals)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealPlanDayRequest;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.meals),_this.notes);
}

@override
String toString() {
  final _this = this as MealPlanDayRequest;
  return 'MealPlanDayRequest(meals: ${_this.meals}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $MealPlanDayRequestCopyWith<$Res>  {
  factory $MealPlanDayRequestCopyWith(MealPlanDayRequest value, $Res Function(MealPlanDayRequest) _then) = _$MealPlanDayRequestCopyWithImpl;
@useResult
$Res call({
 List<MealRequest> meals, String? notes
});




}
/// @nodoc
class _$MealPlanDayRequestCopyWithImpl<$Res>
    implements $MealPlanDayRequestCopyWith<$Res> {
  _$MealPlanDayRequestCopyWithImpl(this._self, this._then);

  final MealPlanDayRequest _self;
  final $Res Function(MealPlanDayRequest) _then;

/// Create a copy of MealPlanDayRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meals = null,Object? notes = freezed,}) {
  return _then(MealPlanDayRequest(
meals: null == meals ? _self.meals : meals // ignore: cast_nullable_to_non_nullable
as List<MealRequest>,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MealPlanDayRequest].
extension MealPlanDayRequestPatterns on MealPlanDayRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealPlanDayRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealPlanDayRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealPlanDayRequest value)  $default,){
final _that = this;
switch (_that) {
case _MealPlanDayRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealPlanDayRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MealPlanDayRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MealRequest> meals,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealPlanDayRequest() when $default != null:
return $default(_that.meals,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MealRequest> meals,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _MealPlanDayRequest():
return $default(_that.meals,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MealRequest> meals,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _MealPlanDayRequest() when $default != null:
return $default(_that.meals,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealPlanDayRequest implements MealPlanDayRequest {
  const _MealPlanDayRequest({required  List<MealRequest> meals, this.notes}): _meals = meals;
  factory _MealPlanDayRequest.fromJson(Map<String, dynamic> json) => _$MealPlanDayRequestFromJson(json);

/// In order; a day may have no meals.
 final  List<MealRequest> _meals;
/// In order; a day may have no meals.
@override List<MealRequest> get meals {
  if (_meals is EqualUnmodifiableListView) return _meals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_meals);
}

/// Trimmed; blank is stored as null.
@override final  String? notes;

/// Create a copy of MealPlanDayRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealPlanDayRequestCopyWith<_MealPlanDayRequest> get copyWith => __$MealPlanDayRequestCopyWithImpl<_MealPlanDayRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealPlanDayRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealPlanDayRequest&&const DeepCollectionEquality().equals(other.meals, _meals)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_meals),notes);
}

@override
String toString() {
    return 'MealPlanDayRequest(meals: $meals, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$MealPlanDayRequestCopyWith<$Res> implements $MealPlanDayRequestCopyWith<$Res> {
  factory _$MealPlanDayRequestCopyWith(_MealPlanDayRequest value, $Res Function(_MealPlanDayRequest) _then) = __$MealPlanDayRequestCopyWithImpl;
@override @useResult
$Res call({
 List<MealRequest> meals, String? notes
});




}
/// @nodoc
class __$MealPlanDayRequestCopyWithImpl<$Res>
    implements _$MealPlanDayRequestCopyWith<$Res> {
  __$MealPlanDayRequestCopyWithImpl(this._self, this._then);

  final _MealPlanDayRequest _self;
  final $Res Function(_MealPlanDayRequest) _then;

/// Create a copy of MealPlanDayRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meals = null,Object? notes = freezed,}) {
  return _then(_MealPlanDayRequest(
meals: null == meals ? _self._meals : meals // ignore: cast_nullable_to_non_nullable
as List<MealRequest>,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
