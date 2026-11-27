// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hub_detail_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HubFriendPick {

 PublicUser get user; int? get homeGoals; int? get awayGoals; int? get points; bool get isExactHit;
/// Create a copy of HubFriendPick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubFriendPickCopyWith<HubFriendPick> get copyWith => _$HubFriendPickCopyWithImpl<HubFriendPick>(this as HubFriendPick, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubFriendPick&&(identical(other.user, user) || other.user == user)&&(identical(other.homeGoals, homeGoals) || other.homeGoals == homeGoals)&&(identical(other.awayGoals, awayGoals) || other.awayGoals == awayGoals)&&(identical(other.points, points) || other.points == points)&&(identical(other.isExactHit, isExactHit) || other.isExactHit == isExactHit));
}


@override
int get hashCode => Object.hash(runtimeType,user,homeGoals,awayGoals,points,isExactHit);

@override
String toString() {
  return 'HubFriendPick(user: $user, homeGoals: $homeGoals, awayGoals: $awayGoals, points: $points, isExactHit: $isExactHit)';
}


}

/// @nodoc
abstract mixin class $HubFriendPickCopyWith<$Res>  {
  factory $HubFriendPickCopyWith(HubFriendPick value, $Res Function(HubFriendPick) _then) = _$HubFriendPickCopyWithImpl;
@useResult
$Res call({
 PublicUser user, int? homeGoals, int? awayGoals, int? points, bool isExactHit
});




}
/// @nodoc
class _$HubFriendPickCopyWithImpl<$Res>
    implements $HubFriendPickCopyWith<$Res> {
  _$HubFriendPickCopyWithImpl(this._self, this._then);

  final HubFriendPick _self;
  final $Res Function(HubFriendPick) _then;

/// Create a copy of HubFriendPick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? homeGoals = freezed,Object? awayGoals = freezed,Object? points = freezed,Object? isExactHit = null,}) {
  return _then(_self.copyWith(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,homeGoals: freezed == homeGoals ? _self.homeGoals : homeGoals // ignore: cast_nullable_to_non_nullable
as int?,awayGoals: freezed == awayGoals ? _self.awayGoals : awayGoals // ignore: cast_nullable_to_non_nullable
as int?,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,isExactHit: null == isExactHit ? _self.isExactHit : isExactHit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [HubFriendPick].
extension HubFriendPickPatterns on HubFriendPick {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubFriendPick value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubFriendPick() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubFriendPick value)  $default,){
final _that = this;
switch (_that) {
case _HubFriendPick():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubFriendPick value)?  $default,){
final _that = this;
switch (_that) {
case _HubFriendPick() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PublicUser user,  int? homeGoals,  int? awayGoals,  int? points,  bool isExactHit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubFriendPick() when $default != null:
return $default(_that.user,_that.homeGoals,_that.awayGoals,_that.points,_that.isExactHit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PublicUser user,  int? homeGoals,  int? awayGoals,  int? points,  bool isExactHit)  $default,) {final _that = this;
switch (_that) {
case _HubFriendPick():
return $default(_that.user,_that.homeGoals,_that.awayGoals,_that.points,_that.isExactHit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PublicUser user,  int? homeGoals,  int? awayGoals,  int? points,  bool isExactHit)?  $default,) {final _that = this;
switch (_that) {
case _HubFriendPick() when $default != null:
return $default(_that.user,_that.homeGoals,_that.awayGoals,_that.points,_that.isExactHit);case _:
  return null;

}
}

}

/// @nodoc


class _HubFriendPick implements HubFriendPick {
  const _HubFriendPick({required this.user, this.homeGoals, this.awayGoals, this.points, this.isExactHit = false});
  

@override final  PublicUser user;
@override final  int? homeGoals;
@override final  int? awayGoals;
@override final  int? points;
@override@JsonKey() final  bool isExactHit;

/// Create a copy of HubFriendPick
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubFriendPickCopyWith<_HubFriendPick> get copyWith => __$HubFriendPickCopyWithImpl<_HubFriendPick>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubFriendPick&&(identical(other.user, user) || other.user == user)&&(identical(other.homeGoals, homeGoals) || other.homeGoals == homeGoals)&&(identical(other.awayGoals, awayGoals) || other.awayGoals == awayGoals)&&(identical(other.points, points) || other.points == points)&&(identical(other.isExactHit, isExactHit) || other.isExactHit == isExactHit));
}


@override
int get hashCode => Object.hash(runtimeType,user,homeGoals,awayGoals,points,isExactHit);

@override
String toString() {
  return 'HubFriendPick(user: $user, homeGoals: $homeGoals, awayGoals: $awayGoals, points: $points, isExactHit: $isExactHit)';
}


}

/// @nodoc
abstract mixin class _$HubFriendPickCopyWith<$Res> implements $HubFriendPickCopyWith<$Res> {
  factory _$HubFriendPickCopyWith(_HubFriendPick value, $Res Function(_HubFriendPick) _then) = __$HubFriendPickCopyWithImpl;
@override @useResult
$Res call({
 PublicUser user, int? homeGoals, int? awayGoals, int? points, bool isExactHit
});




}
/// @nodoc
class __$HubFriendPickCopyWithImpl<$Res>
    implements _$HubFriendPickCopyWith<$Res> {
  __$HubFriendPickCopyWithImpl(this._self, this._then);

  final _HubFriendPick _self;
  final $Res Function(_HubFriendPick) _then;

/// Create a copy of HubFriendPick
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? homeGoals = freezed,Object? awayGoals = freezed,Object? points = freezed,Object? isExactHit = null,}) {
  return _then(_HubFriendPick(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,homeGoals: freezed == homeGoals ? _self.homeGoals : homeGoals // ignore: cast_nullable_to_non_nullable
as int?,awayGoals: freezed == awayGoals ? _self.awayGoals : awayGoals // ignore: cast_nullable_to_non_nullable
as int?,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,isExactHit: null == isExactHit ? _self.isExactHit : isExactHit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$MotmCandidate {

 String get playerId; String get name;
/// Create a copy of MotmCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MotmCandidateCopyWith<MotmCandidate> get copyWith => _$MotmCandidateCopyWithImpl<MotmCandidate>(this as MotmCandidate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MotmCandidate&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,playerId,name);

@override
String toString() {
  return 'MotmCandidate(playerId: $playerId, name: $name)';
}


}

/// @nodoc
abstract mixin class $MotmCandidateCopyWith<$Res>  {
  factory $MotmCandidateCopyWith(MotmCandidate value, $Res Function(MotmCandidate) _then) = _$MotmCandidateCopyWithImpl;
@useResult
$Res call({
 String playerId, String name
});




}
/// @nodoc
class _$MotmCandidateCopyWithImpl<$Res>
    implements $MotmCandidateCopyWith<$Res> {
  _$MotmCandidateCopyWithImpl(this._self, this._then);

  final MotmCandidate _self;
  final $Res Function(MotmCandidate) _then;

/// Create a copy of MotmCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playerId = null,Object? name = null,}) {
  return _then(_self.copyWith(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MotmCandidate].
extension MotmCandidatePatterns on MotmCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MotmCandidate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MotmCandidate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MotmCandidate value)  $default,){
final _that = this;
switch (_that) {
case _MotmCandidate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MotmCandidate value)?  $default,){
final _that = this;
switch (_that) {
case _MotmCandidate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String playerId,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MotmCandidate() when $default != null:
return $default(_that.playerId,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String playerId,  String name)  $default,) {final _that = this;
switch (_that) {
case _MotmCandidate():
return $default(_that.playerId,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String playerId,  String name)?  $default,) {final _that = this;
switch (_that) {
case _MotmCandidate() when $default != null:
return $default(_that.playerId,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _MotmCandidate implements MotmCandidate {
  const _MotmCandidate({required this.playerId, required this.name});
  

@override final  String playerId;
@override final  String name;

/// Create a copy of MotmCandidate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MotmCandidateCopyWith<_MotmCandidate> get copyWith => __$MotmCandidateCopyWithImpl<_MotmCandidate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MotmCandidate&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,playerId,name);

@override
String toString() {
  return 'MotmCandidate(playerId: $playerId, name: $name)';
}


}

/// @nodoc
abstract mixin class _$MotmCandidateCopyWith<$Res> implements $MotmCandidateCopyWith<$Res> {
  factory _$MotmCandidateCopyWith(_MotmCandidate value, $Res Function(_MotmCandidate) _then) = __$MotmCandidateCopyWithImpl;
@override @useResult
$Res call({
 String playerId, String name
});




}
/// @nodoc
class __$MotmCandidateCopyWithImpl<$Res>
    implements _$MotmCandidateCopyWith<$Res> {
  __$MotmCandidateCopyWithImpl(this._self, this._then);

  final _MotmCandidate _self;
  final $Res Function(_MotmCandidate) _then;

/// Create a copy of MotmCandidate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playerId = null,Object? name = null,}) {
  return _then(_MotmCandidate(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$MotmPoll {

 DateTime get closesAt; DateTime get serverTime; List<MotmCandidate> get candidates; String? get selectedPlayerId;
/// Create a copy of MotmPoll
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MotmPollCopyWith<MotmPoll> get copyWith => _$MotmPollCopyWithImpl<MotmPoll>(this as MotmPoll, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MotmPoll&&(identical(other.closesAt, closesAt) || other.closesAt == closesAt)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.candidates, candidates)&&(identical(other.selectedPlayerId, selectedPlayerId) || other.selectedPlayerId == selectedPlayerId));
}


@override
int get hashCode => Object.hash(runtimeType,closesAt,serverTime,const DeepCollectionEquality().hash(candidates),selectedPlayerId);

@override
String toString() {
  return 'MotmPoll(closesAt: $closesAt, serverTime: $serverTime, candidates: $candidates, selectedPlayerId: $selectedPlayerId)';
}


}

/// @nodoc
abstract mixin class $MotmPollCopyWith<$Res>  {
  factory $MotmPollCopyWith(MotmPoll value, $Res Function(MotmPoll) _then) = _$MotmPollCopyWithImpl;
@useResult
$Res call({
 DateTime closesAt, DateTime serverTime, List<MotmCandidate> candidates, String? selectedPlayerId
});




}
/// @nodoc
class _$MotmPollCopyWithImpl<$Res>
    implements $MotmPollCopyWith<$Res> {
  _$MotmPollCopyWithImpl(this._self, this._then);

  final MotmPoll _self;
  final $Res Function(MotmPoll) _then;

/// Create a copy of MotmPoll
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? closesAt = null,Object? serverTime = null,Object? candidates = null,Object? selectedPlayerId = freezed,}) {
  return _then(_self.copyWith(
closesAt: null == closesAt ? _self.closesAt : closesAt // ignore: cast_nullable_to_non_nullable
as DateTime,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<MotmCandidate>,selectedPlayerId: freezed == selectedPlayerId ? _self.selectedPlayerId : selectedPlayerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MotmPoll].
extension MotmPollPatterns on MotmPoll {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MotmPoll value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MotmPoll() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MotmPoll value)  $default,){
final _that = this;
switch (_that) {
case _MotmPoll():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MotmPoll value)?  $default,){
final _that = this;
switch (_that) {
case _MotmPoll() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime closesAt,  DateTime serverTime,  List<MotmCandidate> candidates,  String? selectedPlayerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MotmPoll() when $default != null:
return $default(_that.closesAt,_that.serverTime,_that.candidates,_that.selectedPlayerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime closesAt,  DateTime serverTime,  List<MotmCandidate> candidates,  String? selectedPlayerId)  $default,) {final _that = this;
switch (_that) {
case _MotmPoll():
return $default(_that.closesAt,_that.serverTime,_that.candidates,_that.selectedPlayerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime closesAt,  DateTime serverTime,  List<MotmCandidate> candidates,  String? selectedPlayerId)?  $default,) {final _that = this;
switch (_that) {
case _MotmPoll() when $default != null:
return $default(_that.closesAt,_that.serverTime,_that.candidates,_that.selectedPlayerId);case _:
  return null;

}
}

}

/// @nodoc


class _MotmPoll extends MotmPoll {
  const _MotmPoll({required this.closesAt, required this.serverTime, required final  List<MotmCandidate> candidates, this.selectedPlayerId}): _candidates = candidates,super._();
  

@override final  DateTime closesAt;
@override final  DateTime serverTime;
 final  List<MotmCandidate> _candidates;
@override List<MotmCandidate> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

@override final  String? selectedPlayerId;

/// Create a copy of MotmPoll
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MotmPollCopyWith<_MotmPoll> get copyWith => __$MotmPollCopyWithImpl<_MotmPoll>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MotmPoll&&(identical(other.closesAt, closesAt) || other.closesAt == closesAt)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other._candidates, _candidates)&&(identical(other.selectedPlayerId, selectedPlayerId) || other.selectedPlayerId == selectedPlayerId));
}


@override
int get hashCode => Object.hash(runtimeType,closesAt,serverTime,const DeepCollectionEquality().hash(_candidates),selectedPlayerId);

@override
String toString() {
  return 'MotmPoll(closesAt: $closesAt, serverTime: $serverTime, candidates: $candidates, selectedPlayerId: $selectedPlayerId)';
}


}

/// @nodoc
abstract mixin class _$MotmPollCopyWith<$Res> implements $MotmPollCopyWith<$Res> {
  factory _$MotmPollCopyWith(_MotmPoll value, $Res Function(_MotmPoll) _then) = __$MotmPollCopyWithImpl;
@override @useResult
$Res call({
 DateTime closesAt, DateTime serverTime, List<MotmCandidate> candidates, String? selectedPlayerId
});




}
/// @nodoc
class __$MotmPollCopyWithImpl<$Res>
    implements _$MotmPollCopyWith<$Res> {
  __$MotmPollCopyWithImpl(this._self, this._then);

  final _MotmPoll _self;
  final $Res Function(_MotmPoll) _then;

/// Create a copy of MotmPoll
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? closesAt = null,Object? serverTime = null,Object? candidates = null,Object? selectedPlayerId = freezed,}) {
  return _then(_MotmPoll(
closesAt: null == closesAt ? _self.closesAt : closesAt // ignore: cast_nullable_to_non_nullable
as DateTime,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<MotmCandidate>,selectedPlayerId: freezed == selectedPlayerId ? _self.selectedPlayerId : selectedPlayerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$HubMatchDetailsBundle {

 HubMatch get match; DateTime get serverTime; List<HubFriendPick> get friendsPredictions; DateTime? get endedAt; HubOwnPrediction? get ownPrediction; MotmPoll? get motmPoll;
/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMatchDetailsBundleCopyWith<HubMatchDetailsBundle> get copyWith => _$HubMatchDetailsBundleCopyWithImpl<HubMatchDetailsBundle>(this as HubMatchDetailsBundle, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMatchDetailsBundle&&(identical(other.match, match) || other.match == match)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.friendsPredictions, friendsPredictions)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.ownPrediction, ownPrediction) || other.ownPrediction == ownPrediction)&&(identical(other.motmPoll, motmPoll) || other.motmPoll == motmPoll));
}


@override
int get hashCode => Object.hash(runtimeType,match,serverTime,const DeepCollectionEquality().hash(friendsPredictions),endedAt,ownPrediction,motmPoll);

@override
String toString() {
  return 'HubMatchDetailsBundle(match: $match, serverTime: $serverTime, friendsPredictions: $friendsPredictions, endedAt: $endedAt, ownPrediction: $ownPrediction, motmPoll: $motmPoll)';
}


}

/// @nodoc
abstract mixin class $HubMatchDetailsBundleCopyWith<$Res>  {
  factory $HubMatchDetailsBundleCopyWith(HubMatchDetailsBundle value, $Res Function(HubMatchDetailsBundle) _then) = _$HubMatchDetailsBundleCopyWithImpl;
@useResult
$Res call({
 HubMatch match, DateTime serverTime, List<HubFriendPick> friendsPredictions, DateTime? endedAt, HubOwnPrediction? ownPrediction, MotmPoll? motmPoll
});


$HubMatchCopyWith<$Res> get match;$HubOwnPredictionCopyWith<$Res>? get ownPrediction;$MotmPollCopyWith<$Res>? get motmPoll;

}
/// @nodoc
class _$HubMatchDetailsBundleCopyWithImpl<$Res>
    implements $HubMatchDetailsBundleCopyWith<$Res> {
  _$HubMatchDetailsBundleCopyWithImpl(this._self, this._then);

  final HubMatchDetailsBundle _self;
  final $Res Function(HubMatchDetailsBundle) _then;

/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? match = null,Object? serverTime = null,Object? friendsPredictions = null,Object? endedAt = freezed,Object? ownPrediction = freezed,Object? motmPoll = freezed,}) {
  return _then(_self.copyWith(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as HubMatch,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,friendsPredictions: null == friendsPredictions ? _self.friendsPredictions : friendsPredictions // ignore: cast_nullable_to_non_nullable
as List<HubFriendPick>,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownPrediction: freezed == ownPrediction ? _self.ownPrediction : ownPrediction // ignore: cast_nullable_to_non_nullable
as HubOwnPrediction?,motmPoll: freezed == motmPoll ? _self.motmPoll : motmPoll // ignore: cast_nullable_to_non_nullable
as MotmPoll?,
  ));
}
/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubMatchCopyWith<$Res> get match {
  
  return $HubMatchCopyWith<$Res>(_self.match, (value) {
    return _then(_self.copyWith(match: value));
  });
}/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubOwnPredictionCopyWith<$Res>? get ownPrediction {
    if (_self.ownPrediction == null) {
    return null;
  }

  return $HubOwnPredictionCopyWith<$Res>(_self.ownPrediction!, (value) {
    return _then(_self.copyWith(ownPrediction: value));
  });
}/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MotmPollCopyWith<$Res>? get motmPoll {
    if (_self.motmPoll == null) {
    return null;
  }

  return $MotmPollCopyWith<$Res>(_self.motmPoll!, (value) {
    return _then(_self.copyWith(motmPoll: value));
  });
}
}


/// Adds pattern-matching-related methods to [HubMatchDetailsBundle].
extension HubMatchDetailsBundlePatterns on HubMatchDetailsBundle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubMatchDetailsBundle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubMatchDetailsBundle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubMatchDetailsBundle value)  $default,){
final _that = this;
switch (_that) {
case _HubMatchDetailsBundle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubMatchDetailsBundle value)?  $default,){
final _that = this;
switch (_that) {
case _HubMatchDetailsBundle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HubMatch match,  DateTime serverTime,  List<HubFriendPick> friendsPredictions,  DateTime? endedAt,  HubOwnPrediction? ownPrediction,  MotmPoll? motmPoll)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMatchDetailsBundle() when $default != null:
return $default(_that.match,_that.serverTime,_that.friendsPredictions,_that.endedAt,_that.ownPrediction,_that.motmPoll);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HubMatch match,  DateTime serverTime,  List<HubFriendPick> friendsPredictions,  DateTime? endedAt,  HubOwnPrediction? ownPrediction,  MotmPoll? motmPoll)  $default,) {final _that = this;
switch (_that) {
case _HubMatchDetailsBundle():
return $default(_that.match,_that.serverTime,_that.friendsPredictions,_that.endedAt,_that.ownPrediction,_that.motmPoll);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HubMatch match,  DateTime serverTime,  List<HubFriendPick> friendsPredictions,  DateTime? endedAt,  HubOwnPrediction? ownPrediction,  MotmPoll? motmPoll)?  $default,) {final _that = this;
switch (_that) {
case _HubMatchDetailsBundle() when $default != null:
return $default(_that.match,_that.serverTime,_that.friendsPredictions,_that.endedAt,_that.ownPrediction,_that.motmPoll);case _:
  return null;

}
}

}

