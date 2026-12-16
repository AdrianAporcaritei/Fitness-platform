// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nutrition_day_reviews.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NutritionDayReviews {

 DateTime get date;/// Every coach's feedback for the day, oldest `createdAt` first.
 List<NutritionDayReview> get items;/// True only for a COACH with write access (ACTIVE) when the day is not in the future and not before the current relationship started.
///
 bool get canWrite;
/// Create a copy of NutritionDayReviews
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NutritionDayReviewsCopyWith<NutritionDayReviews> get copyWith => _$NutritionDayReviewsCopyWithImpl<NutritionDayReviews>(this as NutritionDayReviews, _$identity);

  /// Serializes this NutritionDayReviews to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NutritionDayReviews;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NutritionDayReviews&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.canWrite, _this.canWrite) || other.canWrite == _this.canWrite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NutritionDayReviews;
  return Object.hash(runtimeType,_this.date,const DeepCollectionEquality().hash(_this.items),_this.canWrite);
}

@override
String toString() {
  final _this = this as NutritionDayReviews;
  return 'NutritionDayReviews(date: ${_this.date}, items: ${_this.items}, canWrite: ${_this.canWrite})';
}


}

/// @nodoc
abstract mixin class $NutritionDayReviewsCopyWith<$Res>  {
  factory $NutritionDayReviewsCopyWith(NutritionDayReviews value, $Res Function(NutritionDayReviews) _then) = _$NutritionDayReviewsCopyWithImpl;
@useResult
$Res call({
 DateTime date, List<NutritionDayReview> items, bool canWrite
});




}
/// @nodoc
class _$NutritionDayReviewsCopyWithImpl<$Res>
    implements $NutritionDayReviewsCopyWith<$Res> {
  _$NutritionDayReviewsCopyWithImpl(this._self, this._then);

  final NutritionDayReviews _self;
  final $Res Function(NutritionDayReviews) _then;

/// Create a copy of NutritionDayReviews
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? items = null,Object? canWrite = null,}) {
  return _then(NutritionDayReviews(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<NutritionDayReview>,canWrite: null == canWrite ? _self.canWrite : canWrite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NutritionDayReviews].
extension NutritionDayReviewsPatterns on NutritionDayReviews {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NutritionDayReviews value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NutritionDayReviews() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NutritionDayReviews value)  $default,){
final _that = this;
switch (_that) {
case _NutritionDayReviews():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NutritionDayReviews value)?  $default,){
final _that = this;
switch (_that) {
case _NutritionDayReviews() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  List<NutritionDayReview> items,  bool canWrite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NutritionDayReviews() when $default != null:
return $default(_that.date,_that.items,_that.canWrite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  List<NutritionDayReview> items,  bool canWrite)  $default,) {final _that = this;
switch (_that) {
case _NutritionDayReviews():
return $default(_that.date,_that.items,_that.canWrite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  List<NutritionDayReview> items,  bool canWrite)?  $default,) {final _that = this;
switch (_that) {
case _NutritionDayReviews() when $default != null:
return $default(_that.date,_that.items,_that.canWrite);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NutritionDayReviews implements NutritionDayReviews {
  const _NutritionDayReviews({required this.date, required  List<NutritionDayReview> items, required this.canWrite}): _items = items;
  factory _NutritionDayReviews.fromJson(Map<String, dynamic> json) => _$NutritionDayReviewsFromJson(json);

@override final  DateTime date;
/// Every coach's feedback for the day, oldest `createdAt` first.
 final  List<NutritionDayReview> _items;
/// Every coach's feedback for the day, oldest `createdAt` first.
@override List<NutritionDayReview> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// True only for a COACH with write access (ACTIVE) when the day is not in the future and not before the current relationship started.
///
@override final  bool canWrite;

/// Create a copy of NutritionDayReviews
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NutritionDayReviewsCopyWith<_NutritionDayReviews> get copyWith => __$NutritionDayReviewsCopyWithImpl<_NutritionDayReviews>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NutritionDayReviewsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NutritionDayReviews&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.canWrite, canWrite) || other.canWrite == canWrite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_items),canWrite);
}

@override
String toString() {
    return 'NutritionDayReviews(date: $date, items: $items, canWrite: $canWrite)';
}


}

/// @nodoc
abstract mixin class _$NutritionDayReviewsCopyWith<$Res> implements $NutritionDayReviewsCopyWith<$Res> {
  factory _$NutritionDayReviewsCopyWith(_NutritionDayReviews value, $Res Function(_NutritionDayReviews) _then) = __$NutritionDayReviewsCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, List<NutritionDayReview> items, bool canWrite
});




}
/// @nodoc
class __$NutritionDayReviewsCopyWithImpl<$Res>
    implements _$NutritionDayReviewsCopyWith<$Res> {
  __$NutritionDayReviewsCopyWithImpl(this._self, this._then);

  final _NutritionDayReviews _self;
  final $Res Function(_NutritionDayReviews) _then;

/// Create a copy of NutritionDayReviews
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? items = null,Object? canWrite = null,}) {
  return _then(_NutritionDayReviews(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<NutritionDayReview>,canWrite: null == canWrite ? _self.canWrite : canWrite // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
