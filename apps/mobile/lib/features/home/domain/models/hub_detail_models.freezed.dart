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
mixin _$HubMatchDetailsBundle {

 HubMatch get match; DateTime get serverTime; List<HubFriendPick> get friendsPredictions; DateTime? get endedAt; HubOwnPrediction? get ownPrediction; String? get venue; int? get liveMinute; bool get hasLineups; List<HubMatchEvent> get events; List<HubTeamStat> get stats; List<HubLineup> get lineups; HubMatchPreview? get preview; HubMotmStanding? get motm;
/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMatchDetailsBundleCopyWith<HubMatchDetailsBundle> get copyWith => _$HubMatchDetailsBundleCopyWithImpl<HubMatchDetailsBundle>(this as HubMatchDetailsBundle, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMatchDetailsBundle&&(identical(other.match, match) || other.match == match)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.friendsPredictions, friendsPredictions)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.ownPrediction, ownPrediction) || other.ownPrediction == ownPrediction)&&(identical(other.venue, venue) || other.venue == venue)&&(identical(other.liveMinute, liveMinute) || other.liveMinute == liveMinute)&&(identical(other.hasLineups, hasLineups) || other.hasLineups == hasLineups)&&const DeepCollectionEquality().equals(other.events, events)&&const DeepCollectionEquality().equals(other.stats, stats)&&const DeepCollectionEquality().equals(other.lineups, lineups)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.motm, motm) || other.motm == motm));
}


@override
int get hashCode => Object.hash(runtimeType,match,serverTime,const DeepCollectionEquality().hash(friendsPredictions),endedAt,ownPrediction,venue,liveMinute,hasLineups,const DeepCollectionEquality().hash(events),const DeepCollectionEquality().hash(stats),const DeepCollectionEquality().hash(lineups),preview,motm);

@override
String toString() {
  return 'HubMatchDetailsBundle(match: $match, serverTime: $serverTime, friendsPredictions: $friendsPredictions, endedAt: $endedAt, ownPrediction: $ownPrediction, venue: $venue, liveMinute: $liveMinute, hasLineups: $hasLineups, events: $events, stats: $stats, lineups: $lineups, preview: $preview, motm: $motm)';
}


}