/// @nodoc


class _HubMatchDetailsBundle implements HubMatchDetailsBundle {
  const _HubMatchDetailsBundle({required this.match, required this.serverTime, required final  List<HubFriendPick> friendsPredictions, this.endedAt, this.ownPrediction, this.motmPoll}): _friendsPredictions = friendsPredictions;
  

@override final  HubMatch match;
@override final  DateTime serverTime;
 final  List<HubFriendPick> _friendsPredictions;
@override List<HubFriendPick> get friendsPredictions {
  if (_friendsPredictions is EqualUnmodifiableListView) return _friendsPredictions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_friendsPredictions);
}

@override final  DateTime? endedAt;
@override final  HubOwnPrediction? ownPrediction;
@override final  MotmPoll? motmPoll;

/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMatchDetailsBundleCopyWith<_HubMatchDetailsBundle> get copyWith => __$HubMatchDetailsBundleCopyWithImpl<_HubMatchDetailsBundle>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMatchDetailsBundle&&(identical(other.match, match) || other.match == match)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other._friendsPredictions, _friendsPredictions)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.ownPrediction, ownPrediction) || other.ownPrediction == ownPrediction)&&(identical(other.motmPoll, motmPoll) || other.motmPoll == motmPoll));
}


@override
int get hashCode => Object.hash(runtimeType,match,serverTime,const DeepCollectionEquality().hash(_friendsPredictions),endedAt,ownPrediction,motmPoll);

