// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_clients.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashboardClients {

 int get active; int get paused;/// All PENDING invitations of the coach, expired ones included.
 int get invited;
/// Create a copy of DashboardClients
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardClientsCopyWith<DashboardClients> get copyWith => _$DashboardClientsCopyWithImpl<DashboardClients>(this as DashboardClients, _$identity);

  /// Serializes this DashboardClients to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardClients;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardClients&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.paused, _this.paused) || other.paused == _this.paused)&&(identical(other.invited, _this.invited) || other.invited == _this.invited));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardClients;
  return Object.hash(runtimeType,_this.active,_this.paused,_this.invited);
}

@override
String toString() {
  final _this = this as DashboardClients;
  return 'DashboardClients(active: ${_this.active}, paused: ${_this.paused}, invited: ${_this.invited})';
}


}

/// @nodoc
abstract mixin class $DashboardClientsCopyWith<$Res>  {
  factory $DashboardClientsCopyWith(DashboardClients value, $Res Function(DashboardClients) _then) = _$DashboardClientsCopyWithImpl;
@useResult
$Res call({
 int active, int paused, int invited
});




}
/// @nodoc
class _$DashboardClientsCopyWithImpl<$Res>
    implements $DashboardClientsCopyWith<$Res> {
  _$DashboardClientsCopyWithImpl(this._self, this._then);

  final DashboardClients _self;
  final $Res Function(DashboardClients) _then;

/// Create a copy of DashboardClients
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? active = null,Object? paused = null,Object? invited = null,}) {
  return _then(DashboardClients(
active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as int,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as int,invited: null == invited ? _self.invited : invited // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardClients].
extension DashboardClientsPatterns on DashboardClients {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardClients value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardClients() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardClients value)  $default,){
final _that = this;
switch (_that) {
case _DashboardClients():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardClients value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardClients() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int active,  int paused,  int invited)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardClients() when $default != null:
return $default(_that.active,_that.paused,_that.invited);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int active,  int paused,  int invited)  $default,) {final _that = this;
switch (_that) {
case _DashboardClients():
return $default(_that.active,_that.paused,_that.invited);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int active,  int paused,  int invited)?  $default,) {final _that = this;
switch (_that) {
case _DashboardClients() when $default != null:
return $default(_that.active,_that.paused,_that.invited);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardClients implements DashboardClients {
  const _DashboardClients({required this.active, required this.paused, required this.invited});
  factory _DashboardClients.fromJson(Map<String, dynamic> json) => _$DashboardClientsFromJson(json);

@override final  int active;
@override final  int paused;
/// All PENDING invitations of the coach, expired ones included.
@override final  int invited;

/// Create a copy of DashboardClients
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardClientsCopyWith<_DashboardClients> get copyWith => __$DashboardClientsCopyWithImpl<_DashboardClients>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardClientsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardClients&&(identical(other.active, active) || other.active == active)&&(identical(other.paused, paused) || other.paused == paused)&&(identical(other.invited, invited) || other.invited == invited));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,active,paused,invited);
}

@override
String toString() {
    return 'DashboardClients(active: $active, paused: $paused, invited: $invited)';
}


}

/// @nodoc
abstract mixin class _$DashboardClientsCopyWith<$Res> implements $DashboardClientsCopyWith<$Res> {
  factory _$DashboardClientsCopyWith(_DashboardClients value, $Res Function(_DashboardClients) _then) = __$DashboardClientsCopyWithImpl;
@override @useResult
$Res call({
 int active, int paused, int invited
});




}
/// @nodoc
class __$DashboardClientsCopyWithImpl<$Res>
    implements _$DashboardClientsCopyWith<$Res> {
  __$DashboardClientsCopyWithImpl(this._self, this._then);

  final _DashboardClients _self;
  final $Res Function(_DashboardClients) _then;

/// Create a copy of DashboardClients
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? active = null,Object? paused = null,Object? invited = null,}) {
  return _then(_DashboardClients(
active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as int,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as int,invited: null == invited ? _self.invited : invited // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
