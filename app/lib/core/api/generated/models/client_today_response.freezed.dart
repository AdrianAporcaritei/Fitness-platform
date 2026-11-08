// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_today_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientTodayResponse {

 ClientWorkoutSummary? get inProgress; List<ClientWorkoutSummary> get today; List<ClientWorkoutSummary> get missed;/// True while the relationship with the coach is ACTIVE; drives the home banner.
 bool get canAct;
/// Create a copy of ClientTodayResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientTodayResponseCopyWith<ClientTodayResponse> get copyWith => _$ClientTodayResponseCopyWithImpl<ClientTodayResponse>(this as ClientTodayResponse, _$identity);

  /// Serializes this ClientTodayResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientTodayResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientTodayResponse&&(identical(other.inProgress, _this.inProgress) || other.inProgress == _this.inProgress)&&const DeepCollectionEquality().equals(other.today, _this.today)&&const DeepCollectionEquality().equals(other.missed, _this.missed)&&(identical(other.canAct, _this.canAct) || other.canAct == _this.canAct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientTodayResponse;
  return Object.hash(runtimeType,_this.inProgress,const DeepCollectionEquality().hash(_this.today),const DeepCollectionEquality().hash(_this.missed),_this.canAct);
}

@override
String toString() {
  final _this = this as ClientTodayResponse;
  return 'ClientTodayResponse(inProgress: ${_this.inProgress}, today: ${_this.today}, missed: ${_this.missed}, canAct: ${_this.canAct})';
}


}

