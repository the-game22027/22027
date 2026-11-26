// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'player_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlayerSession {

 String get id; String? get deviceName; String? get platform;/// Null when the server sends a date the app cannot read; the row still shows.
 DateTime? get lastUsedAt; bool get isThisDevice;
/// Create a copy of PlayerSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerSessionCopyWith<PlayerSession> get copyWith => _$PlayerSessionCopyWithImpl<PlayerSession>(this as PlayerSession, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerSession&&(identical(other.id, id) || other.id == id)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.lastUsedAt, lastUsedAt) || other.lastUsedAt == lastUsedAt)&&(identical(other.isThisDevice, isThisDevice) || other.isThisDevice == isThisDevice));
}


@override
int get hashCode => Object.hash(runtimeType,id,deviceName,platform,lastUsedAt,isThisDevice);

@override
String toString() {
  return 'PlayerSession(id: $id, deviceName: $deviceName, platform: $platform, lastUsedAt: $lastUsedAt, isThisDevice: $isThisDevice)';
}


}

/// @nodoc
abstract mixin class $PlayerSessionCopyWith<$Res>  {
  factory $PlayerSessionCopyWith(PlayerSession value, $Res Function(PlayerSession) _then) = _$PlayerSessionCopyWithImpl;
@useResult
$Res call({
 String id, String? deviceName, String? platform, DateTime? lastUsedAt, bool isThisDevice
});




}
/// @nodoc
class _$PlayerSessionCopyWithImpl<$Res>
    implements $PlayerSessionCopyWith<$Res> {
  _$PlayerSessionCopyWithImpl(this._self, this._then);

  final PlayerSession _self;
  final $Res Function(PlayerSession) _then;

/// Create a copy of PlayerSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? deviceName = freezed,Object? platform = freezed,Object? lastUsedAt = freezed,Object? isThisDevice = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deviceName: freezed == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String?,platform: freezed == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String?,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isThisDevice: null == isThisDevice ? _self.isThisDevice : isThisDevice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PlayerSession].
extension PlayerSessionPatterns on PlayerSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerSession value)  $default,){
final _that = this;
switch (_that) {
case _PlayerSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerSession value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? deviceName,  String? platform,  DateTime? lastUsedAt,  bool isThisDevice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerSession() when $default != null:
return $default(_that.id,_that.deviceName,_that.platform,_that.lastUsedAt,_that.isThisDevice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? deviceName,  String? platform,  DateTime? lastUsedAt,  bool isThisDevice)  $default,) {final _that = this;
switch (_that) {
case _PlayerSession():
return $default(_that.id,_that.deviceName,_that.platform,_that.lastUsedAt,_that.isThisDevice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? deviceName,  String? platform,  DateTime? lastUsedAt,  bool isThisDevice)?  $default,) {final _that = this;
switch (_that) {
case _PlayerSession() when $default != null:
return $default(_that.id,_that.deviceName,_that.platform,_that.lastUsedAt,_that.isThisDevice);case _:
  return null;

}
}

}

/// @nodoc


class _PlayerSession implements PlayerSession {
  const _PlayerSession({required this.id, required this.deviceName, required this.platform, required this.lastUsedAt, required this.isThisDevice});
  

@override final  String id;
@override final  String? deviceName;
@override final  String? platform;
/// Null when the server sends a date the app cannot read; the row still shows.
@override final  DateTime? lastUsedAt;
@override final  bool isThisDevice;

/// Create a copy of PlayerSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerSessionCopyWith<_PlayerSession> get copyWith => __$PlayerSessionCopyWithImpl<_PlayerSession>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerSession&&(identical(other.id, id) || other.id == id)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.lastUsedAt, lastUsedAt) || other.lastUsedAt == lastUsedAt)&&(identical(other.isThisDevice, isThisDevice) || other.isThisDevice == isThisDevice));
}


@override
int get hashCode => Object.hash(runtimeType,id,deviceName,platform,lastUsedAt,isThisDevice);

@override
String toString() {
  return 'PlayerSession(id: $id, deviceName: $deviceName, platform: $platform, lastUsedAt: $lastUsedAt, isThisDevice: $isThisDevice)';
}


}

/// @nodoc
abstract mixin class _$PlayerSessionCopyWith<$Res> implements $PlayerSessionCopyWith<$Res> {
  factory _$PlayerSessionCopyWith(_PlayerSession value, $Res Function(_PlayerSession) _then) = __$PlayerSessionCopyWithImpl;
@override @useResult
$Res call({
 String id, String? deviceName, String? platform, DateTime? lastUsedAt, bool isThisDevice
});




}
/// @nodoc
class __$PlayerSessionCopyWithImpl<$Res>
    implements _$PlayerSessionCopyWith<$Res> {
  __$PlayerSessionCopyWithImpl(this._self, this._then);

  final _PlayerSession _self;
  final $Res Function(_PlayerSession) _then;

/// Create a copy of PlayerSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? deviceName = freezed,Object? platform = freezed,Object? lastUsedAt = freezed,Object? isThisDevice = null,}) {
  return _then(_PlayerSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,deviceName: freezed == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as String?,platform: freezed == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String?,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isThisDevice: null == isThisDevice ? _self.isThisDevice : isThisDevice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
