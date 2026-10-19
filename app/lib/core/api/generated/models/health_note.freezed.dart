// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'health_note.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HealthNote {

 String get id; HealthNoteType get type; String get description; DateTime? get sinceDate; bool get active; Author? get createdBy; DateTime get createdAt; DateTime get updatedAt;/// The caller is the author and has write access.
 bool get canEdit;/// The caller has write access.
 bool get canChangeStatus;
/// Create a copy of HealthNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthNoteCopyWith<HealthNote> get copyWith => _$HealthNoteCopyWithImpl<HealthNote>(this as HealthNote, _$identity);

  /// Serializes this HealthNote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HealthNote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthNote&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.sinceDate, _this.sinceDate) || other.sinceDate == _this.sinceDate)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.canChangeStatus, _this.canChangeStatus) || other.canChangeStatus == _this.canChangeStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HealthNote;
  return Object.hash(runtimeType,_this.id,_this.type,_this.description,_this.sinceDate,_this.active,_this.createdBy,_this.createdAt,_this.updatedAt,_this.canEdit,_this.canChangeStatus);
}

@override
String toString() {
  final _this = this as HealthNote;
  return 'HealthNote(id: ${_this.id}, type: ${_this.type}, description: ${_this.description}, sinceDate: ${_this.sinceDate}, active: ${_this.active}, createdBy: ${_this.createdBy}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, canEdit: ${_this.canEdit}, canChangeStatus: ${_this.canChangeStatus})';
}


}

/// @nodoc
abstract mixin class $HealthNoteCopyWith<$Res>  {
  factory $HealthNoteCopyWith(HealthNote value, $Res Function(HealthNote) _then) = _$HealthNoteCopyWithImpl;
@useResult
$Res call({
 String id, HealthNoteType type, String description, DateTime? sinceDate, bool active, Author? createdBy, DateTime createdAt, DateTime updatedAt, bool canEdit, bool canChangeStatus
});


$AuthorCopyWith<$Res>? get createdBy;

}
/// @nodoc
class _$HealthNoteCopyWithImpl<$Res>
    implements $HealthNoteCopyWith<$Res> {
  _$HealthNoteCopyWithImpl(this._self, this._then);

  final HealthNote _self;
  final $Res Function(HealthNote) _then;

/// Create a copy of HealthNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? description = null,Object? sinceDate = freezed,Object? active = null,Object? createdBy = freezed,Object? createdAt = null,Object? updatedAt = null,Object? canEdit = null,Object? canChangeStatus = null,}) {
  return _then(HealthNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as HealthNoteType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,sinceDate: freezed == sinceDate ? _self.sinceDate : sinceDate // ignore: cast_nullable_to_non_nullable
as DateTime?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as Author?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canChangeStatus: null == canChangeStatus ? _self.canChangeStatus : canChangeStatus // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of HealthNote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res>? get createdBy {
    if (_self.createdBy == null) {
    return null;
  }

  return $AuthorCopyWith<$Res>(_self.createdBy!, (value) {
    return _then(_self.copyWith(createdBy: value));
  });
}
}


