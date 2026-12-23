// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_overview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminOverview {

 int get coaches; int get clients; int get signupsLast7Days; int get signupsLast30Days; int get pending; int get suspended; bool get coachSignupEnabled;
/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminOverviewCopyWith<AdminOverview> get copyWith => _$AdminOverviewCopyWithImpl<AdminOverview>(this as AdminOverview, _$identity);

  /// Serializes this AdminOverview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminOverview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminOverview&&(identical(other.coaches, _this.coaches) || other.coaches == _this.coaches)&&(identical(other.clients, _this.clients) || other.clients == _this.clients)&&(identical(other.signupsLast7Days, _this.signupsLast7Days) || other.signupsLast7Days == _this.signupsLast7Days)&&(identical(other.signupsLast30Days, _this.signupsLast30Days) || other.signupsLast30Days == _this.signupsLast30Days)&&(identical(other.pending, _this.pending) || other.pending == _this.pending)&&(identical(other.suspended, _this.suspended) || other.suspended == _this.suspended)&&(identical(other.coachSignupEnabled, _this.coachSignupEnabled) || other.coachSignupEnabled == _this.coachSignupEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminOverview;
  return Object.hash(runtimeType,_this.coaches,_this.clients,_this.signupsLast7Days,_this.signupsLast30Days,_this.pending,_this.suspended,_this.coachSignupEnabled);
}

@override
String toString() {
  final _this = this as AdminOverview;
  return 'AdminOverview(coaches: ${_this.coaches}, clients: ${_this.clients}, signupsLast7Days: ${_this.signupsLast7Days}, signupsLast30Days: ${_this.signupsLast30Days}, pending: ${_this.pending}, suspended: ${_this.suspended}, coachSignupEnabled: ${_this.coachSignupEnabled})';
}


}

