// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary_notes_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiaryNotesRequest {

/// Trimmed; blank or null clears the notes.
 String? get notes;
/// Create a copy of DiaryNotesRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryNotesRequestCopyWith<DiaryNotesRequest> get copyWith => _$DiaryNotesRequestCopyWithImpl<DiaryNotesRequest>(this as DiaryNotesRequest, _$identity);

  /// Serializes this DiaryNotesRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryNotesRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryNotesRequest&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryNotesRequest;
  return Object.hash(runtimeType,_this.notes);
}

@override
String toString() {
  final _this = this as DiaryNotesRequest;
  return 'DiaryNotesRequest(notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $DiaryNotesRequestCopyWith<$Res>  {
  factory $DiaryNotesRequestCopyWith(DiaryNotesRequest value, $Res Function(DiaryNotesRequest) _then) = _$DiaryNotesRequestCopyWithImpl;
@useResult
$Res call({
 String? notes
});




}
/// @nodoc
class _$DiaryNotesRequestCopyWithImpl<$Res>
    implements $DiaryNotesRequestCopyWith<$Res> {
  _$DiaryNotesRequestCopyWithImpl(this._self, this._then);

  final DiaryNotesRequest _self;
  final $Res Function(DiaryNotesRequest) _then;

/// Create a copy of DiaryNotesRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notes = freezed,}) {
  return _then(DiaryNotesRequest(
notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DiaryNotesRequest].
extension DiaryNotesRequestPatterns on DiaryNotesRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryNotesRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryNotesRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryNotesRequest value)  $default,){
final _that = this;
switch (_that) {
case _DiaryNotesRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryNotesRequest value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryNotesRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryNotesRequest() when $default != null:
return $default(_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? notes)  $default,) {final _that = this;
switch (_that) {
case _DiaryNotesRequest():
return $default(_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? notes)?  $default,) {final _that = this;
switch (_that) {
case _DiaryNotesRequest() when $default != null:
return $default(_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryNotesRequest implements DiaryNotesRequest {
  const _DiaryNotesRequest({required this.notes});
  factory _DiaryNotesRequest.fromJson(Map<String, dynamic> json) => _$DiaryNotesRequestFromJson(json);

/// Trimmed; blank or null clears the notes.
@override final  String? notes;

/// Create a copy of DiaryNotesRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryNotesRequestCopyWith<_DiaryNotesRequest> get copyWith => __$DiaryNotesRequestCopyWithImpl<_DiaryNotesRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryNotesRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryNotesRequest&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,notes);
}

@override
String toString() {
    return 'DiaryNotesRequest(notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$DiaryNotesRequestCopyWith<$Res> implements $DiaryNotesRequestCopyWith<$Res> {
  factory _$DiaryNotesRequestCopyWith(_DiaryNotesRequest value, $Res Function(_DiaryNotesRequest) _then) = __$DiaryNotesRequestCopyWithImpl;
@override @useResult
$Res call({
 String? notes
});




}
/// @nodoc
class __$DiaryNotesRequestCopyWithImpl<$Res>
    implements _$DiaryNotesRequestCopyWith<$Res> {
  __$DiaryNotesRequestCopyWithImpl(this._self, this._then);

  final _DiaryNotesRequest _self;
  final $Res Function(_DiaryNotesRequest) _then;

/// Create a copy of DiaryNotesRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notes = freezed,}) {
  return _then(_DiaryNotesRequest(
notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
