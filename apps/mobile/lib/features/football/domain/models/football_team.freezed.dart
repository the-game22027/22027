// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'football_team.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FootballTeam {

 String get id; String get name; TeamType get type; String? get shortName; String? get crestUrl;
/// Create a copy of FootballTeam
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FootballTeamCopyWith<FootballTeam> get copyWith => _$FootballTeamCopyWithImpl<FootballTeam>(this as FootballTeam, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FootballTeam&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.shortName, shortName) || other.shortName == shortName)&&(identical(other.crestUrl, crestUrl) || other.crestUrl == crestUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,type,shortName,crestUrl);

@override
String toString() {
  return 'FootballTeam(id: $id, name: $name, type: $type, shortName: $shortName, crestUrl: $crestUrl)';
}


}

/// @nodoc
abstract mixin class $FootballTeamCopyWith<$Res>  {
  factory $FootballTeamCopyWith(FootballTeam value, $Res Function(FootballTeam) _then) = _$FootballTeamCopyWithImpl;
@useResult
$Res call({
 String id, String name, TeamType type, String? shortName, String? crestUrl
});




}
/// @nodoc
class _$FootballTeamCopyWithImpl<$Res>
    implements $FootballTeamCopyWith<$Res> {
  _$FootballTeamCopyWithImpl(this._self, this._then);

  final FootballTeam _self;
  final $Res Function(FootballTeam) _then;

/// Create a copy of FootballTeam
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? shortName = freezed,Object? crestUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TeamType,shortName: freezed == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String?,crestUrl: freezed == crestUrl ? _self.crestUrl : crestUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FootballTeam].
extension FootballTeamPatterns on FootballTeam {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FootballTeam value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FootballTeam() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FootballTeam value)  $default,){
final _that = this;
switch (_that) {
case _FootballTeam():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FootballTeam value)?  $default,){
final _that = this;
switch (_that) {
case _FootballTeam() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  TeamType type,  String? shortName,  String? crestUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FootballTeam() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.shortName,_that.crestUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  TeamType type,  String? shortName,  String? crestUrl)  $default,) {final _that = this;
switch (_that) {
case _FootballTeam():
return $default(_that.id,_that.name,_that.type,_that.shortName,_that.crestUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  TeamType type,  String? shortName,  String? crestUrl)?  $default,) {final _that = this;
switch (_that) {
case _FootballTeam() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.shortName,_that.crestUrl);case _:
  return null;

}
}

}

/// @nodoc


class _FootballTeam implements FootballTeam {
  const _FootballTeam({required this.id, required this.name, required this.type, this.shortName, this.crestUrl});
  

@override final  String id;
@override final  String name;
@override final  TeamType type;
@override final  String? shortName;
@override final  String? crestUrl;

/// Create a copy of FootballTeam
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FootballTeamCopyWith<_FootballTeam> get copyWith => __$FootballTeamCopyWithImpl<_FootballTeam>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FootballTeam&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.shortName, shortName) || other.shortName == shortName)&&(identical(other.crestUrl, crestUrl) || other.crestUrl == crestUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,type,shortName,crestUrl);

@override
String toString() {
  return 'FootballTeam(id: $id, name: $name, type: $type, shortName: $shortName, crestUrl: $crestUrl)';
}


}

/// @nodoc
abstract mixin class _$FootballTeamCopyWith<$Res> implements $FootballTeamCopyWith<$Res> {
  factory _$FootballTeamCopyWith(_FootballTeam value, $Res Function(_FootballTeam) _then) = __$FootballTeamCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, TeamType type, String? shortName, String? crestUrl
});




}
/// @nodoc
class __$FootballTeamCopyWithImpl<$Res>
    implements _$FootballTeamCopyWith<$Res> {
  __$FootballTeamCopyWithImpl(this._self, this._then);

  final _FootballTeam _self;
  final $Res Function(_FootballTeam) _then;

/// Create a copy of FootballTeam
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? shortName = freezed,Object? crestUrl = freezed,}) {
  return _then(_FootballTeam(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TeamType,shortName: freezed == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String?,crestUrl: freezed == crestUrl ? _self.crestUrl : crestUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