/// @nodoc
abstract mixin class $AdminOverviewCopyWith<$Res>  {
  factory $AdminOverviewCopyWith(AdminOverview value, $Res Function(AdminOverview) _then) = _$AdminOverviewCopyWithImpl;
@useResult
$Res call({
 int coaches, int clients, int signupsLast7Days, int signupsLast30Days, int pending, int suspended, bool coachSignupEnabled
});




}
/// @nodoc
class _$AdminOverviewCopyWithImpl<$Res>
    implements $AdminOverviewCopyWith<$Res> {
  _$AdminOverviewCopyWithImpl(this._self, this._then);

  final AdminOverview _self;
  final $Res Function(AdminOverview) _then;

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? coaches = null,Object? clients = null,Object? signupsLast7Days = null,Object? signupsLast30Days = null,Object? pending = null,Object? suspended = null,Object? coachSignupEnabled = null,}) {
  return _then(AdminOverview(
coaches: null == coaches ? _self.coaches : coaches // ignore: cast_nullable_to_non_nullable
as int,clients: null == clients ? _self.clients : clients // ignore: cast_nullable_to_non_nullable
as int,signupsLast7Days: null == signupsLast7Days ? _self.signupsLast7Days : signupsLast7Days // ignore: cast_nullable_to_non_nullable
as int,signupsLast30Days: null == signupsLast30Days ? _self.signupsLast30Days : signupsLast30Days // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as int,coachSignupEnabled: null == coachSignupEnabled ? _self.coachSignupEnabled : coachSignupEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminOverview].
extension AdminOverviewPatterns on AdminOverview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminOverview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminOverview value)  $default,){
final _that = this;
switch (_that) {
case _AdminOverview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminOverview value)?  $default,){
final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int coaches,  int clients,  int signupsLast7Days,  int signupsLast30Days,  int pending,  int suspended,  bool coachSignupEnabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
return $default(_that.coaches,_that.clients,_that.signupsLast7Days,_that.signupsLast30Days,_that.pending,_that.suspended,_that.coachSignupEnabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int coaches,  int clients,  int signupsLast7Days,  int signupsLast30Days,  int pending,  int suspended,  bool coachSignupEnabled)  $default,) {final _that = this;
switch (_that) {
case _AdminOverview():
return $default(_that.coaches,_that.clients,_that.signupsLast7Days,_that.signupsLast30Days,_that.pending,_that.suspended,_that.coachSignupEnabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int coaches,  int clients,  int signupsLast7Days,  int signupsLast30Days,  int pending,  int suspended,  bool coachSignupEnabled)?  $default,) {final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
return $default(_that.coaches,_that.clients,_that.signupsLast7Days,_that.signupsLast30Days,_that.pending,_that.suspended,_that.coachSignupEnabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminOverview implements AdminOverview {
  const _AdminOverview({required this.coaches, required this.clients, required this.signupsLast7Days, required this.signupsLast30Days, required this.pending, required this.suspended, required this.coachSignupEnabled});
  factory _AdminOverview.fromJson(Map<String, dynamic> json) => _$AdminOverviewFromJson(json);

@override final  int coaches;
@override final  int clients;
@override final  int signupsLast7Days;
@override final  int signupsLast30Days;
@override final  int pending;
@override final  int suspended;
@override final  bool coachSignupEnabled;

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminOverviewCopyWith<_AdminOverview> get copyWith => __$AdminOverviewCopyWithImpl<_AdminOverview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminOverviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminOverview&&(identical(other.coaches, coaches) || other.coaches == coaches)&&(identical(other.clients, clients) || other.clients == clients)&&(identical(other.signupsLast7Days, signupsLast7Days) || other.signupsLast7Days == signupsLast7Days)&&(identical(other.signupsLast30Days, signupsLast30Days) || other.signupsLast30Days == signupsLast30Days)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.suspended, suspended) || other.suspended == suspended)&&(identical(other.coachSignupEnabled, coachSignupEnabled) || other.coachSignupEnabled == coachSignupEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,coaches,clients,signupsLast7Days,signupsLast30Days,pending,suspended,coachSignupEnabled);
}

@override
String toString() {
    return 'AdminOverview(coaches: $coaches, clients: $clients, signupsLast7Days: $signupsLast7Days, signupsLast30Days: $signupsLast30Days, pending: $pending, suspended: $suspended, coachSignupEnabled: $coachSignupEnabled)';
}


}

/// @nodoc
abstract mixin class _$AdminOverviewCopyWith<$Res> implements $AdminOverviewCopyWith<$Res> {
  factory _$AdminOverviewCopyWith(_AdminOverview value, $Res Function(_AdminOverview) _then) = __$AdminOverviewCopyWithImpl;
@override @useResult
$Res call({
 int coaches, int clients, int signupsLast7Days, int signupsLast30Days, int pending, int suspended, bool coachSignupEnabled
});




}
/// @nodoc
class __$AdminOverviewCopyWithImpl<$Res>
    implements _$AdminOverviewCopyWith<$Res> {
  __$AdminOverviewCopyWithImpl(this._self, this._then);

  final _AdminOverview _self;
  final $Res Function(_AdminOverview) _then;

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? coaches = null,Object? clients = null,Object? signupsLast7Days = null,Object? signupsLast30Days = null,Object? pending = null,Object? suspended = null,Object? coachSignupEnabled = null,}) {
  return _then(_AdminOverview(
coaches: null == coaches ? _self.coaches : coaches // ignore: cast_nullable_to_non_nullable
as int,clients: null == clients ? _self.clients : clients // ignore: cast_nullable_to_non_nullable
as int,signupsLast7Days: null == signupsLast7Days ? _self.signupsLast7Days : signupsLast7Days // ignore: cast_nullable_to_non_nullable
as int,signupsLast30Days: null == signupsLast30Days ? _self.signupsLast30Days : signupsLast30Days // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,suspended: null == suspended ? _self.suspended : suspended // ignore: cast_nullable_to_non_nullable
as int,coachSignupEnabled: null == coachSignupEnabled ? _self.coachSignupEnabled : coachSignupEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