/// @nodoc
abstract mixin class $ClientTodayResponseCopyWith<$Res>  {
  factory $ClientTodayResponseCopyWith(ClientTodayResponse value, $Res Function(ClientTodayResponse) _then) = _$ClientTodayResponseCopyWithImpl;
@useResult
$Res call({
 ClientWorkoutSummary? inProgress, List<ClientWorkoutSummary> today, List<ClientWorkoutSummary> missed, bool canAct
});


$ClientWorkoutSummaryCopyWith<$Res>? get inProgress;

}
/// @nodoc
class _$ClientTodayResponseCopyWithImpl<$Res>
    implements $ClientTodayResponseCopyWith<$Res> {
  _$ClientTodayResponseCopyWithImpl(this._self, this._then);

  final ClientTodayResponse _self;
  final $Res Function(ClientTodayResponse) _then;

/// Create a copy of ClientTodayResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inProgress = freezed,Object? today = null,Object? missed = null,Object? canAct = null,}) {
  return _then(ClientTodayResponse(
inProgress: freezed == inProgress ? _self.inProgress : inProgress // ignore: cast_nullable_to_non_nullable
as ClientWorkoutSummary?,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as List<ClientWorkoutSummary>,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as List<ClientWorkoutSummary>,canAct: null == canAct ? _self.canAct : canAct // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ClientTodayResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<$Res>? get inProgress {
    if (_self.inProgress == null) {
    return null;
  }

  return $ClientWorkoutSummaryCopyWith<$Res>(_self.inProgress!, (value) {
    return _then(_self.copyWith(inProgress: value));
  });
}
}


/// Adds pattern-matching-related methods to [ClientTodayResponse].
extension ClientTodayResponsePatterns on ClientTodayResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientTodayResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientTodayResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientTodayResponse value)  $default,){
final _that = this;
switch (_that) {
case _ClientTodayResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientTodayResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ClientTodayResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClientWorkoutSummary? inProgress,  List<ClientWorkoutSummary> today,  List<ClientWorkoutSummary> missed,  bool canAct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientTodayResponse() when $default != null:
return $default(_that.inProgress,_that.today,_that.missed,_that.canAct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClientWorkoutSummary? inProgress,  List<ClientWorkoutSummary> today,  List<ClientWorkoutSummary> missed,  bool canAct)  $default,) {final _that = this;
switch (_that) {
case _ClientTodayResponse():
return $default(_that.inProgress,_that.today,_that.missed,_that.canAct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClientWorkoutSummary? inProgress,  List<ClientWorkoutSummary> today,  List<ClientWorkoutSummary> missed,  bool canAct)?  $default,) {final _that = this;
switch (_that) {
case _ClientTodayResponse() when $default != null:
return $default(_that.inProgress,_that.today,_that.missed,_that.canAct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientTodayResponse implements ClientTodayResponse {
  const _ClientTodayResponse({required this.inProgress, required  List<ClientWorkoutSummary> today, required  List<ClientWorkoutSummary> missed, required this.canAct}): _today = today,_missed = missed;
  factory _ClientTodayResponse.fromJson(Map<String, dynamic> json) => _$ClientTodayResponseFromJson(json);

@override final  ClientWorkoutSummary? inProgress;
 final  List<ClientWorkoutSummary> _today;
@override List<ClientWorkoutSummary> get today {
  if (_today is EqualUnmodifiableListView) return _today;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_today);
}

 final  List<ClientWorkoutSummary> _missed;
@override List<ClientWorkoutSummary> get missed {
  if (_missed is EqualUnmodifiableListView) return _missed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missed);
}

/// True while the relationship with the coach is ACTIVE; drives the home banner.
@override final  bool canAct;

/// Create a copy of ClientTodayResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientTodayResponseCopyWith<_ClientTodayResponse> get copyWith => __$ClientTodayResponseCopyWithImpl<_ClientTodayResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientTodayResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientTodayResponse&&(identical(other.inProgress, inProgress) || other.inProgress == inProgress)&&const DeepCollectionEquality().equals(other.today, _today)&&const DeepCollectionEquality().equals(other.missed, _missed)&&(identical(other.canAct, canAct) || other.canAct == canAct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,inProgress,const DeepCollectionEquality().hash(_today),const DeepCollectionEquality().hash(_missed),canAct);
}

@override
String toString() {
    return 'ClientTodayResponse(inProgress: $inProgress, today: $today, missed: $missed, canAct: $canAct)';
}


}

/// @nodoc
abstract mixin class _$ClientTodayResponseCopyWith<$Res> implements $ClientTodayResponseCopyWith<$Res> {
  factory _$ClientTodayResponseCopyWith(_ClientTodayResponse value, $Res Function(_ClientTodayResponse) _then) = __$ClientTodayResponseCopyWithImpl;
@override @useResult
$Res call({
 ClientWorkoutSummary? inProgress, List<ClientWorkoutSummary> today, List<ClientWorkoutSummary> missed, bool canAct
});


@override $ClientWorkoutSummaryCopyWith<$Res>? get inProgress;

}
/// @nodoc
class __$ClientTodayResponseCopyWithImpl<$Res>
    implements _$ClientTodayResponseCopyWith<$Res> {
  __$ClientTodayResponseCopyWithImpl(this._self, this._then);

  final _ClientTodayResponse _self;
  final $Res Function(_ClientTodayResponse) _then;

/// Create a copy of ClientTodayResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inProgress = freezed,Object? today = null,Object? missed = null,Object? canAct = null,}) {
  return _then(_ClientTodayResponse(
inProgress: freezed == inProgress ? _self.inProgress : inProgress // ignore: cast_nullable_to_non_nullable
as ClientWorkoutSummary?,today: null == today ? _self._today : today // ignore: cast_nullable_to_non_nullable
as List<ClientWorkoutSummary>,missed: null == missed ? _self._missed : missed // ignore: cast_nullable_to_non_nullable
as List<ClientWorkoutSummary>,canAct: null == canAct ? _self.canAct : canAct // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ClientTodayResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientWorkoutSummaryCopyWith<$Res>? get inProgress {
    if (_self.inProgress == null) {
    return null;
  }

  return $ClientWorkoutSummaryCopyWith<$Res>(_self.inProgress!, (value) {
    return _then(_self.copyWith(inProgress: value));
  });
}
}

// dart format on
