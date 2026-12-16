// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nutrition_day_review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NutritionDayReview {

 String get id; DateTime get day; NutritionVerdict get verdict; String? get message; Author get coach; DateTime get createdAt; DateTime get updatedAt;/// True only when the caller is the author, a COACH, and the relationship is ACTIVE.
 bool get canEdit;
/// Create a copy of NutritionDayReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NutritionDayReviewCopyWith<NutritionDayReview> get copyWith => _$NutritionDayReviewCopyWithImpl<NutritionDayReview>(this as NutritionDayReview, _$identity);

  /// Serializes this NutritionDayReview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NutritionDayReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NutritionDayReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.verdict, _this.verdict) || other.verdict == _this.verdict)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.coach, _this.coach) || other.coach == _this.coach)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NutritionDayReview;
  return Object.hash(runtimeType,_this.id,_this.day,_this.verdict,_this.message,_this.coach,_this.createdAt,_this.updatedAt,_this.canEdit);
}

@override
String toString() {
  final _this = this as NutritionDayReview;
  return 'NutritionDayReview(id: ${_this.id}, day: ${_this.day}, verdict: ${_this.verdict}, message: ${_this.message}, coach: ${_this.coach}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, canEdit: ${_this.canEdit})';
}


}

/// @nodoc
abstract mixin class $NutritionDayReviewCopyWith<$Res>  {
  factory $NutritionDayReviewCopyWith(NutritionDayReview value, $Res Function(NutritionDayReview) _then) = _$NutritionDayReviewCopyWithImpl;
@useResult
$Res call({
 String id, DateTime day, NutritionVerdict verdict, String? message, Author coach, DateTime createdAt, DateTime updatedAt, bool canEdit
});


$AuthorCopyWith<$Res> get coach;

}
/// @nodoc
class _$NutritionDayReviewCopyWithImpl<$Res>
    implements $NutritionDayReviewCopyWith<$Res> {
  _$NutritionDayReviewCopyWithImpl(this._self, this._then);

  final NutritionDayReview _self;
  final $Res Function(NutritionDayReview) _then;

/// Create a copy of NutritionDayReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? day = null,Object? verdict = null,Object? message = freezed,Object? coach = null,Object? createdAt = null,Object? updatedAt = null,Object? canEdit = null,}) {
  return _then(NutritionDayReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as NutritionVerdict,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,coach: null == coach ? _self.coach : coach // ignore: cast_nullable_to_non_nullable
as Author,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of NutritionDayReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res> get coach {
  
  return $AuthorCopyWith<$Res>(_self.coach, (value) {
    return _then(_self.copyWith(coach: value));
  });
}
}


/// Adds pattern-matching-related methods to [NutritionDayReview].
extension NutritionDayReviewPatterns on NutritionDayReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NutritionDayReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NutritionDayReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NutritionDayReview value)  $default,){
final _that = this;
switch (_that) {
case _NutritionDayReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NutritionDayReview value)?  $default,){
final _that = this;
switch (_that) {
case _NutritionDayReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime day,  NutritionVerdict verdict,  String? message,  Author coach,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NutritionDayReview() when $default != null:
return $default(_that.id,_that.day,_that.verdict,_that.message,_that.coach,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime day,  NutritionVerdict verdict,  String? message,  Author coach,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)  $default,) {final _that = this;
switch (_that) {
case _NutritionDayReview():
return $default(_that.id,_that.day,_that.verdict,_that.message,_that.coach,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime day,  NutritionVerdict verdict,  String? message,  Author coach,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)?  $default,) {final _that = this;
switch (_that) {
case _NutritionDayReview() when $default != null:
return $default(_that.id,_that.day,_that.verdict,_that.message,_that.coach,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NutritionDayReview implements NutritionDayReview {
  const _NutritionDayReview({required this.id, required this.day, required this.verdict, required this.message, required this.coach, required this.createdAt, required this.updatedAt, required this.canEdit});
  factory _NutritionDayReview.fromJson(Map<String, dynamic> json) => _$NutritionDayReviewFromJson(json);

@override final  String id;
@override final  DateTime day;
@override final  NutritionVerdict verdict;
@override final  String? message;
@override final  Author coach;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
/// True only when the caller is the author, a COACH, and the relationship is ACTIVE.
@override final  bool canEdit;

/// Create a copy of NutritionDayReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NutritionDayReviewCopyWith<_NutritionDayReview> get copyWith => __$NutritionDayReviewCopyWithImpl<_NutritionDayReview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NutritionDayReviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NutritionDayReview&&(identical(other.id, id) || other.id == id)&&(identical(other.day, day) || other.day == day)&&(identical(other.verdict, verdict) || other.verdict == verdict)&&(identical(other.message, message) || other.message == message)&&(identical(other.coach, coach) || other.coach == coach)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,day,verdict,message,coach,createdAt,updatedAt,canEdit);
}

@override
String toString() {
    return 'NutritionDayReview(id: $id, day: $day, verdict: $verdict, message: $message, coach: $coach, createdAt: $createdAt, updatedAt: $updatedAt, canEdit: $canEdit)';
}


}

/// @nodoc
abstract mixin class _$NutritionDayReviewCopyWith<$Res> implements $NutritionDayReviewCopyWith<$Res> {
  factory _$NutritionDayReviewCopyWith(_NutritionDayReview value, $Res Function(_NutritionDayReview) _then) = __$NutritionDayReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime day, NutritionVerdict verdict, String? message, Author coach, DateTime createdAt, DateTime updatedAt, bool canEdit
});


@override $AuthorCopyWith<$Res> get coach;

}
/// @nodoc
class __$NutritionDayReviewCopyWithImpl<$Res>
    implements _$NutritionDayReviewCopyWith<$Res> {
  __$NutritionDayReviewCopyWithImpl(this._self, this._then);

  final _NutritionDayReview _self;
  final $Res Function(_NutritionDayReview) _then;

/// Create a copy of NutritionDayReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? day = null,Object? verdict = null,Object? message = freezed,Object? coach = null,Object? createdAt = null,Object? updatedAt = null,Object? canEdit = null,}) {
  return _then(_NutritionDayReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as NutritionVerdict,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,coach: null == coach ? _self.coach : coach // ignore: cast_nullable_to_non_nullable
as Author,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of NutritionDayReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res> get coach {
  
  return $AuthorCopyWith<$Res>(_self.coach, (value) {
    return _then(_self.copyWith(coach: value));
  });
}
}

// dart format on
