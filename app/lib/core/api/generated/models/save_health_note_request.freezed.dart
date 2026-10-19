// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'save_health_note_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SaveHealthNoteRequest {

 HealthNoteType get type;/// Trimmed; must not be blank.
 String get description;/// Must not be in the future (today in the client's own timezone).
 DateTime? get sinceDate;
/// Create a copy of SaveHealthNoteRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaveHealthNoteRequestCopyWith<SaveHealthNoteRequest> get copyWith => _$SaveHealthNoteRequestCopyWithImpl<SaveHealthNoteRequest>(this as SaveHealthNoteRequest, _$identity);

  /// Serializes this SaveHealthNoteRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SaveHealthNoteRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaveHealthNoteRequest&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.sinceDate, _this.sinceDate) || other.sinceDate == _this.sinceDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SaveHealthNoteRequest;
  return Object.hash(runtimeType,_this.type,_this.description,_this.sinceDate);
}

@override
String toString() {
  final _this = this as SaveHealthNoteRequest;
  return 'SaveHealthNoteRequest(type: ${_this.type}, description: ${_this.description}, sinceDate: ${_this.sinceDate})';
}


}

/// @nodoc
abstract mixin class $SaveHealthNoteRequestCopyWith<$Res>  {
  factory $SaveHealthNoteRequestCopyWith(SaveHealthNoteRequest value, $Res Function(SaveHealthNoteRequest) _then) = _$SaveHealthNoteRequestCopyWithImpl;
@useResult
$Res call({
 HealthNoteType type, String description, DateTime? sinceDate
});




}
/// @nodoc
class _$SaveHealthNoteRequestCopyWithImpl<$Res>
    implements $SaveHealthNoteRequestCopyWith<$Res> {
  _$SaveHealthNoteRequestCopyWithImpl(this._self, this._then);

  final SaveHealthNoteRequest _self;
  final $Res Function(SaveHealthNoteRequest) _then;

/// Create a copy of SaveHealthNoteRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? description = null,Object? sinceDate = freezed,}) {
  return _then(SaveHealthNoteRequest(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as HealthNoteType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,sinceDate: freezed == sinceDate ? _self.sinceDate : sinceDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SaveHealthNoteRequest].
extension SaveHealthNoteRequestPatterns on SaveHealthNoteRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SaveHealthNoteRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SaveHealthNoteRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SaveHealthNoteRequest value)  $default,){
final _that = this;
switch (_that) {
case _SaveHealthNoteRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SaveHealthNoteRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SaveHealthNoteRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HealthNoteType type,  String description,  DateTime? sinceDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SaveHealthNoteRequest() when $default != null:
return $default(_that.type,_that.description,_that.sinceDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HealthNoteType type,  String description,  DateTime? sinceDate)  $default,) {final _that = this;
switch (_that) {
case _SaveHealthNoteRequest():
return $default(_that.type,_that.description,_that.sinceDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HealthNoteType type,  String description,  DateTime? sinceDate)?  $default,) {final _that = this;
switch (_that) {
case _SaveHealthNoteRequest() when $default != null:
return $default(_that.type,_that.description,_that.sinceDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SaveHealthNoteRequest implements SaveHealthNoteRequest {
  const _SaveHealthNoteRequest({required this.type, required this.description, this.sinceDate});
  factory _SaveHealthNoteRequest.fromJson(Map<String, dynamic> json) => _$SaveHealthNoteRequestFromJson(json);

@override final  HealthNoteType type;
/// Trimmed; must not be blank.
@override final  String description;
/// Must not be in the future (today in the client's own timezone).
@override final  DateTime? sinceDate;

/// Create a copy of SaveHealthNoteRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaveHealthNoteRequestCopyWith<_SaveHealthNoteRequest> get copyWith => __$SaveHealthNoteRequestCopyWithImpl<_SaveHealthNoteRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaveHealthNoteRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaveHealthNoteRequest&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.sinceDate, sinceDate) || other.sinceDate == sinceDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,description,sinceDate);
}

@override
String toString() {
    return 'SaveHealthNoteRequest(type: $type, description: $description, sinceDate: $sinceDate)';
}


}

/// @nodoc
abstract mixin class _$SaveHealthNoteRequestCopyWith<$Res> implements $SaveHealthNoteRequestCopyWith<$Res> {
  factory _$SaveHealthNoteRequestCopyWith(_SaveHealthNoteRequest value, $Res Function(_SaveHealthNoteRequest) _then) = __$SaveHealthNoteRequestCopyWithImpl;
@override @useResult
$Res call({
 HealthNoteType type, String description, DateTime? sinceDate
});




}
/// @nodoc
class __$SaveHealthNoteRequestCopyWithImpl<$Res>
    implements _$SaveHealthNoteRequestCopyWith<$Res> {
  __$SaveHealthNoteRequestCopyWithImpl(this._self, this._then);

  final _SaveHealthNoteRequest _self;
  final $Res Function(_SaveHealthNoteRequest) _then;

/// Create a copy of SaveHealthNoteRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? description = null,Object? sinceDate = freezed,}) {
  return _then(_SaveHealthNoteRequest(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as HealthNoteType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,sinceDate: freezed == sinceDate ? _self.sinceDate : sinceDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
