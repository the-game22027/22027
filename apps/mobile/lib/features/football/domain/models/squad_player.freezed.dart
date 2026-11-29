// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'squad_player.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SquadPlayer {

 String get playerId; String get name; String get teamId; SquadRole get role; int? get shirtNumber;
/// Create a copy of SquadPlayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SquadPlayerCopyWith<SquadPlayer> get copyWith => _$SquadPlayerCopyWithImpl<SquadPlayer>(this as SquadPlayer, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SquadPlayer&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.teamId, teamId) || other.teamId == teamId)&&(identical(other.role, role) || other.role == role)&&(identical(other.shirtNumber, shirtNumber) || other.shirtNumber == shirtNumber));
}


@override
int get hashCode => Object.hash(runtimeType,playerId,name,teamId,role,shirtNumber);

@override
String toString() {
  return 'SquadPlayer(playerId: $playerId, name: $name, teamId: $teamId, role: $role, shirtNumber: $shirtNumber)';
}


}

/// @nodoc
abstract mixin class $SquadPlayerCopyWith<$Res>  {
  factory $SquadPlayerCopyWith(SquadPlayer value, $Res Function(SquadPlayer) _then) = _$SquadPlayerCopyWithImpl;
@useResult
$Res call({
 String playerId, String name, String teamId, SquadRole role, int? shirtNumber
});




}
/// @nodoc
class _$SquadPlayerCopyWithImpl<$Res>
    implements $SquadPlayerCopyWith<$Res> {
  _$SquadPlayerCopyWithImpl(this._self, this._then);

  final SquadPlayer _self;
  final $Res Function(SquadPlayer) _then;

/// Create a copy of SquadPlayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playerId = null,Object? name = null,Object? teamId = null,Object? role = null,Object? shirtNumber = freezed,}) {
  return _then(_self.copyWith(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,teamId: null == teamId ? _self.teamId : teamId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SquadRole,shirtNumber: freezed == shirtNumber ? _self.shirtNumber : shirtNumber // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SquadPlayer].
extension SquadPlayerPatterns on SquadPlayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SquadPlayer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SquadPlayer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SquadPlayer value)  $default,){
final _that = this;
switch (_that) {
case _SquadPlayer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SquadPlayer value)?  $default,){
final _that = this;
switch (_that) {
case _SquadPlayer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String playerId,  String name,  String teamId,  SquadRole role,  int? shirtNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SquadPlayer() when $default != null:
return $default(_that.playerId,_that.name,_that.teamId,_that.role,_that.shirtNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String playerId,  String name,  String teamId,  SquadRole role,  int? shirtNumber)  $default,) {final _that = this;
switch (_that) {
case _SquadPlayer():
return $default(_that.playerId,_that.name,_that.teamId,_that.role,_that.shirtNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String playerId,  String name,  String teamId,  SquadRole role,  int? shirtNumber)?  $default,) {final _that = this;
switch (_that) {
case _SquadPlayer() when $default != null:
return $default(_that.playerId,_that.name,_that.teamId,_that.role,_that.shirtNumber);case _:
  return null;

}
}

}

/// @nodoc


class _SquadPlayer implements SquadPlayer {
  const _SquadPlayer({required this.playerId, required this.name, required this.teamId, required this.role, this.shirtNumber});
  

@override final  String playerId;
@override final  String name;
@override final  String teamId;
@override final  SquadRole role;
@override final  int? shirtNumber;

/// Create a copy of SquadPlayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SquadPlayerCopyWith<_SquadPlayer> get copyWith => __$SquadPlayerCopyWithImpl<_SquadPlayer>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SquadPlayer&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.teamId, teamId) || other.teamId == teamId)&&(identical(other.role, role) || other.role == role)&&(identical(other.shirtNumber, shirtNumber) || other.shirtNumber == shirtNumber));
}


@override
int get hashCode => Object.hash(runtimeType,playerId,name,teamId,role,shirtNumber);

@override
String toString() {
  return 'SquadPlayer(playerId: $playerId, name: $name, teamId: $teamId, role: $role, shirtNumber: $shirtNumber)';
}


}

/// @nodoc
abstract mixin class _$SquadPlayerCopyWith<$Res> implements $SquadPlayerCopyWith<$Res> {
  factory _$SquadPlayerCopyWith(_SquadPlayer value, $Res Function(_SquadPlayer) _then) = __$SquadPlayerCopyWithImpl;
@override @useResult
$Res call({
 String playerId, String name, String teamId, SquadRole role, int? shirtNumber
});




}
/// @nodoc
class __$SquadPlayerCopyWithImpl<$Res>
    implements _$SquadPlayerCopyWith<$Res> {
  __$SquadPlayerCopyWithImpl(this._self, this._then);

  final _SquadPlayer _self;
  final $Res Function(_SquadPlayer) _then;

/// Create a copy of SquadPlayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playerId = null,Object? name = null,Object? teamId = null,Object? role = null,Object? shirtNumber = freezed,}) {
  return _then(_SquadPlayer(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,teamId: null == teamId ? _self.teamId : teamId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SquadRole,shirtNumber: freezed == shirtNumber ? _self.shirtNumber : shirtNumber // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
