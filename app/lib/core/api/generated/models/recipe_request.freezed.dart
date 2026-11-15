// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecipeRequest {

 String get title; int get servings; RecipeVisibility get visibility; List<RecipeIngredientRequest> get ingredients; String? get description; String? get instructions; int? get prepMinutes; int? get cookMinutes;
/// Create a copy of RecipeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeRequestCopyWith<RecipeRequest> get copyWith => _$RecipeRequestCopyWithImpl<RecipeRequest>(this as RecipeRequest, _$identity);

  /// Serializes this RecipeRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecipeRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeRequest&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.servings, _this.servings) || other.servings == _this.servings)&&(identical(other.visibility, _this.visibility) || other.visibility == _this.visibility)&&const DeepCollectionEquality().equals(other.ingredients, _this.ingredients)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.instructions, _this.instructions) || other.instructions == _this.instructions)&&(identical(other.prepMinutes, _this.prepMinutes) || other.prepMinutes == _this.prepMinutes)&&(identical(other.cookMinutes, _this.cookMinutes) || other.cookMinutes == _this.cookMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecipeRequest;
  return Object.hash(runtimeType,_this.title,_this.servings,_this.visibility,const DeepCollectionEquality().hash(_this.ingredients),_this.description,_this.instructions,_this.prepMinutes,_this.cookMinutes);
}

@override
String toString() {
  final _this = this as RecipeRequest;
  return 'RecipeRequest(title: ${_this.title}, servings: ${_this.servings}, visibility: ${_this.visibility}, ingredients: ${_this.ingredients}, description: ${_this.description}, instructions: ${_this.instructions}, prepMinutes: ${_this.prepMinutes}, cookMinutes: ${_this.cookMinutes})';
}


}

/// @nodoc
abstract mixin class $RecipeRequestCopyWith<$Res>  {
  factory $RecipeRequestCopyWith(RecipeRequest value, $Res Function(RecipeRequest) _then) = _$RecipeRequestCopyWithImpl;
@useResult
$Res call({
 String title, int servings, RecipeVisibility visibility, List<RecipeIngredientRequest> ingredients, String? description, String? instructions, int? prepMinutes, int? cookMinutes
});




}
/// @nodoc
class _$RecipeRequestCopyWithImpl<$Res>
    implements $RecipeRequestCopyWith<$Res> {
  _$RecipeRequestCopyWithImpl(this._self, this._then);

  final RecipeRequest _self;
  final $Res Function(RecipeRequest) _then;

/// Create a copy of RecipeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? servings = null,Object? visibility = null,Object? ingredients = null,Object? description = freezed,Object? instructions = freezed,Object? prepMinutes = freezed,Object? cookMinutes = freezed,}) {
  return _then(RecipeRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,servings: null == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as int,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as RecipeVisibility,ingredients: null == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<RecipeIngredientRequest>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,prepMinutes: freezed == prepMinutes ? _self.prepMinutes : prepMinutes // ignore: cast_nullable_to_non_nullable
as int?,cookMinutes: freezed == cookMinutes ? _self.cookMinutes : cookMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipeRequest].
extension RecipeRequestPatterns on RecipeRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeRequest value)  $default,){
final _that = this;
switch (_that) {
case _RecipeRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeRequest value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  int servings,  RecipeVisibility visibility,  List<RecipeIngredientRequest> ingredients,  String? description,  String? instructions,  int? prepMinutes,  int? cookMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeRequest() when $default != null:
return $default(_that.title,_that.servings,_that.visibility,_that.ingredients,_that.description,_that.instructions,_that.prepMinutes,_that.cookMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  int servings,  RecipeVisibility visibility,  List<RecipeIngredientRequest> ingredients,  String? description,  String? instructions,  int? prepMinutes,  int? cookMinutes)  $default,) {final _that = this;
switch (_that) {
case _RecipeRequest():
return $default(_that.title,_that.servings,_that.visibility,_that.ingredients,_that.description,_that.instructions,_that.prepMinutes,_that.cookMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  int servings,  RecipeVisibility visibility,  List<RecipeIngredientRequest> ingredients,  String? description,  String? instructions,  int? prepMinutes,  int? cookMinutes)?  $default,) {final _that = this;
switch (_that) {
case _RecipeRequest() when $default != null:
return $default(_that.title,_that.servings,_that.visibility,_that.ingredients,_that.description,_that.instructions,_that.prepMinutes,_that.cookMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecipeRequest implements RecipeRequest {
  const _RecipeRequest({required this.title, required this.servings, required this.visibility, required  List<RecipeIngredientRequest> ingredients, this.description, this.instructions, this.prepMinutes, this.cookMinutes}): _ingredients = ingredients;
  factory _RecipeRequest.fromJson(Map<String, dynamic> json) => _$RecipeRequestFromJson(json);

@override final  String title;
@override final  int servings;
@override final  RecipeVisibility visibility;
 final  List<RecipeIngredientRequest> _ingredients;
@override List<RecipeIngredientRequest> get ingredients {
  if (_ingredients is EqualUnmodifiableListView) return _ingredients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ingredients);
}

@override final  String? description;
@override final  String? instructions;
@override final  int? prepMinutes;
@override final  int? cookMinutes;

/// Create a copy of RecipeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeRequestCopyWith<_RecipeRequest> get copyWith => __$RecipeRequestCopyWithImpl<_RecipeRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecipeRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.servings, servings) || other.servings == servings)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&const DeepCollectionEquality().equals(other.ingredients, _ingredients)&&(identical(other.description, description) || other.description == description)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.prepMinutes, prepMinutes) || other.prepMinutes == prepMinutes)&&(identical(other.cookMinutes, cookMinutes) || other.cookMinutes == cookMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,servings,visibility,const DeepCollectionEquality().hash(_ingredients),description,instructions,prepMinutes,cookMinutes);
}

@override
String toString() {
    return 'RecipeRequest(title: $title, servings: $servings, visibility: $visibility, ingredients: $ingredients, description: $description, instructions: $instructions, prepMinutes: $prepMinutes, cookMinutes: $cookMinutes)';
}


}

/// @nodoc
abstract mixin class _$RecipeRequestCopyWith<$Res> implements $RecipeRequestCopyWith<$Res> {
  factory _$RecipeRequestCopyWith(_RecipeRequest value, $Res Function(_RecipeRequest) _then) = __$RecipeRequestCopyWithImpl;
@override @useResult
$Res call({
 String title, int servings, RecipeVisibility visibility, List<RecipeIngredientRequest> ingredients, String? description, String? instructions, int? prepMinutes, int? cookMinutes
});




}
/// @nodoc
class __$RecipeRequestCopyWithImpl<$Res>
    implements _$RecipeRequestCopyWith<$Res> {
  __$RecipeRequestCopyWithImpl(this._self, this._then);

  final _RecipeRequest _self;
  final $Res Function(_RecipeRequest) _then;

/// Create a copy of RecipeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? servings = null,Object? visibility = null,Object? ingredients = null,Object? description = freezed,Object? instructions = freezed,Object? prepMinutes = freezed,Object? cookMinutes = freezed,}) {
  return _then(_RecipeRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,servings: null == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as int,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as RecipeVisibility,ingredients: null == ingredients ? _self._ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<RecipeIngredientRequest>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,prepMinutes: freezed == prepMinutes ? _self.prepMinutes : prepMinutes // ignore: cast_nullable_to_non_nullable
as int?,cookMinutes: freezed == cookMinutes ? _self.cookMinutes : cookMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
