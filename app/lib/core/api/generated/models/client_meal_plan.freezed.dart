// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_meal_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClientMealPlan {

 String get id; String get name;/// The template it was copied from; null once that template is deleted.
 String? get templateId;/// Length of the template's cycle at assign time.
 int get cycleDays; DateTime get startDate;/// startDate + lengthDays - 1.
 DateTime get endDate; int get lengthDays; ClientMealPlanStatus get status; DateTime? get endedAt; DateTime get createdAt;
/// Create a copy of ClientMealPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientMealPlanCopyWith<ClientMealPlan> get copyWith => _$ClientMealPlanCopyWithImpl<ClientMealPlan>(this as ClientMealPlan, _$identity);

  /// Serializes this ClientMealPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClientMealPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientMealPlan&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.templateId, _this.templateId) || other.templateId == _this.templateId)&&(identical(other.cycleDays, _this.cycleDays) || other.cycleDays == _this.cycleDays)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.lengthDays, _this.lengthDays) || other.lengthDays == _this.lengthDays)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClientMealPlan;
  return Object.hash(runtimeType,_this.id,_this.name,_this.templateId,_this.cycleDays,_this.startDate,_this.endDate,_this.lengthDays,_this.status,_this.endedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as ClientMealPlan;
  return 'ClientMealPlan(id: ${_this.id}, name: ${_this.name}, templateId: ${_this.templateId}, cycleDays: ${_this.cycleDays}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, lengthDays: ${_this.lengthDays}, status: ${_this.status}, endedAt: ${_this.endedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ClientMealPlanCopyWith<$Res>  {
  factory $ClientMealPlanCopyWith(ClientMealPlan value, $Res Function(ClientMealPlan) _then) = _$ClientMealPlanCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? templateId, int cycleDays, DateTime startDate, DateTime endDate, int lengthDays, ClientMealPlanStatus status, DateTime? endedAt, DateTime createdAt
});




}
/// @nodoc
class _$ClientMealPlanCopyWithImpl<$Res>
    implements $ClientMealPlanCopyWith<$Res> {
  _$ClientMealPlanCopyWithImpl(this._self, this._then);

  final ClientMealPlan _self;
  final $Res Function(ClientMealPlan) _then;

/// Create a copy of ClientMealPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? templateId = freezed,Object? cycleDays = null,Object? startDate = null,Object? endDate = null,Object? lengthDays = null,Object? status = null,Object? endedAt = freezed,Object? createdAt = null,}) {
  return _then(ClientMealPlan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,templateId: freezed == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String?,cycleDays: null == cycleDays ? _self.cycleDays : cycleDays // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,lengthDays: null == lengthDays ? _self.lengthDays : lengthDays // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ClientMealPlanStatus,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ClientMealPlan].
extension ClientMealPlanPatterns on ClientMealPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClientMealPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClientMealPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClientMealPlan value)  $default,){
final _that = this;
switch (_that) {
case _ClientMealPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClientMealPlan value)?  $default,){
final _that = this;
switch (_that) {
case _ClientMealPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? templateId,  int cycleDays,  DateTime startDate,  DateTime endDate,  int lengthDays,  ClientMealPlanStatus status,  DateTime? endedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClientMealPlan() when $default != null:
return $default(_that.id,_that.name,_that.templateId,_that.cycleDays,_that.startDate,_that.endDate,_that.lengthDays,_that.status,_that.endedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? templateId,  int cycleDays,  DateTime startDate,  DateTime endDate,  int lengthDays,  ClientMealPlanStatus status,  DateTime? endedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _ClientMealPlan():
return $default(_that.id,_that.name,_that.templateId,_that.cycleDays,_that.startDate,_that.endDate,_that.lengthDays,_that.status,_that.endedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? templateId,  int cycleDays,  DateTime startDate,  DateTime endDate,  int lengthDays,  ClientMealPlanStatus status,  DateTime? endedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ClientMealPlan() when $default != null:
return $default(_that.id,_that.name,_that.templateId,_that.cycleDays,_that.startDate,_that.endDate,_that.lengthDays,_that.status,_that.endedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClientMealPlan implements ClientMealPlan {
  const _ClientMealPlan({required this.id, required this.name, required this.templateId, required this.cycleDays, required this.startDate, required this.endDate, required this.lengthDays, required this.status, required this.endedAt, required this.createdAt});
  factory _ClientMealPlan.fromJson(Map<String, dynamic> json) => _$ClientMealPlanFromJson(json);

@override final  String id;
@override final  String name;
/// The template it was copied from; null once that template is deleted.
@override final  String? templateId;
/// Length of the template's cycle at assign time.
@override final  int cycleDays;
@override final  DateTime startDate;
/// startDate + lengthDays - 1.
@override final  DateTime endDate;
@override final  int lengthDays;
@override final  ClientMealPlanStatus status;
@override final  DateTime? endedAt;
@override final  DateTime createdAt;

/// Create a copy of ClientMealPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientMealPlanCopyWith<_ClientMealPlan> get copyWith => __$ClientMealPlanCopyWithImpl<_ClientMealPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientMealPlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClientMealPlan&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.cycleDays, cycleDays) || other.cycleDays == cycleDays)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.lengthDays, lengthDays) || other.lengthDays == lengthDays)&&(identical(other.status, status) || other.status == status)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,templateId,cycleDays,startDate,endDate,lengthDays,status,endedAt,createdAt);
}

@override
String toString() {
    return 'ClientMealPlan(id: $id, name: $name, templateId: $templateId, cycleDays: $cycleDays, startDate: $startDate, endDate: $endDate, lengthDays: $lengthDays, status: $status, endedAt: $endedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ClientMealPlanCopyWith<$Res> implements $ClientMealPlanCopyWith<$Res> {
  factory _$ClientMealPlanCopyWith(_ClientMealPlan value, $Res Function(_ClientMealPlan) _then) = __$ClientMealPlanCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? templateId, int cycleDays, DateTime startDate, DateTime endDate, int lengthDays, ClientMealPlanStatus status, DateTime? endedAt, DateTime createdAt
});




}
/// @nodoc
class __$ClientMealPlanCopyWithImpl<$Res>
    implements _$ClientMealPlanCopyWith<$Res> {
  __$ClientMealPlanCopyWithImpl(this._self, this._then);

  final _ClientMealPlan _self;
  final $Res Function(_ClientMealPlan) _then;

/// Create a copy of ClientMealPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? templateId = freezed,Object? cycleDays = null,Object? startDate = null,Object? endDate = null,Object? lengthDays = null,Object? status = null,Object? endedAt = freezed,Object? createdAt = null,}) {
  return _then(_ClientMealPlan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,templateId: freezed == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as String?,cycleDays: null == cycleDays ? _self.cycleDays : cycleDays // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,lengthDays: null == lengthDays ? _self.lengthDays : lengthDays // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ClientMealPlanStatus,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
