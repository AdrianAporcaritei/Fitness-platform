// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'change_health_note_active_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChangeHealthNoteActiveRequest {

 bool get active;
/// Create a copy of ChangeHealthNoteActiveRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangeHealthNoteActiveRequestCopyWith<ChangeHealthNoteActiveRequest> get copyWith => _$ChangeHealthNoteActiveRequestCopyWithImpl<ChangeHealthNoteActiveRequest>(this as ChangeHealthNoteActiveRequest, _$identity);

  /// Serializes this ChangeHealthNoteActiveRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChangeHealthNoteActiveRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangeHealthNoteActiveRequest&&(identical(other.active, _this.active) || other.active == _this.active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChangeHealthNoteActiveRequest;
  return Object.hash(runtimeType,_this.active);
}

@override
String toString() {
  final _this = this as ChangeHealthNoteActiveRequest;
  return 'ChangeHealthNoteActiveRequest(active: ${_this.active})';
}


}

/// @nodoc
abstract mixin class $ChangeHealthNoteActiveRequestCopyWith<$Res>  {
  factory $ChangeHealthNoteActiveRequestCopyWith(ChangeHealthNoteActiveRequest value, $Res Function(ChangeHealthNoteActiveRequest) _then) = _$ChangeHealthNoteActiveRequestCopyWithImpl;
@useResult
$Res call({
 bool active
});




}
/// @nodoc
class _$ChangeHealthNoteActiveRequestCopyWithImpl<$Res>
    implements $ChangeHealthNoteActiveRequestCopyWith<$Res> {
  _$ChangeHealthNoteActiveRequestCopyWithImpl(this._self, this._then);

  final ChangeHealthNoteActiveRequest _self;
  final $Res Function(ChangeHealthNoteActiveRequest) _then;

/// Create a copy of ChangeHealthNoteActiveRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? active = null,}) {
  return _then(ChangeHealthNoteActiveRequest(
active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChangeHealthNoteActiveRequest].
extension ChangeHealthNoteActiveRequestPatterns on ChangeHealthNoteActiveRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChangeHealthNoteActiveRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChangeHealthNoteActiveRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChangeHealthNoteActiveRequest value)  $default,){
final _that = this;
switch (_that) {
case _ChangeHealthNoteActiveRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChangeHealthNoteActiveRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ChangeHealthNoteActiveRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChangeHealthNoteActiveRequest() when $default != null:
return $default(_that.active);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool active)  $default,) {final _that = this;
switch (_that) {
case _ChangeHealthNoteActiveRequest():
return $default(_that.active);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool active)?  $default,) {final _that = this;
switch (_that) {
case _ChangeHealthNoteActiveRequest() when $default != null:
return $default(_that.active);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChangeHealthNoteActiveRequest implements ChangeHealthNoteActiveRequest {
  const _ChangeHealthNoteActiveRequest({required this.active});
  factory _ChangeHealthNoteActiveRequest.fromJson(Map<String, dynamic> json) => _$ChangeHealthNoteActiveRequestFromJson(json);

@override final  bool active;

/// Create a copy of ChangeHealthNoteActiveRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangeHealthNoteActiveRequestCopyWith<_ChangeHealthNoteActiveRequest> get copyWith => __$ChangeHealthNoteActiveRequestCopyWithImpl<_ChangeHealthNoteActiveRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChangeHealthNoteActiveRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangeHealthNoteActiveRequest&&(identical(other.active, active) || other.active == active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,active);
}

@override
String toString() {
    return 'ChangeHealthNoteActiveRequest(active: $active)';
}


}

/// @nodoc
abstract mixin class _$ChangeHealthNoteActiveRequestCopyWith<$Res> implements $ChangeHealthNoteActiveRequestCopyWith<$Res> {
  factory _$ChangeHealthNoteActiveRequestCopyWith(_ChangeHealthNoteActiveRequest value, $Res Function(_ChangeHealthNoteActiveRequest) _then) = __$ChangeHealthNoteActiveRequestCopyWithImpl;
@override @useResult
$Res call({
 bool active
});




}
/// @nodoc
class __$ChangeHealthNoteActiveRequestCopyWithImpl<$Res>
    implements _$ChangeHealthNoteActiveRequestCopyWith<$Res> {
  __$ChangeHealthNoteActiveRequestCopyWithImpl(this._self, this._then);

  final _ChangeHealthNoteActiveRequest _self;
  final $Res Function(_ChangeHealthNoteActiveRequest) _then;

/// Create a copy of ChangeHealthNoteActiveRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? active = null,}) {
  return _then(_ChangeHealthNoteActiveRequest(
active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