/// @nodoc
abstract mixin class $HubMatchDetailsBundleCopyWith<$Res>  {
  factory $HubMatchDetailsBundleCopyWith(HubMatchDetailsBundle value, $Res Function(HubMatchDetailsBundle) _then) = _$HubMatchDetailsBundleCopyWithImpl;
@useResult
$Res call({
 HubMatch match, DateTime serverTime, List<HubFriendPick> friendsPredictions, DateTime? endedAt, HubOwnPrediction? ownPrediction, String? venue, int? liveMinute, bool hasLineups, List<HubMatchEvent> events, List<HubTeamStat> stats, List<HubLineup> lineups, HubMatchPreview? preview, HubMotmStanding? motm
});


$HubMatchCopyWith<$Res> get match;$HubOwnPredictionCopyWith<$Res>? get ownPrediction;$HubMatchPreviewCopyWith<$Res>? get preview;$HubMotmStandingCopyWith<$Res>? get motm;

}
/// @nodoc
class _$HubMatchDetailsBundleCopyWithImpl<$Res>
    implements $HubMatchDetailsBundleCopyWith<$Res> {
  _$HubMatchDetailsBundleCopyWithImpl(this._self, this._then);

  final HubMatchDetailsBundle _self;
  final $Res Function(HubMatchDetailsBundle) _then;

/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? match = null,Object? serverTime = null,Object? friendsPredictions = null,Object? endedAt = freezed,Object? ownPrediction = freezed,Object? venue = freezed,Object? liveMinute = freezed,Object? hasLineups = null,Object? events = null,Object? stats = null,Object? lineups = null,Object? preview = freezed,Object? motm = freezed,}) {
  return _then(_self.copyWith(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as HubMatch,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,friendsPredictions: null == friendsPredictions ? _self.friendsPredictions : friendsPredictions // ignore: cast_nullable_to_non_nullable
as List<HubFriendPick>,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownPrediction: freezed == ownPrediction ? _self.ownPrediction : ownPrediction // ignore: cast_nullable_to_non_nullable
as HubOwnPrediction?,venue: freezed == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as String?,liveMinute: freezed == liveMinute ? _self.liveMinute : liveMinute // ignore: cast_nullable_to_non_nullable
as int?,hasLineups: null == hasLineups ? _self.hasLineups : hasLineups // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<HubMatchEvent>,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as List<HubTeamStat>,lineups: null == lineups ? _self.lineups : lineups // ignore: cast_nullable_to_non_nullable
as List<HubLineup>,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as HubMatchPreview?,motm: freezed == motm ? _self.motm : motm // ignore: cast_nullable_to_non_nullable
as HubMotmStanding?,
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
$HubMatchPreviewCopyWith<$Res>? get preview {
    if (_self.preview == null) {
    return null;
  }

  return $HubMatchPreviewCopyWith<$Res>(_self.preview!, (value) {
    return _then(_self.copyWith(preview: value));
  });
}/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubMotmStandingCopyWith<$Res>? get motm {
    if (_self.motm == null) {
    return null;
  }

  return $HubMotmStandingCopyWith<$Res>(_self.motm!, (value) {
    return _then(_self.copyWith(motm: value));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HubMatch match,  DateTime serverTime,  List<HubFriendPick> friendsPredictions,  DateTime? endedAt,  HubOwnPrediction? ownPrediction,  String? venue,  int? liveMinute,  bool hasLineups,  List<HubMatchEvent> events,  List<HubTeamStat> stats,  List<HubLineup> lineups,  HubMatchPreview? preview,  HubMotmStanding? motm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMatchDetailsBundle() when $default != null:
return $default(_that.match,_that.serverTime,_that.friendsPredictions,_that.endedAt,_that.ownPrediction,_that.venue,_that.liveMinute,_that.hasLineups,_that.events,_that.stats,_that.lineups,_that.preview,_that.motm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HubMatch match,  DateTime serverTime,  List<HubFriendPick> friendsPredictions,  DateTime? endedAt,  HubOwnPrediction? ownPrediction,  String? venue,  int? liveMinute,  bool hasLineups,  List<HubMatchEvent> events,  List<HubTeamStat> stats,  List<HubLineup> lineups,  HubMatchPreview? preview,  HubMotmStanding? motm)  $default,) {final _that = this;
switch (_that) {
case _HubMatchDetailsBundle():
return $default(_that.match,_that.serverTime,_that.friendsPredictions,_that.endedAt,_that.ownPrediction,_that.venue,_that.liveMinute,_that.hasLineups,_that.events,_that.stats,_that.lineups,_that.preview,_that.motm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HubMatch match,  DateTime serverTime,  List<HubFriendPick> friendsPredictions,  DateTime? endedAt,  HubOwnPrediction? ownPrediction,  String? venue,  int? liveMinute,  bool hasLineups,  List<HubMatchEvent> events,  List<HubTeamStat> stats,  List<HubLineup> lineups,  HubMatchPreview? preview,  HubMotmStanding? motm)?  $default,) {final _that = this;
switch (_that) {
case _HubMatchDetailsBundle() when $default != null:
return $default(_that.match,_that.serverTime,_that.friendsPredictions,_that.endedAt,_that.ownPrediction,_that.venue,_that.liveMinute,_that.hasLineups,_that.events,_that.stats,_that.lineups,_that.preview,_that.motm);case _:
  return null;

}
}

}

/// @nodoc


class _HubMatchDetailsBundle extends HubMatchDetailsBundle {
  const _HubMatchDetailsBundle({required this.match, required this.serverTime, required final  List<HubFriendPick> friendsPredictions, this.endedAt, this.ownPrediction, this.venue, this.liveMinute, this.hasLineups = false, final  List<HubMatchEvent> events = const <HubMatchEvent>[], final  List<HubTeamStat> stats = const <HubTeamStat>[], final  List<HubLineup> lineups = const <HubLineup>[], this.preview, this.motm}): _friendsPredictions = friendsPredictions,_events = events,_stats = stats,_lineups = lineups,super._();
  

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
@override final  String? venue;
@override final  int? liveMinute;
@override@JsonKey() final  bool hasLineups;
 final  List<HubMatchEvent> _events;
@override@JsonKey() List<HubMatchEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

 final  List<HubTeamStat> _stats;
@override@JsonKey() List<HubTeamStat> get stats {
  if (_stats is EqualUnmodifiableListView) return _stats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stats);
}

 final  List<HubLineup> _lineups;
@override@JsonKey() List<HubLineup> get lineups {
  if (_lineups is EqualUnmodifiableListView) return _lineups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lineups);
}

@override final  HubMatchPreview? preview;
@override final  HubMotmStanding? motm;

/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMatchDetailsBundleCopyWith<_HubMatchDetailsBundle> get copyWith => __$HubMatchDetailsBundleCopyWithImpl<_HubMatchDetailsBundle>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMatchDetailsBundle&&(identical(other.match, match) || other.match == match)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other._friendsPredictions, _friendsPredictions)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.ownPrediction, ownPrediction) || other.ownPrediction == ownPrediction)&&(identical(other.venue, venue) || other.venue == venue)&&(identical(other.liveMinute, liveMinute) || other.liveMinute == liveMinute)&&(identical(other.hasLineups, hasLineups) || other.hasLineups == hasLineups)&&const DeepCollectionEquality().equals(other._events, _events)&&const DeepCollectionEquality().equals(other._stats, _stats)&&const DeepCollectionEquality().equals(other._lineups, _lineups)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.motm, motm) || other.motm == motm));
}