/// Adds pattern-matching-related methods to [HealthNote].
extension HealthNotePatterns on HealthNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HealthNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HealthNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HealthNote value)  $default,){
final _that = this;
switch (_that) {
case _HealthNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HealthNote value)?  $default,){
final _that = this;
switch (_that) {
case _HealthNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  HealthNoteType type,  String description,  DateTime? sinceDate,  bool active,  Author? createdBy,  DateTime createdAt,  DateTime updatedAt,  bool canEdit,  bool canChangeStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HealthNote() when $default != null:
return $default(_that.id,_that.type,_that.description,_that.sinceDate,_that.active,_that.createdBy,_that.createdAt,_that.updatedAt,_that.canEdit,_that.canChangeStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  HealthNoteType type,  String description,  DateTime? sinceDate,  bool active,  Author? createdBy,  DateTime createdAt,  DateTime updatedAt,  bool canEdit,  bool canChangeStatus)  $default,) {final _that = this;
switch (_that) {
case _HealthNote():
return $default(_that.id,_that.type,_that.description,_that.sinceDate,_that.active,_that.createdBy,_that.createdAt,_that.updatedAt,_that.canEdit,_that.canChangeStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  HealthNoteType type,  String description,  DateTime? sinceDate,  bool active,  Author? createdBy,  DateTime createdAt,  DateTime updatedAt,  bool canEdit,  bool canChangeStatus)?  $default,) {final _that = this;
switch (_that) {
case _HealthNote() when $default != null:
return $default(_that.id,_that.type,_that.description,_that.sinceDate,_that.active,_that.createdBy,_that.createdAt,_that.updatedAt,_that.canEdit,_that.canChangeStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HealthNote implements HealthNote {
  const _HealthNote({required this.id, required this.type, required this.description, required this.sinceDate, required this.active, required this.createdBy, required this.createdAt, required this.updatedAt, required this.canEdit, required this.canChangeStatus});
  factory _HealthNote.fromJson(Map<String, dynamic> json) => _$HealthNoteFromJson(json);

@override final  String id;
@override final  HealthNoteType type;
@override final  String description;
@override final  DateTime? sinceDate;
@override final  bool active;
@override final  Author? createdBy;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
/// The caller is the author and has write access.
@override final  bool canEdit;
/// The caller has write access.
@override final  bool canChangeStatus;

/// Create a copy of HealthNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HealthNoteCopyWith<_HealthNote> get copyWith => __$HealthNoteCopyWithImpl<_HealthNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HealthNoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HealthNote&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.sinceDate, sinceDate) || other.sinceDate == sinceDate)&&(identical(other.active, active) || other.active == active)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canChangeStatus, canChangeStatus) || other.canChangeStatus == canChangeStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,description,sinceDate,active,createdBy,createdAt,updatedAt,canEdit,canChangeStatus);
}

@override
String toString() {
    return 'HealthNote(id: $id, type: $type, description: $description, sinceDate: $sinceDate, active: $active, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, canEdit: $canEdit, canChangeStatus: $canChangeStatus)';
}


}

/// @nodoc
abstract mixin class _$HealthNoteCopyWith<$Res> implements $HealthNoteCopyWith<$Res> {
  factory _$HealthNoteCopyWith(_HealthNote value, $Res Function(_HealthNote) _then) = __$HealthNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, HealthNoteType type, String description, DateTime? sinceDate, bool active, Author? createdBy, DateTime createdAt, DateTime updatedAt, bool canEdit, bool canChangeStatus
});


@override $AuthorCopyWith<$Res>? get createdBy;

}
/// @nodoc
class __$HealthNoteCopyWithImpl<$Res>
    implements _$HealthNoteCopyWith<$Res> {
  __$HealthNoteCopyWithImpl(this._self, this._then);

  final _HealthNote _self;
  final $Res Function(_HealthNote) _then;

/// Create a copy of HealthNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? description = null,Object? sinceDate = freezed,Object? active = null,Object? createdBy = freezed,Object? createdAt = null,Object? updatedAt = null,Object? canEdit = null,Object? canChangeStatus = null,}) {
  return _then(_HealthNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as HealthNoteType,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,sinceDate: freezed == sinceDate ? _self.sinceDate : sinceDate // ignore: cast_nullable_to_non_nullable
as DateTime?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as Author?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canChangeStatus: null == canChangeStatus ? _self.canChangeStatus : canChangeStatus // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of HealthNote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthorCopyWith<$Res>? get createdBy {
    if (_self.createdBy == null) {
    return null;
  }

  return $AuthorCopyWith<$Res>(_self.createdBy!, (value) {
    return _then(_self.copyWith(createdBy: value));
  });
}
}

// dart format on
