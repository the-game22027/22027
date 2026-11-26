// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'player_account_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlayerAccountProfile {

 String get userId; String get displayName; String? get username; String get locale; String? get avatarUrl; String? get favouriteTeamId;/// The sign-in providers linked to this account; read only until identity linking ships.
 List<LinkedIdentity> get linkedIdentities;/// Read only in v1.0 (DEC-21: friends after kickoff); `null` = the server default.
 String? get predictionVisibility;
/// Create a copy of PlayerAccountProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerAccountProfileCopyWith<PlayerAccountProfile> get copyWith => _$PlayerAccountProfileCopyWithImpl<PlayerAccountProfile>(this as PlayerAccountProfile, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerAccountProfile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.username, username) || other.username == username)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.favouriteTeamId, favouriteTeamId) || other.favouriteTeamId == favouriteTeamId)&&const DeepCollectionEquality().equals(other.linkedIdentities, linkedIdentities)&&(identical(other.predictionVisibility, predictionVisibility) || other.predictionVisibility == predictionVisibility));
}


@override
int get hashCode => Object.hash(runtimeType,userId,displayName,username,locale,avatarUrl,favouriteTeamId,const DeepCollectionEquality().hash(linkedIdentities),predictionVisibility);

@override
String toString() {
  return 'PlayerAccountProfile(userId: $userId, displayName: $displayName, username: $username, locale: $locale, avatarUrl: $avatarUrl, favouriteTeamId: $favouriteTeamId, linkedIdentities: $linkedIdentities, predictionVisibility: $predictionVisibility)';
}


}

/// @nodoc
abstract mixin class $PlayerAccountProfileCopyWith<$Res>  {
  factory $PlayerAccountProfileCopyWith(PlayerAccountProfile value, $Res Function(PlayerAccountProfile) _then) = _$PlayerAccountProfileCopyWithImpl;
@useResult
$Res call({
 String userId, String displayName, String? username, String locale, String? avatarUrl, String? favouriteTeamId, List<LinkedIdentity> linkedIdentities, String? predictionVisibility
});




}
/// @nodoc
class _$PlayerAccountProfileCopyWithImpl<$Res>
    implements $PlayerAccountProfileCopyWith<$Res> {
  _$PlayerAccountProfileCopyWithImpl(this._self, this._then);

  final PlayerAccountProfile _self;
  final $Res Function(PlayerAccountProfile) _then;

/// Create a copy of PlayerAccountProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? displayName = null,Object? username = freezed,Object? locale = null,Object? avatarUrl = freezed,Object? favouriteTeamId = freezed,Object? linkedIdentities = null,Object? predictionVisibility = freezed,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,favouriteTeamId: freezed == favouriteTeamId ? _self.favouriteTeamId : favouriteTeamId // ignore: cast_nullable_to_non_nullable
as String?,linkedIdentities: null == linkedIdentities ? _self.linkedIdentities : linkedIdentities // ignore: cast_nullable_to_non_nullable
as List<LinkedIdentity>,predictionVisibility: freezed == predictionVisibility ? _self.predictionVisibility : predictionVisibility // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlayerAccountProfile].
extension PlayerAccountProfilePatterns on PlayerAccountProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerAccountProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerAccountProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerAccountProfile value)  $default,){
final _that = this;
switch (_that) {
case _PlayerAccountProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerAccountProfile value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerAccountProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String displayName,  String? username,  String locale,  String? avatarUrl,  String? favouriteTeamId,  List<LinkedIdentity> linkedIdentities,  String? predictionVisibility)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerAccountProfile() when $default != null:
return $default(_that.userId,_that.displayName,_that.username,_that.locale,_that.avatarUrl,_that.favouriteTeamId,_that.linkedIdentities,_that.predictionVisibility);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String displayName,  String? username,  String locale,  String? avatarUrl,  String? favouriteTeamId,  List<LinkedIdentity> linkedIdentities,  String? predictionVisibility)  $default,) {final _that = this;
switch (_that) {
case _PlayerAccountProfile():
return $default(_that.userId,_that.displayName,_that.username,_that.locale,_that.avatarUrl,_that.favouriteTeamId,_that.linkedIdentities,_that.predictionVisibility);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String displayName,  String? username,  String locale,  String? avatarUrl,  String? favouriteTeamId,  List<LinkedIdentity> linkedIdentities,  String? predictionVisibility)?  $default,) {final _that = this;
switch (_that) {
case _PlayerAccountProfile() when $default != null:
return $default(_that.userId,_that.displayName,_that.username,_that.locale,_that.avatarUrl,_that.favouriteTeamId,_that.linkedIdentities,_that.predictionVisibility);case _:
  return null;

}
}

}

