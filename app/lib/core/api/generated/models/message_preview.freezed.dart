// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'message_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MessagePreview {

 String get body; DateTime get sentAt; bool get mine;
/// Create a copy of MessagePreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessagePreviewCopyWith<MessagePreview> get copyWith => _$MessagePreviewCopyWithImpl<MessagePreview>(this as MessagePreview, _$identity);

  /// Serializes this MessagePreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MessagePreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MessagePreview&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt)&&(identical(other.mine, _this.mine) || other.mine == _this.mine));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MessagePreview;
  return Object.hash(runtimeType,_this.body,_this.sentAt,_this.mine);
}

@override
String toString() {
  final _this = this as MessagePreview;
  return 'MessagePreview(body: ${_this.body}, sentAt: ${_this.sentAt}, mine: ${_this.mine})';
}


}

/// @nodoc
abstract mixin class $MessagePreviewCopyWith<$Res>  {
  factory $MessagePreviewCopyWith(MessagePreview value, $Res Function(MessagePreview) _then) = _$MessagePreviewCopyWithImpl;
@useResult
$Res call({
 String body, DateTime sentAt, bool mine
});




}
/// @nodoc
class _$MessagePreviewCopyWithImpl<$Res>
    implements $MessagePreviewCopyWith<$Res> {
  _$MessagePreviewCopyWithImpl(this._self, this._then);

  final MessagePreview _self;
  final $Res Function(MessagePreview) _then;

/// Create a copy of MessagePreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? body = null,Object? sentAt = null,Object? mine = null,}) {
  return _then(MessagePreview(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MessagePreview].
extension MessagePreviewPatterns on MessagePreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MessagePreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MessagePreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MessagePreview value)  $default,){
final _that = this;
switch (_that) {
case _MessagePreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MessagePreview value)?  $default,){
final _that = this;
switch (_that) {
case _MessagePreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String body,  DateTime sentAt,  bool mine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MessagePreview() when $default != null:
return $default(_that.body,_that.sentAt,_that.mine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String body,  DateTime sentAt,  bool mine)  $default,) {final _that = this;
switch (_that) {
case _MessagePreview():
return $default(_that.body,_that.sentAt,_that.mine);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String body,  DateTime sentAt,  bool mine)?  $default,) {final _that = this;
switch (_that) {
case _MessagePreview() when $default != null:
return $default(_that.body,_that.sentAt,_that.mine);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MessagePreview implements MessagePreview {
  const _MessagePreview({required this.body, required this.sentAt, required this.mine});
  factory _MessagePreview.fromJson(Map<String, dynamic> json) => _$MessagePreviewFromJson(json);

@override final  String body;
@override final  DateTime sentAt;
@override final  bool mine;

/// Create a copy of MessagePreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MessagePreviewCopyWith<_MessagePreview> get copyWith => __$MessagePreviewCopyWithImpl<_MessagePreview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MessagePreviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MessagePreview&&(identical(other.body, body) || other.body == body)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.mine, mine) || other.mine == mine));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,body,sentAt,mine);
}

@override
String toString() {
    return 'MessagePreview(body: $body, sentAt: $sentAt, mine: $mine)';
}


}

/// @nodoc
abstract mixin class _$MessagePreviewCopyWith<$Res> implements $MessagePreviewCopyWith<$Res> {
  factory _$MessagePreviewCopyWith(_MessagePreview value, $Res Function(_MessagePreview) _then) = __$MessagePreviewCopyWithImpl;
@override @useResult
$Res call({
 String body, DateTime sentAt, bool mine
});




}
/// @nodoc
class __$MessagePreviewCopyWithImpl<$Res>
    implements _$MessagePreviewCopyWith<$Res> {
  __$MessagePreviewCopyWithImpl(this._self, this._then);

  final _MessagePreview _self;
  final $Res Function(_MessagePreview) _then;

/// Create a copy of MessagePreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? body = null,Object? sentAt = null,Object? mine = null,}) {
  return _then(_MessagePreview(
body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