@override
int get hashCode => Object.hash(runtimeType,match,serverTime,const DeepCollectionEquality().hash(_friendsPredictions),endedAt,ownPrediction,venue,liveMinute,hasLineups,const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_stats),const DeepCollectionEquality().hash(_lineups),preview,motm);

@override
String toString() {
  return 'HubMatchDetailsBundle(match: $match, serverTime: $serverTime, friendsPredictions: $friendsPredictions, endedAt: $endedAt, ownPrediction: $ownPrediction, venue: $venue, liveMinute: $liveMinute, hasLineups: $hasLineups, events: $events, stats: $stats, lineups: $lineups, preview: $preview, motm: $motm)';
}


}

/// @nodoc
abstract mixin class _$HubMatchDetailsBundleCopyWith<$Res> implements $HubMatchDetailsBundleCopyWith<$Res> {
  factory _$HubMatchDetailsBundleCopyWith(_HubMatchDetailsBundle value, $Res Function(_HubMatchDetailsBundle) _then) = __$HubMatchDetailsBundleCopyWithImpl;
@override @useResult
$Res call({
 HubMatch match, DateTime serverTime, List<HubFriendPick> friendsPredictions, DateTime? endedAt, HubOwnPrediction? ownPrediction, String? venue, int? liveMinute, bool hasLineups, List<HubMatchEvent> events, List<HubTeamStat> stats, List<HubLineup> lineups, HubMatchPreview? preview, HubMotmStanding? motm
});


@override $HubMatchCopyWith<$Res> get match;@override $HubOwnPredictionCopyWith<$Res>? get ownPrediction;@override $HubMatchPreviewCopyWith<$Res>? get preview;@override $HubMotmStandingCopyWith<$Res>? get motm;

}
/// @nodoc
class __$HubMatchDetailsBundleCopyWithImpl<$Res>
    implements _$HubMatchDetailsBundleCopyWith<$Res> {
  __$HubMatchDetailsBundleCopyWithImpl(this._self, this._then);

  final _HubMatchDetailsBundle _self;
  final $Res Function(_HubMatchDetailsBundle) _then;

/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? match = null,Object? serverTime = null,Object? friendsPredictions = null,Object? endedAt = freezed,Object? ownPrediction = freezed,Object? venue = freezed,Object? liveMinute = freezed,Object? hasLineups = null,Object? events = null,Object? stats = null,Object? lineups = null,Object? preview = freezed,Object? motm = freezed,}) {
  return _then(_HubMatchDetailsBundle(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as HubMatch,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,friendsPredictions: null == friendsPredictions ? _self._friendsPredictions : friendsPredictions // ignore: cast_nullable_to_non_nullable
as List<HubFriendPick>,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownPrediction: freezed == ownPrediction ? _self.ownPrediction : ownPrediction // ignore: cast_nullable_to_non_nullable
as HubOwnPrediction?,venue: freezed == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as String?,liveMinute: freezed == liveMinute ? _self.liveMinute : liveMinute // ignore: cast_nullable_to_non_nullable
as int?,hasLineups: null == hasLineups ? _self.hasLineups : hasLineups // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<HubMatchEvent>,stats: null == stats ? _self._stats : stats // ignore: cast_nullable_to_non_nullable
as List<HubTeamStat>,lineups: null == lineups ? _self._lineups : lineups // ignore: cast_nullable_to_non_nullable
as List<HubLineup>,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as HubMatchPreview?,motm: freezed == motm ? _self.motm : motm // ignore: cast_nullable_to_non_nullable
as HubMotmStanding?,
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
$HubMatchPreviewCopyWith<$Res>? get preview {
    if (_self.preview == null) {
    return null;
  }

  return $HubMatchPreviewCopyWith<$Res>(_self.preview!, (value) {
    return _then(_self.copyWith(preview: value));
  });
}/// Create a copy of HubMatchDetailsBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubMotmStandingCopyWith<$Res>? get motm {
    if (_self.motm == null) {
    return null;
  }

  return $HubMotmStandingCopyWith<$Res>(_self.motm!, (value) {
    return _then(_self.copyWith(motm: value));
  });
}
}

// dart format on