@override
String toString() {
  return 'HubMatchDetailsBundle(match: $match, serverTime: $serverTime, friendsPredictions: $friendsPredictions, endedAt: $endedAt, ownPrediction: $ownPrediction, motmPoll: $motmPoll)';
}


}

/// @nodoc
abstract mixin class _$HubMatchDetailsBundleCopyWith<$Res> implements $HubMatchDetailsBundleCopyWith<$Res> {
  factory _$HubMatchDetailsBundleCopyWith(_HubMatchDetailsBundle value, $Res Function(_HubMatchDetailsBundle) _then) = __$HubMatchDetailsBundleCopyWithImpl;
@override @useResult
$Res call({
 HubMatch match, DateTime serverTime, List<HubFriendPick> friendsPredictions, DateTime? endedAt, HubOwnPrediction? ownPrediction, MotmPoll? motmPoll
});


@override $HubMatchCopyWith<$Res> get match;@override $HubOwnPredictionCopyWith<$Res>? get ownPrediction;@override $MotmPollCopyWith<$Res>? get motmPoll;

}
/// @nodoc
class __$HubMatchDetailsBundleCopyWithImpl<$Res>
    implements _$HubMatchDetailsBundleCopyWith<$Res> {
  __$HubMatchDetailsBundleCopyWithImpl(this._self, this._then);

  final _HubMatchDetailsBundle _self;
  final $Res Function(_HubMatchDetailsBundle) _then;

/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? match = null,Object? serverTime = null,Object? friendsPredictions = null,Object? endedAt = freezed,Object? ownPrediction = freezed,Object? motmPoll = freezed,}) {
  return _then(_HubMatchDetailsBundle(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as HubMatch,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,friendsPredictions: null == friendsPredictions ? _self._friendsPredictions : friendsPredictions // ignore: cast_nullable_to_non_nullable
as List<HubFriendPick>,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownPrediction: freezed == ownPrediction ? _self.ownPrediction : ownPrediction // ignore: cast_nullable_to_non_nullable
as HubOwnPrediction?,motmPoll: freezed == motmPoll ? _self.motmPoll : motmPoll // ignore: cast_nullable_to_non_nullable
as MotmPoll?,
  ));
}

/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubMatchCopyWith<$Res> get match {
  
  return $HubMatchCopyWith<$Res>(_self.match, (value) {
    return _then(_self.copyWith(match: value));
  });
}/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubOwnPredictionCopyWith<$Res>? get ownPrediction {
    if (_self.ownPrediction == null) {
    return null;
  }

  return $HubOwnPredictionCopyWith<$Res>(_self.ownPrediction!, (value) {
    return _then(_self.copyWith(ownPrediction: value));
  });
}/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MotmPollCopyWith<$Res>? get motmPoll {
    if (_self.motmPoll == null) {
    return null;
  }

  return $MotmPollCopyWith<$Res>(_self.motmPoll!, (value) {
    return _then(_self.copyWith(motmPoll: value));
  });
}
}

// dart format on
