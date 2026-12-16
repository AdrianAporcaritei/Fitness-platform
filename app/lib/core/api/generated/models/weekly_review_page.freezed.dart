// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weekly_review_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WeeklyReviewPage {

 List<WeeklyReview> get items; int get page; int get size; int get totalItems; int get totalPages;/// The Monday of the client's current week in their time zone.
 DateTime get currentWeekStart;/// The Monday of the week the current relationship started, in the client's time zone; null when the client has no current relationship.
///
 DateTime? get firstWeekStart;
/// Create a copy of WeeklyReviewPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeeklyReviewPageCopyWith<WeeklyReviewPage> get copyWith => _$WeeklyReviewPageCopyWithImpl<WeeklyReviewPage>(this as WeeklyReviewPage, _$identity);

  /// Serializes this WeeklyReviewPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeeklyReviewPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeeklyReviewPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.totalItems, _this.totalItems) || other.totalItems == _this.totalItems)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages)&&(identical(other.currentWeekStart, _this.currentWeekStart) || other.currentWeekStart == _this.currentWeekStart)&&(identical(other.firstWeekStart, _this.firstWeekStart) || other.firstWeekStart == _this.firstWeekStart));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeeklyReviewPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.page,_this.size,_this.totalItems,_this.totalPages,_this.currentWeekStart,_this.firstWeekStart);
}

@override
String toString() {
  final _this = this as WeeklyReviewPage;
  return 'WeeklyReviewPage(items: ${_this.items}, page: ${_this.page}, size: ${_this.size}, totalItems: ${_this.totalItems}, totalPages: ${_this.totalPages}, currentWeekStart: ${_this.currentWeekStart}, firstWeekStart: ${_this.firstWeekStart})';
}


}

/// @nodoc
abstract mixin class $WeeklyReviewPageCopyWith<$Res>  {
  factory $WeeklyReviewPageCopyWith(WeeklyReviewPage value, $Res Function(WeeklyReviewPage) _then) = _$WeeklyReviewPageCopyWithImpl;
@useResult
$Res call({
 List<WeeklyReview> items, int page, int size, int totalItems, int totalPages, DateTime currentWeekStart, DateTime? firstWeekStart
});




}
/// @nodoc
class _$WeeklyReviewPageCopyWithImpl<$Res>
    implements $WeeklyReviewPageCopyWith<$Res> {
  _$WeeklyReviewPageCopyWithImpl(this._self, this._then);

  final WeeklyReviewPage _self;
  final $Res Function(WeeklyReviewPage) _then;

/// Create a copy of WeeklyReviewPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? size = null,Object? totalItems = null,Object? totalPages = null,Object? currentWeekStart = null,Object? firstWeekStart = freezed,}) {
  return _then(WeeklyReviewPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<WeeklyReview>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,currentWeekStart: null == currentWeekStart ? _self.currentWeekStart : currentWeekStart // ignore: cast_nullable_to_non_nullable
as DateTime,firstWeekStart: freezed == firstWeekStart ? _self.firstWeekStart : firstWeekStart // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [WeeklyReviewPage].
extension WeeklyReviewPagePatterns on WeeklyReviewPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeeklyReviewPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeeklyReviewPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeeklyReviewPage value)  $default,){
final _that = this;
switch (_that) {
case _WeeklyReviewPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeeklyReviewPage value)?  $default,){
final _that = this;
switch (_that) {
case _WeeklyReviewPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WeeklyReview> items,  int page,  int size,  int totalItems,  int totalPages,  DateTime currentWeekStart,  DateTime? firstWeekStart)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeeklyReviewPage() when $default != null:
return $default(_that.items,_that.page,_that.size,_that.totalItems,_that.totalPages,_that.currentWeekStart,_that.firstWeekStart);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WeeklyReview> items,  int page,  int size,  int totalItems,  int totalPages,  DateTime currentWeekStart,  DateTime? firstWeekStart)  $default,) {final _that = this;
switch (_that) {
case _WeeklyReviewPage():
return $default(_that.items,_that.page,_that.size,_that.totalItems,_that.totalPages,_that.currentWeekStart,_that.firstWeekStart);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WeeklyReview> items,  int page,  int size,  int totalItems,  int totalPages,  DateTime currentWeekStart,  DateTime? firstWeekStart)?  $default,) {final _that = this;
switch (_that) {
case _WeeklyReviewPage() when $default != null:
return $default(_that.items,_that.page,_that.size,_that.totalItems,_that.totalPages,_that.currentWeekStart,_that.firstWeekStart);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WeeklyReviewPage implements WeeklyReviewPage {
  const _WeeklyReviewPage({required  List<WeeklyReview> items, required this.page, required this.size, required this.totalItems, required this.totalPages, required this.currentWeekStart, required this.firstWeekStart}): _items = items;
  factory _WeeklyReviewPage.fromJson(Map<String, dynamic> json) => _$WeeklyReviewPageFromJson(json);

 final  List<WeeklyReview> _items;
@override List<WeeklyReview> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int size;
@override final  int totalItems;
@override final  int totalPages;
/// The Monday of the client's current week in their time zone.
@override final  DateTime currentWeekStart;
/// The Monday of the week the current relationship started, in the client's time zone; null when the client has no current relationship.
///
@override final  DateTime? firstWeekStart;

/// Create a copy of WeeklyReviewPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeeklyReviewPageCopyWith<_WeeklyReviewPage> get copyWith => __$WeeklyReviewPageCopyWithImpl<_WeeklyReviewPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeeklyReviewPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeeklyReviewPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.size, size) || other.size == size)&&(identical(other.totalItems, totalItems) || other.totalItems == totalItems)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages)&&(identical(other.currentWeekStart, currentWeekStart) || other.currentWeekStart == currentWeekStart)&&(identical(other.firstWeekStart, firstWeekStart) || other.firstWeekStart == firstWeekStart));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,size,totalItems,totalPages,currentWeekStart,firstWeekStart);
}

@override
String toString() {
    return 'WeeklyReviewPage(items: $items, page: $page, size: $size, totalItems: $totalItems, totalPages: $totalPages, currentWeekStart: $currentWeekStart, firstWeekStart: $firstWeekStart)';
}


}

/// @nodoc
abstract mixin class _$WeeklyReviewPageCopyWith<$Res> implements $WeeklyReviewPageCopyWith<$Res> {
  factory _$WeeklyReviewPageCopyWith(_WeeklyReviewPage value, $Res Function(_WeeklyReviewPage) _then) = __$WeeklyReviewPageCopyWithImpl;
@override @useResult
$Res call({
 List<WeeklyReview> items, int page, int size, int totalItems, int totalPages, DateTime currentWeekStart, DateTime? firstWeekStart
});




}
/// @nodoc
class __$WeeklyReviewPageCopyWithImpl<$Res>
    implements _$WeeklyReviewPageCopyWith<$Res> {
  __$WeeklyReviewPageCopyWithImpl(this._self, this._then);

  final _WeeklyReviewPage _self;
  final $Res Function(_WeeklyReviewPage) _then;

/// Create a copy of WeeklyReviewPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? size = null,Object? totalItems = null,Object? totalPages = null,Object? currentWeekStart = null,Object? firstWeekStart = freezed,}) {
  return _then(_WeeklyReviewPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<WeeklyReview>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,currentWeekStart: null == currentWeekStart ? _self.currentWeekStart : currentWeekStart // ignore: cast_nullable_to_non_nullable
as DateTime,firstWeekStart: freezed == firstWeekStart ? _self.firstWeekStart : firstWeekStart // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
