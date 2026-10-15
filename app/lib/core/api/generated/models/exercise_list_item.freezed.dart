// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exercise_list_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExerciseListItem {

 String get id; String get name; MuscleGroup get primaryMuscleGroup; List<MuscleGroup> get secondaryMuscleGroups; ExerciseScope get scope; Equipment? get equipment;
/// Create a copy of ExerciseListItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExerciseListItemCopyWith<ExerciseListItem> get copyWith => _$ExerciseListItemCopyWithImpl<ExerciseListItem>(this as ExerciseListItem, _$identity);

  /// Serializes this ExerciseListItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExerciseListItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExerciseListItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.primaryMuscleGroup, _this.primaryMuscleGroup) || other.primaryMuscleGroup == _this.primaryMuscleGroup)&&const DeepCollectionEquality().equals(other.secondaryMuscleGroups, _this.secondaryMuscleGroups)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.equipment, _this.equipment) || other.equipment == _this.equipment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExerciseListItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.primaryMuscleGroup,const DeepCollectionEquality().hash(_this.secondaryMuscleGroups),_this.scope,_this.equipment);
}

@override
String toString() {
  final _this = this as ExerciseListItem;
  return 'ExerciseListItem(id: ${_this.id}, name: ${_this.name}, primaryMuscleGroup: ${_this.primaryMuscleGroup}, secondaryMuscleGroups: ${_this.secondaryMuscleGroups}, scope: ${_this.scope}, equipment: ${_this.equipment})';
}


}

/// @nodoc
abstract mixin class $ExerciseListItemCopyWith<$Res>  {
  factory $ExerciseListItemCopyWith(ExerciseListItem value, $Res Function(ExerciseListItem) _then) = _$ExerciseListItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, MuscleGroup primaryMuscleGroup, List<MuscleGroup> secondaryMuscleGroups, ExerciseScope scope, Equipment? equipment
});




}
/// @nodoc
class _$ExerciseListItemCopyWithImpl<$Res>
    implements $ExerciseListItemCopyWith<$Res> {
  _$ExerciseListItemCopyWithImpl(this._self, this._then);

  final ExerciseListItem _self;
  final $Res Function(ExerciseListItem) _then;

/// Create a copy of ExerciseListItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? primaryMuscleGroup = null,Object? secondaryMuscleGroups = null,Object? scope = null,Object? equipment = freezed,}) {
  return _then(ExerciseListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,primaryMuscleGroup: null == primaryMuscleGroup ? _self.primaryMuscleGroup : primaryMuscleGroup // ignore: cast_nullable_to_non_nullable
as MuscleGroup,secondaryMuscleGroups: null == secondaryMuscleGroups ? _self.secondaryMuscleGroups : secondaryMuscleGroups // ignore: cast_nullable_to_non_nullable
as List<MuscleGroup>,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as ExerciseScope,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as Equipment?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExerciseListItem].
extension ExerciseListItemPatterns on ExerciseListItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExerciseListItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExerciseListItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExerciseListItem value)  $default,){
final _that = this;
switch (_that) {
case _ExerciseListItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExerciseListItem value)?  $default,){
final _that = this;
switch (_that) {
case _ExerciseListItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  MuscleGroup primaryMuscleGroup,  List<MuscleGroup> secondaryMuscleGroups,  ExerciseScope scope,  Equipment? equipment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExerciseListItem() when $default != null:
return $default(_that.id,_that.name,_that.primaryMuscleGroup,_that.secondaryMuscleGroups,_that.scope,_that.equipment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  MuscleGroup primaryMuscleGroup,  List<MuscleGroup> secondaryMuscleGroups,  ExerciseScope scope,  Equipment? equipment)  $default,) {final _that = this;
switch (_that) {
case _ExerciseListItem():
return $default(_that.id,_that.name,_that.primaryMuscleGroup,_that.secondaryMuscleGroups,_that.scope,_that.equipment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  MuscleGroup primaryMuscleGroup,  List<MuscleGroup> secondaryMuscleGroups,  ExerciseScope scope,  Equipment? equipment)?  $default,) {final _that = this;
switch (_that) {
case _ExerciseListItem() when $default != null:
return $default(_that.id,_that.name,_that.primaryMuscleGroup,_that.secondaryMuscleGroups,_that.scope,_that.equipment);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExerciseListItem implements ExerciseListItem {
  const _ExerciseListItem({required this.id, required this.name, required this.primaryMuscleGroup, required  List<MuscleGroup> secondaryMuscleGroups, required this.scope, this.equipment}): _secondaryMuscleGroups = secondaryMuscleGroups;
  factory _ExerciseListItem.fromJson(Map<String, dynamic> json) => _$ExerciseListItemFromJson(json);

@override final  String id;
@override final  String name;
@override final  MuscleGroup primaryMuscleGroup;
 final  List<MuscleGroup> _secondaryMuscleGroups;
@override List<MuscleGroup> get secondaryMuscleGroups {
  if (_secondaryMuscleGroups is EqualUnmodifiableListView) return _secondaryMuscleGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_secondaryMuscleGroups);
}

@override final  ExerciseScope scope;
@override final  Equipment? equipment;

/// Create a copy of ExerciseListItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExerciseListItemCopyWith<_ExerciseListItem> get copyWith => __$ExerciseListItemCopyWithImpl<_ExerciseListItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExerciseListItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExerciseListItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.primaryMuscleGroup, primaryMuscleGroup) || other.primaryMuscleGroup == primaryMuscleGroup)&&const DeepCollectionEquality().equals(other.secondaryMuscleGroups, _secondaryMuscleGroups)&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.equipment, equipment) || other.equipment == equipment));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,primaryMuscleGroup,const DeepCollectionEquality().hash(_secondaryMuscleGroups),scope,equipment);
}

@override
String toString() {
    return 'ExerciseListItem(id: $id, name: $name, primaryMuscleGroup: $primaryMuscleGroup, secondaryMuscleGroups: $secondaryMuscleGroups, scope: $scope, equipment: $equipment)';
}


}

/// @nodoc
abstract mixin class _$ExerciseListItemCopyWith<$Res> implements $ExerciseListItemCopyWith<$Res> {
  factory _$ExerciseListItemCopyWith(_ExerciseListItem value, $Res Function(_ExerciseListItem) _then) = __$ExerciseListItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, MuscleGroup primaryMuscleGroup, List<MuscleGroup> secondaryMuscleGroups, ExerciseScope scope, Equipment? equipment
});




}
/// @nodoc
class __$ExerciseListItemCopyWithImpl<$Res>
    implements _$ExerciseListItemCopyWith<$Res> {
  __$ExerciseListItemCopyWithImpl(this._self, this._then);

  final _ExerciseListItem _self;
  final $Res Function(_ExerciseListItem) _then;

/// Create a copy of ExerciseListItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? primaryMuscleGroup = null,Object? secondaryMuscleGroups = null,Object? scope = null,Object? equipment = freezed,}) {
  return _then(_ExerciseListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,primaryMuscleGroup: null == primaryMuscleGroup ? _self.primaryMuscleGroup : primaryMuscleGroup // ignore: cast_nullable_to_non_nullable
as MuscleGroup,secondaryMuscleGroups: null == secondaryMuscleGroups ? _self._secondaryMuscleGroups : secondaryMuscleGroups // ignore: cast_nullable_to_non_nullable
as List<MuscleGroup>,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as ExerciseScope,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as Equipment?,
  ));
}


}

// dart format on
