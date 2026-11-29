// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'signed_in_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SignedInAccount {

 StoredSession get session; String get userId; String get profileLocale;/// True when this sign-in created the account: its [profileLocale] is then the server's
/// default, not a language the player chose.
 bool get isNewUser;/// Only from a password sign-in, when this device had no valid one: keep it for the next
/// sign-in with this username (ADR-0031).
 String? get knownDeviceToken;
/// Create a copy of SignedInAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignedInAccountCopyWith<SignedInAccount> get copyWith => _$SignedInAccountCopyWithImpl<SignedInAccount>(this as SignedInAccount, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignedInAccount&&(identical(other.session, session) || other.session == session)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.profileLocale, profileLocale) || other.profileLocale == profileLocale)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.knownDeviceToken, knownDeviceToken) || other.knownDeviceToken == knownDeviceToken));
}


@override
int get hashCode => Object.hash(runtimeType,session,userId,profileLocale,isNewUser,knownDeviceToken);

@override
String toString() {
  return 'SignedInAccount(session: $session, userId: $userId, profileLocale: $profileLocale, isNewUser: $isNewUser, knownDeviceToken: $knownDeviceToken)';
}


}

/// @nodoc
abstract mixin class $SignedInAccountCopyWith<$Res>  {
  factory $SignedInAccountCopyWith(SignedInAccount value, $Res Function(SignedInAccount) _then) = _$SignedInAccountCopyWithImpl;
@useResult
$Res call({
 StoredSession session, String userId, String profileLocale, bool isNewUser, String? knownDeviceToken
});




}
/// @nodoc
class _$SignedInAccountCopyWithImpl<$Res>
    implements $SignedInAccountCopyWith<$Res> {
  _$SignedInAccountCopyWithImpl(this._self, this._then);

  final SignedInAccount _self;
  final $Res Function(SignedInAccount) _then;

/// Create a copy of SignedInAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? session = null,Object? userId = null,Object? profileLocale = null,Object? isNewUser = null,Object? knownDeviceToken = freezed,}) {
  return _then(_self.copyWith(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as StoredSession,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,profileLocale: null == profileLocale ? _self.profileLocale : profileLocale // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,knownDeviceToken: freezed == knownDeviceToken ? _self.knownDeviceToken : knownDeviceToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SignedInAccount].
extension SignedInAccountPatterns on SignedInAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignedInAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignedInAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignedInAccount value)  $default,){
final _that = this;
switch (_that) {
case _SignedInAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignedInAccount value)?  $default,){
final _that = this;
switch (_that) {
case _SignedInAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StoredSession session,  String userId,  String profileLocale,  bool isNewUser,  String? knownDeviceToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignedInAccount() when $default != null:
return $default(_that.session,_that.userId,_that.profileLocale,_that.isNewUser,_that.knownDeviceToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StoredSession session,  String userId,  String profileLocale,  bool isNewUser,  String? knownDeviceToken)  $default,) {final _that = this;
switch (_that) {
case _SignedInAccount():
return $default(_that.session,_that.userId,_that.profileLocale,_that.isNewUser,_that.knownDeviceToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StoredSession session,  String userId,  String profileLocale,  bool isNewUser,  String? knownDeviceToken)?  $default,) {final _that = this;
switch (_that) {
case _SignedInAccount() when $default != null:
return $default(_that.session,_that.userId,_that.profileLocale,_that.isNewUser,_that.knownDeviceToken);case _:
  return null;

}
}

}

/// @nodoc


class _SignedInAccount implements SignedInAccount {
  const _SignedInAccount({required this.session, required this.userId, required this.profileLocale, required this.isNewUser, this.knownDeviceToken});
  

@override final  StoredSession session;
@override final  String userId;
@override final  String profileLocale;
/// True when this sign-in created the account: its [profileLocale] is then the server's
/// default, not a language the player chose.
@override final  bool isNewUser;
/// Only from a password sign-in, when this device had no valid one: keep it for the next
/// sign-in with this username (ADR-0031).
@override final  String? knownDeviceToken;

/// Create a copy of SignedInAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignedInAccountCopyWith<_SignedInAccount> get copyWith => __$SignedInAccountCopyWithImpl<_SignedInAccount>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignedInAccount&&(identical(other.session, session) || other.session == session)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.profileLocale, profileLocale) || other.profileLocale == profileLocale)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.knownDeviceToken, knownDeviceToken) || other.knownDeviceToken == knownDeviceToken));
}


@override
int get hashCode => Object.hash(runtimeType,session,userId,profileLocale,isNewUser,knownDeviceToken);

@override
String toString() {
  return 'SignedInAccount(session: $session, userId: $userId, profileLocale: $profileLocale, isNewUser: $isNewUser, knownDeviceToken: $knownDeviceToken)';
}


}

/// @nodoc
abstract mixin class _$SignedInAccountCopyWith<$Res> implements $SignedInAccountCopyWith<$Res> {
  factory _$SignedInAccountCopyWith(_SignedInAccount value, $Res Function(_SignedInAccount) _then) = __$SignedInAccountCopyWithImpl;
@override @useResult
$Res call({
 StoredSession session, String userId, String profileLocale, bool isNewUser, String? knownDeviceToken
});




}
/// @nodoc
class __$SignedInAccountCopyWithImpl<$Res>
    implements _$SignedInAccountCopyWith<$Res> {
  __$SignedInAccountCopyWithImpl(this._self, this._then);

  final _SignedInAccount _self;
  final $Res Function(_SignedInAccount) _then;

/// Create a copy of SignedInAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? session = null,Object? userId = null,Object? profileLocale = null,Object? isNewUser = null,Object? knownDeviceToken = freezed,}) {
  return _then(_SignedInAccount(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as StoredSession,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,profileLocale: null == profileLocale ? _self.profileLocale : profileLocale // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,knownDeviceToken: freezed == knownDeviceToken ? _self.knownDeviceToken : knownDeviceToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
