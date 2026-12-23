// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskRequest {

/// Trimmed; 1-200 characters after trimming.
 String get title;/// Trimmed; empty means none.
 String? get description;/// When set or changed, not before the client's today in their time zone.
 DateTime? get dueDate;
/// Create a copy of TaskRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskRequestCopyWith<TaskRequest> get copyWith => _$TaskRequestCopyWithImpl<TaskRequest>(this as TaskRequest, _$identity);

  /// Serializes this TaskRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskRequest&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskRequest;
  return Object.hash(runtimeType,_this.title,_this.description,_this.dueDate);
}

@override
String toString() {
  final _this = this as TaskRequest;
  return 'TaskRequest(title: ${_this.title}, description: ${_this.description}, dueDate: ${_this.dueDate})';
}


}

/// @nodoc
abstract mixin class $TaskRequestCopyWith<$Res>  {
  factory $TaskRequestCopyWith(TaskRequest value, $Res Function(TaskRequest) _then) = _$TaskRequestCopyWithImpl;
@useResult
$Res call({
 String title, String? description, DateTime? dueDate
});




}
/// @nodoc
class _$TaskRequestCopyWithImpl<$Res>
    implements $TaskRequestCopyWith<$Res> {
  _$TaskRequestCopyWithImpl(this._self, this._then);

  final TaskRequest _self;
  final $Res Function(TaskRequest) _then;

/// Create a copy of TaskRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? description = freezed,Object? dueDate = freezed,}) {
  return _then(TaskRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskRequest].
extension TaskRequestPatterns on TaskRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskRequest value)  $default,){
final _that = this;
switch (_that) {
case _TaskRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TaskRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String? description,  DateTime? dueDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskRequest() when $default != null:
return $default(_that.title,_that.description,_that.dueDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String? description,  DateTime? dueDate)  $default,) {final _that = this;
switch (_that) {
case _TaskRequest():
return $default(_that.title,_that.description,_that.dueDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String? description,  DateTime? dueDate)?  $default,) {final _that = this;
switch (_that) {
case _TaskRequest() when $default != null:
return $default(_that.title,_that.description,_that.dueDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskRequest implements TaskRequest {
  const _TaskRequest({required this.title, this.description, this.dueDate});
  factory _TaskRequest.fromJson(Map<String, dynamic> json) => _$TaskRequestFromJson(json);

/// Trimmed; 1-200 characters after trimming.
@override final  String title;
/// Trimmed; empty means none.
@override final  String? description;
/// When set or changed, not before the client's today in their time zone.
@override final  DateTime? dueDate;

/// Create a copy of TaskRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskRequestCopyWith<_TaskRequest> get copyWith => __$TaskRequestCopyWithImpl<_TaskRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,description,dueDate);
}

@override
String toString() {
    return 'TaskRequest(title: $title, description: $description, dueDate: $dueDate)';
}


}

/// @nodoc
abstract mixin class _$TaskRequestCopyWith<$Res> implements $TaskRequestCopyWith<$Res> {
  factory _$TaskRequestCopyWith(_TaskRequest value, $Res Function(_TaskRequest) _then) = __$TaskRequestCopyWithImpl;
@override @useResult
$Res call({
 String title, String? description, DateTime? dueDate
});




}
/// @nodoc
class __$TaskRequestCopyWithImpl<$Res>
    implements _$TaskRequestCopyWith<$Res> {
  __$TaskRequestCopyWithImpl(this._self, this._then);

  final _TaskRequest _self;
  final $Res Function(_TaskRequest) _then;

/// Create a copy of TaskRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? description = freezed,Object? dueDate = freezed,}) {
  return _then(_TaskRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