/// @nodoc


class _PlayerAccountProfile implements PlayerAccountProfile {
  const _PlayerAccountProfile({required this.userId, required this.displayName, required this.username, required this.locale, this.avatarUrl, this.favouriteTeamId, final  List<LinkedIdentity> linkedIdentities = const <LinkedIdentity>[], this.predictionVisibility}): _linkedIdentities = linkedIdentities;
  

@override final  String userId;
@override final  String displayName;
@override final  String? username;
@override final  String locale;
@override final  String? avatarUrl;
@override final  String? favouriteTeamId;
/// The sign-in providers linked to this account; read only until identity linking ships.
 final  List<LinkedIdentity> _linkedIdentities;
/// The sign-in providers linked to this account; read only until identity linking ships.
@override@JsonKey() List<LinkedIdentity> get linkedIdentities {
  if (_linkedIdentities is EqualUnmodifiableListView) return _linkedIdentities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_linkedIdentities);
}

/// Read only in v1.0 (DEC-21: friends after kickoff); `null` = the server default.
@override final  String? predictionVisibility;

/// Create a copy of PlayerAccountProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerAccountProfileCopyWith<_PlayerAccountProfile> get copyWith => __$PlayerAccountProfileCopyWithImpl<_PlayerAccountProfile>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerAccountProfile&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.username, username) || other.username == username)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.favouriteTeamId, favouriteTeamId) || other.favouriteTeamId == favouriteTeamId)&&const DeepCollectionEquality().equals(other._linkedIdentities, _linkedIdentities)&&(identical(other.predictionVisibility, predictionVisibility) || other.predictionVisibility == predictionVisibility));
}


@override
int get hashCode => Object.hash(runtimeType,userId,displayName,username,locale,avatarUrl,favouriteTeamId,const DeepCollectionEquality().hash(_linkedIdentities),predictionVisibility);

@override
String toString() {
  return 'PlayerAccountProfile(userId: $userId, displayName: $displayName, username: $username, locale: $locale, avatarUrl: $avatarUrl, favouriteTeamId: $favouriteTeamId, linkedIdentities: $linkedIdentities, predictionVisibility: $predictionVisibility)';
}


}

