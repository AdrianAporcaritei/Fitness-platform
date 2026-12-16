// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weekly_review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeeklyReview {

 String get id;/// The Monday of the reviewed week.
 DateTime get weekStart; int get rating; String get message; Author get coach; DateTime get createdAt; DateTime get updatedAt;/// True only when the caller is the author and the relationship is ACTIVE.
 bool get canEdit;
/// Create a copy of WeeklyReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeeklyReviewCopyWith<WeeklyReview> get copyWith => _$WeeklyReviewCopyWithImpl<WeeklyReview>(this as WeeklyReview, _$identity);

  /// Serializes this WeeklyReview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeeklyReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeeklyReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.weekStart, _this.weekStart) || other.weekStart == _this.weekStart)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.coach, _this.coach) || other.coach == _this.coach)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeeklyReview;
  return Object.hash(runtimeType,_this.id,_this.weekStart,_this.rating,_this.message,_this.coach,_this.createdAt,_this.updatedAt,_this.canEdit);
}

@override
String toString() {
  final _this = this as WeeklyReview;
  return 'WeeklyReview(id: ${_this.id}, weekStart: ${_this.weekStart}, rating: ${_this.rating}, message: ${_this.message}, coach: ${_this.coach}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, canEdit: ${_this.canEdit})';
}


}

/// @nodoc
abstract mixin class $WeeklyReviewCopyWith<$Res>  {
  factory $WeeklyReviewCopyWith(WeeklyReview value, $Res Function(WeeklyReview) _then) = _$WeeklyReviewCopyWithImpl;
@useResult
$Res call({
 String id, DateTime weekStart, int rating, String message, Author coach, DateTime createdAt, DateTime updatedAt, bool canEdit
});


$AuthorCopyWith<$Res> get coach;

}
/// @nodoc
class _$WeeklyReviewCopyWithImpl<$Res>
    implements $WeeklyReviewCopyWith<$Res> {
  _$WeeklyReviewCopyWithImpl(this._self, this._then);

  final WeeklyReview _self;
  final $Res Function(WeeklyReview) _then;

/// Create a copy of WeeklyReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? weekStart = null,Object? rating = null,Object? message = null,Object? coach = null,Object? createdAt = null,Object? updatedAt = null,Object? canEdit = null,}) {
  return _then(WeeklyReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,coach: null == coach ? _self.coach : coach // ignore: cast_nullable_to_non_nullable
as Author,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of WeeklyReview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res> get coach {
  
  return $AuthorCopyWith<$Res>(_self.coach, (value) {
    return _then(_self.copyWith(coach: value));
  });
}
}


/// Adds pattern-matching-related methods to [WeeklyReview].
extension WeeklyReviewPatterns on WeeklyReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeeklyReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeeklyReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeeklyReview value)  $default,){
final _that = this;
switch (_that) {
case _WeeklyReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeeklyReview value)?  $default,){
final _that = this;
switch (_that) {
case _WeeklyReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime weekStart,  int rating,  String message,  Author coach,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeeklyReview() when $default != null:
return $default(_that.id,_that.weekStart,_that.rating,_that.message,_that.coach,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime weekStart,  int rating,  String message,  Author coach,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)  $default,) {final _that = this;
switch (_that) {
case _WeeklyReview():
return $default(_that.id,_that.weekStart,_that.rating,_that.message,_that.coach,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime weekStart,  int rating,  String message,  Author coach,  DateTime createdAt,  DateTime updatedAt,  bool canEdit)?  $default,) {final _that = this;
switch (_that) {
case _WeeklyReview() when $default != null:
return $default(_that.id,_that.weekStart,_that.rating,_that.message,_that.coach,_that.createdAt,_that.updatedAt,_that.canEdit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WeeklyReview implements WeeklyReview {
  const _WeeklyReview({required this.id, required this.weekStart, required this.rating, required this.message, required this.coach, required this.createdAt, required this.updatedAt, required this.canEdit});
  factory _WeeklyReview.fromJson(Map<String, dynamic> json) => _$WeeklyReviewFromJson(json);

@override final  String id;
/// The Monday of the reviewed week.
@override final  DateTime weekStart;
@override final  int rating;
@override final  String message;
@override final  Author coach;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
/// True only when the caller is the author and the relationship is ACTIVE.
@override final  bool canEdit;

/// Create a copy of WeeklyReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeeklyReviewCopyWith<_WeeklyReview> get copyWith => __$WeeklyReviewCopyWithImpl<_WeeklyReview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeeklyReviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeeklyReview&&(identical(other.id, id) || other.id == id)&&(identical(other.weekStart, weekStart) || other.weekStart == weekStart)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.message, message) || other.message == message)&&(identical(other.coach, coach) || other.coach == coach)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,weekStart,rating,message,coach,createdAt,updatedAt,canEdit);
}

@override
String toString() {
    return 'WeeklyReview(id: $id, weekStart: $weekStart, rating: $rating, message: $message, coach: $coach, createdAt: $createdAt, updatedAt: $updatedAt, canEdit: $canEdit)';
}


}

/// @nodoc
abstract mixin class _$WeeklyReviewCopyWith<$Res> implements $WeeklyReviewCopyWith<$Res> {
  factory _$WeeklyReviewCopyWith(_WeeklyReview value, $Res Function(_WeeklyReview) _then) = __$WeeklyReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime weekStart, int rating, String message, Author coach, DateTime createdAt, DateTime updatedAt, bool canEdit
});


@override $AuthorCopyWith<$Res> get coach;

}
/// @nodoc
class __$WeeklyReviewCopyWithImpl<$Res>
    implements _$WeeklyReviewCopyWith<$Res> {
  __$WeeklyReviewCopyWithImpl(this._self, this._then);

  final _WeeklyReview _self;
  final $Res Function(_WeeklyReview) _then;

/// Create a copy of WeeklyReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? weekStart = null,Object? rating = null,Object? message = null,Object? coach = null,Object? createdAt = null,Object? updatedAt = null,Object? canEdit = null,}) {
  return _then(_WeeklyReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,weekStart: null == weekStart ? _self.weekStart : weekStart // ignore: cast_nullable_to_non_nullable
as DateTime,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as int,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,coach: null == coach ? _self.coach : coach // ignore: cast_nullable_to_non_nullable
as Author,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of WeeklyReview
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
