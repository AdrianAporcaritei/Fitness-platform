// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meal_plan_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MealPlanSummary {

 String get id; String get name; String? get description; int get cycleDays; DateTime get updatedAt;
/// Create a copy of MealPlanSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MealPlanSummaryCopyWith<MealPlanSummary> get copyWith => _$MealPlanSummaryCopyWithImpl<MealPlanSummary>(this as MealPlanSummary, _$identity);

  /// Serializes this MealPlanSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MealPlanSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MealPlanSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.cycleDays, _this.cycleDays) || other.cycleDays == _this.cycleDays)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MealPlanSummary;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.cycleDays,_this.updatedAt);
}

@override
String toString() {
  final _this = this as MealPlanSummary;
  return 'MealPlanSummary(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, cycleDays: ${_this.cycleDays}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $MealPlanSummaryCopyWith<$Res>  {
  factory $MealPlanSummaryCopyWith(MealPlanSummary value, $Res Function(MealPlanSummary) _then) = _$MealPlanSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, int cycleDays, DateTime updatedAt
});




}
/// @nodoc
class _$MealPlanSummaryCopyWithImpl<$Res>
    implements $MealPlanSummaryCopyWith<$Res> {
  _$MealPlanSummaryCopyWithImpl(this._self, this._then);

  final MealPlanSummary _self;
  final $Res Function(MealPlanSummary) _then;

/// Create a copy of MealPlanSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? cycleDays = null,Object? updatedAt = null,}) {
  return _then(MealPlanSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,cycleDays: null == cycleDays ? _self.cycleDays : cycleDays // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [MealPlanSummary].
extension MealPlanSummaryPatterns on MealPlanSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MealPlanSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MealPlanSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MealPlanSummary value)  $default,){
final _that = this;
switch (_that) {
case _MealPlanSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MealPlanSummary value)?  $default,){
final _that = this;
switch (_that) {
case _MealPlanSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int cycleDays,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MealPlanSummary() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.cycleDays,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? description,  int cycleDays,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _MealPlanSummary():
return $default(_that.id,_that.name,_that.description,_that.cycleDays,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? description,  int cycleDays,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _MealPlanSummary() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.cycleDays,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MealPlanSummary implements MealPlanSummary {
  const _MealPlanSummary({required this.id, required this.name, required this.description, required this.cycleDays, required this.updatedAt});
  factory _MealPlanSummary.fromJson(Map<String, dynamic> json) => _$MealPlanSummaryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
@override final  int cycleDays;
@override final  DateTime updatedAt;

/// Create a copy of MealPlanSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MealPlanSummaryCopyWith<_MealPlanSummary> get copyWith => __$MealPlanSummaryCopyWithImpl<_MealPlanSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MealPlanSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MealPlanSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.cycleDays, cycleDays) || other.cycleDays == cycleDays)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,cycleDays,updatedAt);
}

@override
String toString() {
    return 'MealPlanSummary(id: $id, name: $name, description: $description, cycleDays: $cycleDays, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$MealPlanSummaryCopyWith<$Res> implements $MealPlanSummaryCopyWith<$Res> {
  factory _$MealPlanSummaryCopyWith(_MealPlanSummary value, $Res Function(_MealPlanSummary) _then) = __$MealPlanSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, int cycleDays, DateTime updatedAt
});




}
/// @nodoc
class __$MealPlanSummaryCopyWithImpl<$Res>
    implements _$MealPlanSummaryCopyWith<$Res> {
  __$MealPlanSummaryCopyWithImpl(this._self, this._then);

  final _MealPlanSummary _self;
  final $Res Function(_MealPlanSummary) _then;

/// Create a copy of MealPlanSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? cycleDays = null,Object? updatedAt = null,}) {
  return _then(_MealPlanSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,cycleDays: null == cycleDays ? _self.cycleDays : cycleDays // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
