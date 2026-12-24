// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_code_list.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupCodeList {

/// Ten codes in the form XXXXX-XXXXX, each valid once.
 List<String> get backupCodes;
/// Create a copy of BackupCodeList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupCodeListCopyWith<BackupCodeList> get copyWith => _$BackupCodeListCopyWithImpl<BackupCodeList>(this as BackupCodeList, _$identity);

  /// Serializes this BackupCodeList to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BackupCodeList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupCodeList&&const DeepCollectionEquality().equals(other.backupCodes, _this.backupCodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BackupCodeList;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.backupCodes));
}

@override
String toString() {
  final _this = this as BackupCodeList;
  return 'BackupCodeList(backupCodes: ${_this.backupCodes})';
}


}

/// @nodoc
abstract mixin class $BackupCodeListCopyWith<$Res>  {
  factory $BackupCodeListCopyWith(BackupCodeList value, $Res Function(BackupCodeList) _then) = _$BackupCodeListCopyWithImpl;
@useResult
$Res call({
 List<String> backupCodes
});




}
/// @nodoc
class _$BackupCodeListCopyWithImpl<$Res>
    implements $BackupCodeListCopyWith<$Res> {
  _$BackupCodeListCopyWithImpl(this._self, this._then);

  final BackupCodeList _self;
  final $Res Function(BackupCodeList) _then;

/// Create a copy of BackupCodeList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? backupCodes = null,}) {
  return _then(BackupCodeList(
backupCodes: null == backupCodes ? _self.backupCodes : backupCodes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupCodeList].
extension BackupCodeListPatterns on BackupCodeList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupCodeList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupCodeList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupCodeList value)  $default,){
final _that = this;
switch (_that) {
case _BackupCodeList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupCodeList value)?  $default,){
final _that = this;
switch (_that) {
case _BackupCodeList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> backupCodes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupCodeList() when $default != null:
return $default(_that.backupCodes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> backupCodes)  $default,) {final _that = this;
switch (_that) {
case _BackupCodeList():
return $default(_that.backupCodes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> backupCodes)?  $default,) {final _that = this;
switch (_that) {
case _BackupCodeList() when $default != null:
return $default(_that.backupCodes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupCodeList implements BackupCodeList {
  const _BackupCodeList({required  List<String> backupCodes}): _backupCodes = backupCodes;
  factory _BackupCodeList.fromJson(Map<String, dynamic> json) => _$BackupCodeListFromJson(json);

/// Ten codes in the form XXXXX-XXXXX, each valid once.
 final  List<String> _backupCodes;
/// Ten codes in the form XXXXX-XXXXX, each valid once.
@override List<String> get backupCodes {
  if (_backupCodes is EqualUnmodifiableListView) return _backupCodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_backupCodes);
}


/// Create a copy of BackupCodeList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupCodeListCopyWith<_BackupCodeList> get copyWith => __$BackupCodeListCopyWithImpl<_BackupCodeList>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupCodeListToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupCodeList&&const DeepCollectionEquality().equals(other.backupCodes, _backupCodes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_backupCodes));
}

@override
String toString() {
    return 'BackupCodeList(backupCodes: $backupCodes)';
}


}

/// @nodoc
abstract mixin class _$BackupCodeListCopyWith<$Res> implements $BackupCodeListCopyWith<$Res> {
  factory _$BackupCodeListCopyWith(_BackupCodeList value, $Res Function(_BackupCodeList) _then) = __$BackupCodeListCopyWithImpl;
@override @useResult
$Res call({
 List<String> backupCodes
});




}
/// @nodoc
class __$BackupCodeListCopyWithImpl<$Res>
    implements _$BackupCodeListCopyWith<$Res> {
  __$BackupCodeListCopyWithImpl(this._self, this._then);

  final _BackupCodeList _self;
  final $Res Function(_BackupCodeList) _then;

/// Create a copy of BackupCodeList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? backupCodes = null,}) {
  return _then(_BackupCodeList(
backupCodes: null == backupCodes ? _self._backupCodes : backupCodes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