/// @nodoc
abstract mixin class _$PlayerAccountProfileCopyWith<$Res> implements $PlayerAccountProfileCopyWith<$Res> {
  factory _$PlayerAccountProfileCopyWith(_PlayerAccountProfile value, $Res Function(_PlayerAccountProfile) _then) = __$PlayerAccountProfileCopyWithImpl;
@override @useResult
$Res call({
 String userId, String displayName, String? username, String locale, String? avatarUrl, String? favouriteTeamId, List<LinkedIdentity> linkedIdentities, String? predictionVisibility
});




}
/// @nodoc
class __$PlayerAccountProfileCopyWithImpl<$Res>
    implements _$PlayerAccountProfileCopyWith<$Res> {
  __$PlayerAccountProfileCopyWithImpl(this._self, this._then);

  final _PlayerAccountProfile _self;
  final $Res Function(_PlayerAccountProfile) _then;

/// Create a copy of PlayerAccountProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? displayName = null,Object? username = freezed,Object? locale = null,Object? avatarUrl = freezed,Object? favouriteTeamId = freezed,Object? linkedIdentities = null,Object? predictionVisibility = freezed,}) {
  return _then(_PlayerAccountProfile(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,favouriteTeamId: freezed == favouriteTeamId ? _self.favouriteTeamId : favouriteTeamId // ignore: cast_nullable_to_non_nullable
as String?,linkedIdentities: null == linkedIdentities ? _self._linkedIdentities : linkedIdentities // ignore: cast_nullable_to_non_nullable
as List<LinkedIdentity>,predictionVisibility: freezed == predictionVisibility ? _self.predictionVisibility : predictionVisibility // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$LinkedIdentity {

 String get id; SignInProvider get provider;/// What the provider shows for the account, for example an email address.
 String get label;
/// Create a copy of LinkedIdentity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkedIdentityCopyWith<LinkedIdentity> get copyWith => _$LinkedIdentityCopyWithImpl<LinkedIdentity>(this as LinkedIdentity, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkedIdentity&&(identical(other.id, id) || other.id == id)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode => Object.hash(runtimeType,id,provider,label);

@override
String toString() {
  return 'LinkedIdentity(id: $id, provider: $provider, label: $label)';
}


}

/// @nodoc
abstract mixin class $LinkedIdentityCopyWith<$Res>  {
  factory $LinkedIdentityCopyWith(LinkedIdentity value, $Res Function(LinkedIdentity) _then) = _$LinkedIdentityCopyWithImpl;
@useResult
$Res call({
 String id, SignInProvider provider, String label
});




}
/// @nodoc
class _$LinkedIdentityCopyWithImpl<$Res>
    implements $LinkedIdentityCopyWith<$Res> {
  _$LinkedIdentityCopyWithImpl(this._self, this._then);

  final LinkedIdentity _self;
  final $Res Function(LinkedIdentity) _then;

/// Create a copy of LinkedIdentity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? provider = null,Object? label = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SignInProvider,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkedIdentity].
extension LinkedIdentityPatterns on LinkedIdentity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkedIdentity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkedIdentity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkedIdentity value)  $default,){
final _that = this;
switch (_that) {
case _LinkedIdentity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkedIdentity value)?  $default,){
final _that = this;
switch (_that) {
case _LinkedIdentity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  SignInProvider provider,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkedIdentity() when $default != null:
return $default(_that.id,_that.provider,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  SignInProvider provider,  String label)  $default,) {final _that = this;
switch (_that) {
case _LinkedIdentity():
return $default(_that.id,_that.provider,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  SignInProvider provider,  String label)?  $default,) {final _that = this;
switch (_that) {
case _LinkedIdentity() when $default != null:
return $default(_that.id,_that.provider,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _LinkedIdentity implements LinkedIdentity {
  const _LinkedIdentity({required this.id, required this.provider, required this.label});
  

@override final  String id;
@override final  SignInProvider provider;
/// What the provider shows for the account, for example an email address.
@override final  String label;

/// Create a copy of LinkedIdentity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkedIdentityCopyWith<_LinkedIdentity> get copyWith => __$LinkedIdentityCopyWithImpl<_LinkedIdentity>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkedIdentity&&(identical(other.id, id) || other.id == id)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode => Object.hash(runtimeType,id,provider,label);

@override
String toString() {
  return 'LinkedIdentity(id: $id, provider: $provider, label: $label)';
}


}

/// @nodoc
abstract mixin class _$LinkedIdentityCopyWith<$Res> implements $LinkedIdentityCopyWith<$Res> {
  factory _$LinkedIdentityCopyWith(_LinkedIdentity value, $Res Function(_LinkedIdentity) _then) = __$LinkedIdentityCopyWithImpl;
@override @useResult
$Res call({
 String id, SignInProvider provider, String label
});




}
/// @nodoc
class __$LinkedIdentityCopyWithImpl<$Res>
    implements _$LinkedIdentityCopyWith<$Res> {
  __$LinkedIdentityCopyWithImpl(this._self, this._then);

  final _LinkedIdentity _self;
  final $Res Function(_LinkedIdentity) _then;

/// Create a copy of LinkedIdentity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? provider = null,Object? label = null,}) {
  return _then(_LinkedIdentity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SignInProvider,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ProfileChanges {

 String? get displayName; String? get username; bool get removeUsername; String? get locale; String? get avatarUrl; bool get removeAvatar; String? get favouriteTeamId; bool get removeFavouriteTeam;
/// Create a copy of ProfileChanges
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileChangesCopyWith<ProfileChanges> get copyWith => _$ProfileChangesCopyWithImpl<ProfileChanges>(this as ProfileChanges, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileChanges&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.username, username) || other.username == username)&&(identical(other.removeUsername, removeUsername) || other.removeUsername == removeUsername)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.removeAvatar, removeAvatar) || other.removeAvatar == removeAvatar)&&(identical(other.favouriteTeamId, favouriteTeamId) || other.favouriteTeamId == favouriteTeamId)&&(identical(other.removeFavouriteTeam, removeFavouriteTeam) || other.removeFavouriteTeam == removeFavouriteTeam));
}


@override
int get hashCode => Object.hash(runtimeType,displayName,username,removeUsername,locale,avatarUrl,removeAvatar,favouriteTeamId,removeFavouriteTeam);

@override
String toString() {
  return 'ProfileChanges(displayName: $displayName, username: $username, removeUsername: $removeUsername, locale: $locale, avatarUrl: $avatarUrl, removeAvatar: $removeAvatar, favouriteTeamId: $favouriteTeamId, removeFavouriteTeam: $removeFavouriteTeam)';
}


}

/// @nodoc
abstract mixin class $ProfileChangesCopyWith<$Res>  {
  factory $ProfileChangesCopyWith(ProfileChanges value, $Res Function(ProfileChanges) _then) = _$ProfileChangesCopyWithImpl;
@useResult
$Res call({
 String? displayName, String? username, bool removeUsername, String? locale, String? avatarUrl, bool removeAvatar, String? favouriteTeamId, bool removeFavouriteTeam
});




}
/// @nodoc
class _$ProfileChangesCopyWithImpl<$Res>
    implements $ProfileChangesCopyWith<$Res> {
  _$ProfileChangesCopyWithImpl(this._self, this._then);

  final ProfileChanges _self;
  final $Res Function(ProfileChanges) _then;

/// Create a copy of ProfileChanges
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? displayName = freezed,Object? username = freezed,Object? removeUsername = null,Object? locale = freezed,Object? avatarUrl = freezed,Object? removeAvatar = null,Object? favouriteTeamId = freezed,Object? removeFavouriteTeam = null,}) {
  return _then(_self.copyWith(
displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,removeUsername: null == removeUsername ? _self.removeUsername : removeUsername // ignore: cast_nullable_to_non_nullable
as bool,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,removeAvatar: null == removeAvatar ? _self.removeAvatar : removeAvatar // ignore: cast_nullable_to_non_nullable
as bool,favouriteTeamId: freezed == favouriteTeamId ? _self.favouriteTeamId : favouriteTeamId // ignore: cast_nullable_to_non_nullable
as String?,removeFavouriteTeam: null == removeFavouriteTeam ? _self.removeFavouriteTeam : removeFavouriteTeam // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileChanges].
extension ProfileChangesPatterns on ProfileChanges {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileChanges value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileChanges() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileChanges value)  $default,){
final _that = this;
switch (_that) {
case _ProfileChanges():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileChanges value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileChanges() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? displayName,  String? username,  bool removeUsername,  String? locale,  String? avatarUrl,  bool removeAvatar,  String? favouriteTeamId,  bool removeFavouriteTeam)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileChanges() when $default != null:
return $default(_that.displayName,_that.username,_that.removeUsername,_that.locale,_that.avatarUrl,_that.removeAvatar,_that.favouriteTeamId,_that.removeFavouriteTeam);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? displayName,  String? username,  bool removeUsername,  String? locale,  String? avatarUrl,  bool removeAvatar,  String? favouriteTeamId,  bool removeFavouriteTeam)  $default,) {final _that = this;
switch (_that) {
case _ProfileChanges():
return $default(_that.displayName,_that.username,_that.removeUsername,_that.locale,_that.avatarUrl,_that.removeAvatar,_that.favouriteTeamId,_that.removeFavouriteTeam);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? displayName,  String? username,  bool removeUsername,  String? locale,  String? avatarUrl,  bool removeAvatar,  String? favouriteTeamId,  bool removeFavouriteTeam)?  $default,) {final _that = this;
switch (_that) {
case _ProfileChanges() when $default != null:
return $default(_that.displayName,_that.username,_that.removeUsername,_that.locale,_that.avatarUrl,_that.removeAvatar,_that.favouriteTeamId,_that.removeFavouriteTeam);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileChanges implements ProfileChanges {
  const _ProfileChanges({this.displayName, this.username, this.removeUsername = false, this.locale, this.avatarUrl, this.removeAvatar = false, this.favouriteTeamId, this.removeFavouriteTeam = false});
  

@override final  String? displayName;
@override final  String? username;
@override@JsonKey() final  bool removeUsername;
@override final  String? locale;
@override final  String? avatarUrl;
@override@JsonKey() final  bool removeAvatar;
@override final  String? favouriteTeamId;
@override@JsonKey() final  bool removeFavouriteTeam;

/// Create a copy of ProfileChanges
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileChangesCopyWith<_ProfileChanges> get copyWith => __$ProfileChangesCopyWithImpl<_ProfileChanges>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileChanges&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.username, username) || other.username == username)&&(identical(other.removeUsername, removeUsername) || other.removeUsername == removeUsername)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.removeAvatar, removeAvatar) || other.removeAvatar == removeAvatar)&&(identical(other.favouriteTeamId, favouriteTeamId) || other.favouriteTeamId == favouriteTeamId)&&(identical(other.removeFavouriteTeam, removeFavouriteTeam) || other.removeFavouriteTeam == removeFavouriteTeam));
}


