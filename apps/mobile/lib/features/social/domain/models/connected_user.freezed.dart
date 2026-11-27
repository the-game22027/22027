// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connected_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConnectedUser {

 PublicUser get user; DateTime get since;
/// Create a copy of ConnectedUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectedUserCopyWith<ConnectedUser> get copyWith => _$ConnectedUserCopyWithImpl<ConnectedUser>(this as ConnectedUser, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectedUser&&(identical(other.user, user) || other.user == user)&&(identical(other.since, since) || other.since == since));
}


@override
int get hashCode => Object.hash(runtimeType,user,since);

@override
String toString() {
  return 'ConnectedUser(user: $user, since: $since)';
}


}

/// @nodoc
abstract mixin class $ConnectedUserCopyWith<$Res>  {
  factory $ConnectedUserCopyWith(ConnectedUser value, $Res Function(ConnectedUser) _then) = _$ConnectedUserCopyWithImpl;
@useResult
$Res call({
 PublicUser user, DateTime since
});




}
/// @nodoc
class _$ConnectedUserCopyWithImpl<$Res>
    implements $ConnectedUserCopyWith<$Res> {
  _$ConnectedUserCopyWithImpl(this._self, this._then);

  final ConnectedUser _self;
  final $Res Function(ConnectedUser) _then;

/// Create a copy of ConnectedUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? since = null,}) {
  return _then(_self.copyWith(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ConnectedUser].
extension ConnectedUserPatterns on ConnectedUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConnectedUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConnectedUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConnectedUser value)  $default,){
final _that = this;
switch (_that) {
case _ConnectedUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConnectedUser value)?  $default,){
final _that = this;
switch (_that) {
case _ConnectedUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PublicUser user,  DateTime since)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConnectedUser() when $default != null:
return $default(_that.user,_that.since);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PublicUser user,  DateTime since)  $default,) {final _that = this;
switch (_that) {
case _ConnectedUser():
return $default(_that.user,_that.since);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PublicUser user,  DateTime since)?  $default,) {final _that = this;
switch (_that) {
case _ConnectedUser() when $default != null:
return $default(_that.user,_that.since);case _:
  return null;

}
}

}

/// @nodoc


class _ConnectedUser implements ConnectedUser {
  const _ConnectedUser({required this.user, required this.since});
  

@override final  PublicUser user;
@override final  DateTime since;

/// Create a copy of ConnectedUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConnectedUserCopyWith<_ConnectedUser> get copyWith => __$ConnectedUserCopyWithImpl<_ConnectedUser>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConnectedUser&&(identical(other.user, user) || other.user == user)&&(identical(other.since, since) || other.since == since));
}


@override
int get hashCode => Object.hash(runtimeType,user,since);

@override
String toString() {
  return 'ConnectedUser(user: $user, since: $since)';
}


}

/// @nodoc
abstract mixin class _$ConnectedUserCopyWith<$Res> implements $ConnectedUserCopyWith<$Res> {
  factory _$ConnectedUserCopyWith(_ConnectedUser value, $Res Function(_ConnectedUser) _then) = __$ConnectedUserCopyWithImpl;
@override @useResult
$Res call({
 PublicUser user, DateTime since
});




}
/// @nodoc
class __$ConnectedUserCopyWithImpl<$Res>
    implements _$ConnectedUserCopyWith<$Res> {
  __$ConnectedUserCopyWithImpl(this._self, this._then);

  final _ConnectedUser _self;
  final $Res Function(_ConnectedUser) _then;

/// Create a copy of ConnectedUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? since = null,}) {
  return _then(_ConnectedUser(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
