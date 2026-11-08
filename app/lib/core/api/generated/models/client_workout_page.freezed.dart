// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_workout_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientWorkoutPage {

 List<ClientWorkoutSummary> get items; int get page; int get size; int get totalItems; int get totalPages;
/// Create a copy of ClientWorkoutPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientWorkoutPageCopyWith<ClientWorkoutPage> get copyWith => _$ClientWorkoutPageCopyWithImpl<ClientWorkoutPage>(this as ClientWorkoutPage, _$identity);

  /// Serializes this ClientWorkoutPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientWorkoutPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientWorkoutPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.totalItems, _this.totalItems) || other.totalItems == _this.totalItems)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientWorkoutPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.page,_this.size,_this.totalItems,_this.totalPages);
}

@override
String toString() {
  final _this = this as ClientWorkoutPage;
  return 'ClientWorkoutPage(items: ${_this.items}, page: ${_this.page}, size: ${_this.size}, totalItems: ${_this.totalItems}, totalPages: ${_this.totalPages})';
}


}

/// @nodoc
abstract mixin class $ClientWorkoutPageCopyWith<$Res>  {
  factory $ClientWorkoutPageCopyWith(ClientWorkoutPage value, $Res Function(ClientWorkoutPage) _then) = _$ClientWorkoutPageCopyWithImpl;
@useResult
$Res call({
 List<ClientWorkoutSummary> items, int page, int size, int totalItems, int totalPages
});




}
/// @nodoc
class _$ClientWorkoutPageCopyWithImpl<$Res>
    implements $ClientWorkoutPageCopyWith<$Res> {
  _$ClientWorkoutPageCopyWithImpl(this._self, this._then);

  final ClientWorkoutPage _self;
  final $Res Function(ClientWorkoutPage) _then;

/// Create a copy of ClientWorkoutPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? size = null,Object? totalItems = null,Object? totalPages = null,}) {
  return _then(ClientWorkoutPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ClientWorkoutSummary>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientWorkoutPage].
extension ClientWorkoutPagePatterns on ClientWorkoutPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientWorkoutPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientWorkoutPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientWorkoutPage value)  $default,){
final _that = this;
switch (_that) {
case _ClientWorkoutPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientWorkoutPage value)?  $default,){
final _that = this;
switch (_that) {
case _ClientWorkoutPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ClientWorkoutSummary> items,  int page,  int size,  int totalItems,  int totalPages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientWorkoutPage() when $default != null:
return $default(_that.items,_that.page,_that.size,_that.totalItems,_that.totalPages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ClientWorkoutSummary> items,  int page,  int size,  int totalItems,  int totalPages)  $default,) {final _that = this;
switch (_that) {
case _ClientWorkoutPage():
return $default(_that.items,_that.page,_that.size,_that.totalItems,_that.totalPages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ClientWorkoutSummary> items,  int page,  int size,  int totalItems,  int totalPages)?  $default,) {final _that = this;
switch (_that) {
case _ClientWorkoutPage() when $default != null:
return $default(_that.items,_that.page,_that.size,_that.totalItems,_that.totalPages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientWorkoutPage implements ClientWorkoutPage {
  const _ClientWorkoutPage({required  List<ClientWorkoutSummary> items, required this.page, required this.size, required this.totalItems, required this.totalPages}): _items = items;
  factory _ClientWorkoutPage.fromJson(Map<String, dynamic> json) => _$ClientWorkoutPageFromJson(json);

 final  List<ClientWorkoutSummary> _items;
@override List<ClientWorkoutSummary> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int size;
@override final  int totalItems;
@override final  int totalPages;

/// Create a copy of ClientWorkoutPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientWorkoutPageCopyWith<_ClientWorkoutPage> get copyWith => __$ClientWorkoutPageCopyWithImpl<_ClientWorkoutPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientWorkoutPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientWorkoutPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.size, size) || other.size == size)&&(identical(other.totalItems, totalItems) || other.totalItems == totalItems)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,size,totalItems,totalPages);
}

@override
String toString() {
    return 'ClientWorkoutPage(items: $items, page: $page, size: $size, totalItems: $totalItems, totalPages: $totalPages)';
}


}

/// @nodoc
abstract mixin class _$ClientWorkoutPageCopyWith<$Res> implements $ClientWorkoutPageCopyWith<$Res> {
  factory _$ClientWorkoutPageCopyWith(_ClientWorkoutPage value, $Res Function(_ClientWorkoutPage) _then) = __$ClientWorkoutPageCopyWithImpl;
@override @useResult
$Res call({
 List<ClientWorkoutSummary> items, int page, int size, int totalItems, int totalPages
});




}
/// @nodoc
class __$ClientWorkoutPageCopyWithImpl<$Res>
    implements _$ClientWorkoutPageCopyWith<$Res> {
  __$ClientWorkoutPageCopyWithImpl(this._self, this._then);

  final _ClientWorkoutPage _self;
  final $Res Function(_ClientWorkoutPage) _then;

/// Create a copy of ClientWorkoutPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? size = null,Object? totalItems = null,Object? totalPages = null,}) {
  return _then(_ClientWorkoutPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ClientWorkoutSummary>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