@override
int get hashCode => Object.hash(runtimeType,displayName,username,removeUsername,locale,avatarUrl,removeAvatar,favouriteTeamId,removeFavouriteTeam);

@override
String toString() {
  return 'ProfileChanges(displayName: $displayName, username: $username, removeUsername: $removeUsername, locale: $locale, avatarUrl: $avatarUrl, removeAvatar: $removeAvatar, favouriteTeamId: $favouriteTeamId, removeFavouriteTeam: $removeFavouriteTeam)';
}


}

/// @nodoc
abstract mixin class _$ProfileChangesCopyWith<$Res> implements $ProfileChangesCopyWith<$Res> {
  factory _$ProfileChangesCopyWith(_ProfileChanges value, $Res Function(_ProfileChanges) _then) = __$ProfileChangesCopyWithImpl;
@override @useResult
$Res call({
 String? displayName, String? username, bool removeUsername, String? locale, String? avatarUrl, bool removeAvatar, String? favouriteTeamId, bool removeFavouriteTeam
});




}
/// @nodoc
class __$ProfileChangesCopyWithImpl<$Res>
    implements _$ProfileChangesCopyWith<$Res> {
  __$ProfileChangesCopyWithImpl(this._self, this._then);

  final _ProfileChanges _self;
  final $Res Function(_ProfileChanges) _then;

/// Create a copy of ProfileChanges
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? displayName = freezed,Object? username = freezed,Object? removeUsername = null,Object? locale = freezed,Object? avatarUrl = freezed,Object? removeAvatar = null,Object? favouriteTeamId = freezed,Object? removeFavouriteTeam = null,}) {
  return _then(_ProfileChanges(
displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,removeUsername: null == removeUsername ? _self.removeUsername : removeUsername // ignore: cast_nullable_to_non_nullable
as bool,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,removeAvatar: null == removeAvatar ? _self.removeAvatar : removeAvatar // ignore: cast_nullable_to_non_nullable
as bool,favouriteTeamId: freezed == favouriteTeamId ? _self.favouriteTeamId : favouriteTeamId // ignore: cast_nullable_to_non_nullable
as String?,removeFavouriteTeam: null == removeFavouriteTeam ? _self.removeFavouriteTeam : removeFavouriteTeam // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
