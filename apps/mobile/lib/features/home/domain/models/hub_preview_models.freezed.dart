// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hub_preview_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HubMeeting {

 DateTime get kickoffAt; String get homeTeamName; String get awayTeamName; int get homeScore; int get awayScore; HubSide? get winner; String? get competitionName;
/// Create a copy of HubMeeting
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMeetingCopyWith<HubMeeting> get copyWith => _$HubMeetingCopyWithImpl<HubMeeting>(this as HubMeeting, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMeeting&&(identical(other.kickoffAt, kickoffAt) || other.kickoffAt == kickoffAt)&&(identical(other.homeTeamName, homeTeamName) || other.homeTeamName == homeTeamName)&&(identical(other.awayTeamName, awayTeamName) || other.awayTeamName == awayTeamName)&&(identical(other.homeScore, homeScore) || other.homeScore == homeScore)&&(identical(other.awayScore, awayScore) || other.awayScore == awayScore)&&(identical(other.winner, winner) || other.winner == winner)&&(identical(other.competitionName, competitionName) || other.competitionName == competitionName));
}


@override
int get hashCode => Object.hash(runtimeType,kickoffAt,homeTeamName,awayTeamName,homeScore,awayScore,winner,competitionName);

@override
String toString() {
  return 'HubMeeting(kickoffAt: $kickoffAt, homeTeamName: $homeTeamName, awayTeamName: $awayTeamName, homeScore: $homeScore, awayScore: $awayScore, winner: $winner, competitionName: $competitionName)';
}


}

/// @nodoc
abstract mixin class $HubMeetingCopyWith<$Res>  {
  factory $HubMeetingCopyWith(HubMeeting value, $Res Function(HubMeeting) _then) = _$HubMeetingCopyWithImpl;
@useResult
$Res call({
 DateTime kickoffAt, String homeTeamName, String awayTeamName, int homeScore, int awayScore, HubSide? winner, String? competitionName
});




}
/// @nodoc
class _$HubMeetingCopyWithImpl<$Res>
    implements $HubMeetingCopyWith<$Res> {
  _$HubMeetingCopyWithImpl(this._self, this._then);

  final HubMeeting _self;
  final $Res Function(HubMeeting) _then;

/// Create a copy of HubMeeting
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kickoffAt = null,Object? homeTeamName = null,Object? awayTeamName = null,Object? homeScore = null,Object? awayScore = null,Object? winner = freezed,Object? competitionName = freezed,}) {
  return _then(_self.copyWith(
kickoffAt: null == kickoffAt ? _self.kickoffAt : kickoffAt // ignore: cast_nullable_to_non_nullable
as DateTime,homeTeamName: null == homeTeamName ? _self.homeTeamName : homeTeamName // ignore: cast_nullable_to_non_nullable
as String,awayTeamName: null == awayTeamName ? _self.awayTeamName : awayTeamName // ignore: cast_nullable_to_non_nullable
as String,homeScore: null == homeScore ? _self.homeScore : homeScore // ignore: cast_nullable_to_non_nullable
as int,awayScore: null == awayScore ? _self.awayScore : awayScore // ignore: cast_nullable_to_non_nullable
as int,winner: freezed == winner ? _self.winner : winner // ignore: cast_nullable_to_non_nullable
as HubSide?,competitionName: freezed == competitionName ? _self.competitionName : competitionName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HubMeeting].
extension HubMeetingPatterns on HubMeeting {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubMeeting value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubMeeting() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubMeeting value)  $default,){
final _that = this;
switch (_that) {
case _HubMeeting():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubMeeting value)?  $default,){
final _that = this;
switch (_that) {
case _HubMeeting() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime kickoffAt,  String homeTeamName,  String awayTeamName,  int homeScore,  int awayScore,  HubSide? winner,  String? competitionName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMeeting() when $default != null:
return $default(_that.kickoffAt,_that.homeTeamName,_that.awayTeamName,_that.homeScore,_that.awayScore,_that.winner,_that.competitionName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime kickoffAt,  String homeTeamName,  String awayTeamName,  int homeScore,  int awayScore,  HubSide? winner,  String? competitionName)  $default,) {final _that = this;
switch (_that) {
case _HubMeeting():
return $default(_that.kickoffAt,_that.homeTeamName,_that.awayTeamName,_that.homeScore,_that.awayScore,_that.winner,_that.competitionName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime kickoffAt,  String homeTeamName,  String awayTeamName,  int homeScore,  int awayScore,  HubSide? winner,  String? competitionName)?  $default,) {final _that = this;
switch (_that) {
case _HubMeeting() when $default != null:
return $default(_that.kickoffAt,_that.homeTeamName,_that.awayTeamName,_that.homeScore,_that.awayScore,_that.winner,_that.competitionName);case _:
  return null;

}
}

}

/// @nodoc


class _HubMeeting implements HubMeeting {
  const _HubMeeting({required this.kickoffAt, required this.homeTeamName, required this.awayTeamName, required this.homeScore, required this.awayScore, this.winner, this.competitionName});
  

@override final  DateTime kickoffAt;
@override final  String homeTeamName;
@override final  String awayTeamName;
@override final  int homeScore;
@override final  int awayScore;
@override final  HubSide? winner;
@override final  String? competitionName;

/// Create a copy of HubMeeting
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMeetingCopyWith<_HubMeeting> get copyWith => __$HubMeetingCopyWithImpl<_HubMeeting>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMeeting&&(identical(other.kickoffAt, kickoffAt) || other.kickoffAt == kickoffAt)&&(identical(other.homeTeamName, homeTeamName) || other.homeTeamName == homeTeamName)&&(identical(other.awayTeamName, awayTeamName) || other.awayTeamName == awayTeamName)&&(identical(other.homeScore, homeScore) || other.homeScore == homeScore)&&(identical(other.awayScore, awayScore) || other.awayScore == awayScore)&&(identical(other.winner, winner) || other.winner == winner)&&(identical(other.competitionName, competitionName) || other.competitionName == competitionName));
}


@override
int get hashCode => Object.hash(runtimeType,kickoffAt,homeTeamName,awayTeamName,homeScore,awayScore,winner,competitionName);

@override
String toString() {
  return 'HubMeeting(kickoffAt: $kickoffAt, homeTeamName: $homeTeamName, awayTeamName: $awayTeamName, homeScore: $homeScore, awayScore: $awayScore, winner: $winner, competitionName: $competitionName)';
}


}

/// @nodoc
abstract mixin class _$HubMeetingCopyWith<$Res> implements $HubMeetingCopyWith<$Res> {
  factory _$HubMeetingCopyWith(_HubMeeting value, $Res Function(_HubMeeting) _then) = __$HubMeetingCopyWithImpl;
@override @useResult
$Res call({
 DateTime kickoffAt, String homeTeamName, String awayTeamName, int homeScore, int awayScore, HubSide? winner, String? competitionName
});




}
/// @nodoc
class __$HubMeetingCopyWithImpl<$Res>
    implements _$HubMeetingCopyWith<$Res> {
  __$HubMeetingCopyWithImpl(this._self, this._then);

  final _HubMeeting _self;
  final $Res Function(_HubMeeting) _then;

/// Create a copy of HubMeeting
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kickoffAt = null,Object? homeTeamName = null,Object? awayTeamName = null,Object? homeScore = null,Object? awayScore = null,Object? winner = freezed,Object? competitionName = freezed,}) {
  return _then(_HubMeeting(
kickoffAt: null == kickoffAt ? _self.kickoffAt : kickoffAt // ignore: cast_nullable_to_non_nullable
as DateTime,homeTeamName: null == homeTeamName ? _self.homeTeamName : homeTeamName // ignore: cast_nullable_to_non_nullable
as String,awayTeamName: null == awayTeamName ? _self.awayTeamName : awayTeamName // ignore: cast_nullable_to_non_nullable
as String,homeScore: null == homeScore ? _self.homeScore : homeScore // ignore: cast_nullable_to_non_nullable
as int,awayScore: null == awayScore ? _self.awayScore : awayScore // ignore: cast_nullable_to_non_nullable
as int,winner: freezed == winner ? _self.winner : winner // ignore: cast_nullable_to_non_nullable
as HubSide?,competitionName: freezed == competitionName ? _self.competitionName : competitionName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$HubHeadToHead {

 List<HubMeeting> get meetings; int get homeWins; int get draws; int get awayWins;
/// Create a copy of HubHeadToHead
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubHeadToHeadCopyWith<HubHeadToHead> get copyWith => _$HubHeadToHeadCopyWithImpl<HubHeadToHead>(this as HubHeadToHead, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubHeadToHead&&const DeepCollectionEquality().equals(other.meetings, meetings)&&(identical(other.homeWins, homeWins) || other.homeWins == homeWins)&&(identical(other.draws, draws) || other.draws == draws)&&(identical(other.awayWins, awayWins) || other.awayWins == awayWins));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(meetings),homeWins,draws,awayWins);

@override
String toString() {
  return 'HubHeadToHead(meetings: $meetings, homeWins: $homeWins, draws: $draws, awayWins: $awayWins)';
}


}

/// @nodoc
abstract mixin class $HubHeadToHeadCopyWith<$Res>  {
  factory $HubHeadToHeadCopyWith(HubHeadToHead value, $Res Function(HubHeadToHead) _then) = _$HubHeadToHeadCopyWithImpl;
@useResult
$Res call({
 List<HubMeeting> meetings, int homeWins, int draws, int awayWins
});




}
/// @nodoc
class _$HubHeadToHeadCopyWithImpl<$Res>
    implements $HubHeadToHeadCopyWith<$Res> {
  _$HubHeadToHeadCopyWithImpl(this._self, this._then);

  final HubHeadToHead _self;
  final $Res Function(HubHeadToHead) _then;

/// Create a copy of HubHeadToHead
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meetings = null,Object? homeWins = null,Object? draws = null,Object? awayWins = null,}) {
  return _then(_self.copyWith(
meetings: null == meetings ? _self.meetings : meetings // ignore: cast_nullable_to_non_nullable
as List<HubMeeting>,homeWins: null == homeWins ? _self.homeWins : homeWins // ignore: cast_nullable_to_non_nullable
as int,draws: null == draws ? _self.draws : draws // ignore: cast_nullable_to_non_nullable
as int,awayWins: null == awayWins ? _self.awayWins : awayWins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HubHeadToHead].
extension HubHeadToHeadPatterns on HubHeadToHead {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubHeadToHead value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubHeadToHead() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubHeadToHead value)  $default,){
final _that = this;
switch (_that) {
case _HubHeadToHead():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubHeadToHead value)?  $default,){
final _that = this;
switch (_that) {
case _HubHeadToHead() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<HubMeeting> meetings,  int homeWins,  int draws,  int awayWins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubHeadToHead() when $default != null:
return $default(_that.meetings,_that.homeWins,_that.draws,_that.awayWins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<HubMeeting> meetings,  int homeWins,  int draws,  int awayWins)  $default,) {final _that = this;
switch (_that) {
case _HubHeadToHead():
return $default(_that.meetings,_that.homeWins,_that.draws,_that.awayWins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<HubMeeting> meetings,  int homeWins,  int draws,  int awayWins)?  $default,) {final _that = this;
switch (_that) {
case _HubHeadToHead() when $default != null:
return $default(_that.meetings,_that.homeWins,_that.draws,_that.awayWins);case _:
  return null;

}
}

}

/// @nodoc


class _HubHeadToHead implements HubHeadToHead {
  const _HubHeadToHead({required final  List<HubMeeting> meetings, required this.homeWins, required this.draws, required this.awayWins}): _meetings = meetings;
  

 final  List<HubMeeting> _meetings;
@override List<HubMeeting> get meetings {
  if (_meetings is EqualUnmodifiableListView) return _meetings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_meetings);
}

@override final  int homeWins;
@override final  int draws;
@override final  int awayWins;

/// Create a copy of HubHeadToHead
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubHeadToHeadCopyWith<_HubHeadToHead> get copyWith => __$HubHeadToHeadCopyWithImpl<_HubHeadToHead>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubHeadToHead&&const DeepCollectionEquality().equals(other._meetings, _meetings)&&(identical(other.homeWins, homeWins) || other.homeWins == homeWins)&&(identical(other.draws, draws) || other.draws == draws)&&(identical(other.awayWins, awayWins) || other.awayWins == awayWins));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_meetings),homeWins,draws,awayWins);

@override
String toString() {
  return 'HubHeadToHead(meetings: $meetings, homeWins: $homeWins, draws: $draws, awayWins: $awayWins)';
}


}

/// @nodoc
abstract mixin class _$HubHeadToHeadCopyWith<$Res> implements $HubHeadToHeadCopyWith<$Res> {
  factory _$HubHeadToHeadCopyWith(_HubHeadToHead value, $Res Function(_HubHeadToHead) _then) = __$HubHeadToHeadCopyWithImpl;
@override @useResult
$Res call({
 List<HubMeeting> meetings, int homeWins, int draws, int awayWins
});




}
/// @nodoc
class __$HubHeadToHeadCopyWithImpl<$Res>
    implements _$HubHeadToHeadCopyWith<$Res> {
  __$HubHeadToHeadCopyWithImpl(this._self, this._then);

  final _HubHeadToHead _self;
  final $Res Function(_HubHeadToHead) _then;

/// Create a copy of HubHeadToHead
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meetings = null,Object? homeWins = null,Object? draws = null,Object? awayWins = null,}) {
  return _then(_HubHeadToHead(
meetings: null == meetings ? _self._meetings : meetings // ignore: cast_nullable_to_non_nullable
as List<HubMeeting>,homeWins: null == homeWins ? _self.homeWins : homeWins // ignore: cast_nullable_to_non_nullable
as int,draws: null == draws ? _self.draws : draws // ignore: cast_nullable_to_non_nullable
as int,awayWins: null == awayWins ? _self.awayWins : awayWins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$HubTeamStanding {

 int get position; int get points; String get competitionName;
/// Create a copy of HubTeamStanding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubTeamStandingCopyWith<HubTeamStanding> get copyWith => _$HubTeamStandingCopyWithImpl<HubTeamStanding>(this as HubTeamStanding, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubTeamStanding&&(identical(other.position, position) || other.position == position)&&(identical(other.points, points) || other.points == points)&&(identical(other.competitionName, competitionName) || other.competitionName == competitionName));
}


@override
int get hashCode => Object.hash(runtimeType,position,points,competitionName);

@override
String toString() {
  return 'HubTeamStanding(position: $position, points: $points, competitionName: $competitionName)';
}


}

/// @nodoc
abstract mixin class $HubTeamStandingCopyWith<$Res>  {
  factory $HubTeamStandingCopyWith(HubTeamStanding value, $Res Function(HubTeamStanding) _then) = _$HubTeamStandingCopyWithImpl;
@useResult
$Res call({
 int position, int points, String competitionName
});




}
/// @nodoc
class _$HubTeamStandingCopyWithImpl<$Res>
    implements $HubTeamStandingCopyWith<$Res> {
  _$HubTeamStandingCopyWithImpl(this._self, this._then);

  final HubTeamStanding _self;
  final $Res Function(HubTeamStanding) _then;

/// Create a copy of HubTeamStanding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? position = null,Object? points = null,Object? competitionName = null,}) {
  return _then(_self.copyWith(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,competitionName: null == competitionName ? _self.competitionName : competitionName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HubTeamStanding].
extension HubTeamStandingPatterns on HubTeamStanding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubTeamStanding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubTeamStanding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubTeamStanding value)  $default,){
final _that = this;
switch (_that) {
case _HubTeamStanding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubTeamStanding value)?  $default,){
final _that = this;
switch (_that) {
case _HubTeamStanding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int position,  int points,  String competitionName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubTeamStanding() when $default != null:
return $default(_that.position,_that.points,_that.competitionName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int position,  int points,  String competitionName)  $default,) {final _that = this;
switch (_that) {
case _HubTeamStanding():
return $default(_that.position,_that.points,_that.competitionName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int position,  int points,  String competitionName)?  $default,) {final _that = this;
switch (_that) {
case _HubTeamStanding() when $default != null:
return $default(_that.position,_that.points,_that.competitionName);case _:
  return null;

}
}

}

/// @nodoc


class _HubTeamStanding implements HubTeamStanding {
  const _HubTeamStanding({required this.position, required this.points, required this.competitionName});
  

@override final  int position;
@override final  int points;
@override final  String competitionName;

/// Create a copy of HubTeamStanding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubTeamStandingCopyWith<_HubTeamStanding> get copyWith => __$HubTeamStandingCopyWithImpl<_HubTeamStanding>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubTeamStanding&&(identical(other.position, position) || other.position == position)&&(identical(other.points, points) || other.points == points)&&(identical(other.competitionName, competitionName) || other.competitionName == competitionName));
}


@override
int get hashCode => Object.hash(runtimeType,position,points,competitionName);

@override
String toString() {
  return 'HubTeamStanding(position: $position, points: $points, competitionName: $competitionName)';
}


}

/// @nodoc
abstract mixin class _$HubTeamStandingCopyWith<$Res> implements $HubTeamStandingCopyWith<$Res> {
  factory _$HubTeamStandingCopyWith(_HubTeamStanding value, $Res Function(_HubTeamStanding) _then) = __$HubTeamStandingCopyWithImpl;
@override @useResult
$Res call({
 int position, int points, String competitionName
});




}
/// @nodoc
class __$HubTeamStandingCopyWithImpl<$Res>
    implements _$HubTeamStandingCopyWith<$Res> {
  __$HubTeamStandingCopyWithImpl(this._self, this._then);

  final _HubTeamStanding _self;
  final $Res Function(_HubTeamStanding) _then;

/// Create a copy of HubTeamStanding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? position = null,Object? points = null,Object? competitionName = null,}) {
  return _then(_HubTeamStanding(
position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,competitionName: null == competitionName ? _self.competitionName : competitionName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$HubTeamForm {

 List<HubFormResult> get results; HubTeamStanding? get standing;
/// Create a copy of HubTeamForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubTeamFormCopyWith<HubTeamForm> get copyWith => _$HubTeamFormCopyWithImpl<HubTeamForm>(this as HubTeamForm, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubTeamForm&&const DeepCollectionEquality().equals(other.results, results)&&(identical(other.standing, standing) || other.standing == standing));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(results),standing);

@override
String toString() {
  return 'HubTeamForm(results: $results, standing: $standing)';
}


}

/// @nodoc
abstract mixin class $HubTeamFormCopyWith<$Res>  {
  factory $HubTeamFormCopyWith(HubTeamForm value, $Res Function(HubTeamForm) _then) = _$HubTeamFormCopyWithImpl;
@useResult
$Res call({
 List<HubFormResult> results, HubTeamStanding? standing
});


$HubTeamStandingCopyWith<$Res>? get standing;

}
/// @nodoc
class _$HubTeamFormCopyWithImpl<$Res>
    implements $HubTeamFormCopyWith<$Res> {
  _$HubTeamFormCopyWithImpl(this._self, this._then);

  final HubTeamForm _self;
  final $Res Function(HubTeamForm) _then;

/// Create a copy of HubTeamForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,Object? standing = freezed,}) {
  return _then(_self.copyWith(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<HubFormResult>,standing: freezed == standing ? _self.standing : standing // ignore: cast_nullable_to_non_nullable
as HubTeamStanding?,
  ));
}
/// Create a copy of HubTeamForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamStandingCopyWith<$Res>? get standing {
    if (_self.standing == null) {
    return null;
  }

  return $HubTeamStandingCopyWith<$Res>(_self.standing!, (value) {
    return _then(_self.copyWith(standing: value));
  });
}
}


/// Adds pattern-matching-related methods to [HubTeamForm].
extension HubTeamFormPatterns on HubTeamForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubTeamForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubTeamForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubTeamForm value)  $default,){
final _that = this;
switch (_that) {
case _HubTeamForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubTeamForm value)?  $default,){
final _that = this;
switch (_that) {
case _HubTeamForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<HubFormResult> results,  HubTeamStanding? standing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubTeamForm() when $default != null:
return $default(_that.results,_that.standing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<HubFormResult> results,  HubTeamStanding? standing)  $default,) {final _that = this;
switch (_that) {
case _HubTeamForm():
return $default(_that.results,_that.standing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<HubFormResult> results,  HubTeamStanding? standing)?  $default,) {final _that = this;
switch (_that) {
case _HubTeamForm() when $default != null:
return $default(_that.results,_that.standing);case _:
  return null;

}
}

}

/// @nodoc


class _HubTeamForm implements HubTeamForm {
  const _HubTeamForm({required final  List<HubFormResult> results, this.standing}): _results = results;
  

 final  List<HubFormResult> _results;
@override List<HubFormResult> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

@override final  HubTeamStanding? standing;

/// Create a copy of HubTeamForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubTeamFormCopyWith<_HubTeamForm> get copyWith => __$HubTeamFormCopyWithImpl<_HubTeamForm>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubTeamForm&&const DeepCollectionEquality().equals(other._results, _results)&&(identical(other.standing, standing) || other.standing == standing));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_results),standing);

@override
String toString() {
  return 'HubTeamForm(results: $results, standing: $standing)';
}


}

/// @nodoc
abstract mixin class _$HubTeamFormCopyWith<$Res> implements $HubTeamFormCopyWith<$Res> {
  factory _$HubTeamFormCopyWith(_HubTeamForm value, $Res Function(_HubTeamForm) _then) = __$HubTeamFormCopyWithImpl;
@override @useResult
$Res call({
 List<HubFormResult> results, HubTeamStanding? standing
});


@override $HubTeamStandingCopyWith<$Res>? get standing;

}
/// @nodoc
class __$HubTeamFormCopyWithImpl<$Res>
    implements _$HubTeamFormCopyWith<$Res> {
  __$HubTeamFormCopyWithImpl(this._self, this._then);

  final _HubTeamForm _self;
  final $Res Function(_HubTeamForm) _then;

/// Create a copy of HubTeamForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,Object? standing = freezed,}) {
  return _then(_HubTeamForm(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<HubFormResult>,standing: freezed == standing ? _self.standing : standing // ignore: cast_nullable_to_non_nullable
as HubTeamStanding?,
  ));
}

/// Create a copy of HubTeamForm
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamStandingCopyWith<$Res>? get standing {
    if (_self.standing == null) {
    return null;
  }

  return $HubTeamStandingCopyWith<$Res>(_self.standing!, (value) {
    return _then(_self.copyWith(standing: value));
  });
}
}

/// @nodoc
mixin _$HubMatchPreview {

 HubTeamForm get homeForm; HubTeamForm get awayForm; HubHeadToHead? get headToHead;
/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMatchPreviewCopyWith<HubMatchPreview> get copyWith => _$HubMatchPreviewCopyWithImpl<HubMatchPreview>(this as HubMatchPreview, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMatchPreview&&(identical(other.homeForm, homeForm) || other.homeForm == homeForm)&&(identical(other.awayForm, awayForm) || other.awayForm == awayForm)&&(identical(other.headToHead, headToHead) || other.headToHead == headToHead));
}


@override
int get hashCode => Object.hash(runtimeType,homeForm,awayForm,headToHead);

@override
String toString() {
  return 'HubMatchPreview(homeForm: $homeForm, awayForm: $awayForm, headToHead: $headToHead)';
}


}

/// @nodoc
abstract mixin class $HubMatchPreviewCopyWith<$Res>  {
  factory $HubMatchPreviewCopyWith(HubMatchPreview value, $Res Function(HubMatchPreview) _then) = _$HubMatchPreviewCopyWithImpl;
@useResult
$Res call({
 HubTeamForm homeForm, HubTeamForm awayForm, HubHeadToHead? headToHead
});


$HubTeamFormCopyWith<$Res> get homeForm;$HubTeamFormCopyWith<$Res> get awayForm;$HubHeadToHeadCopyWith<$Res>? get headToHead;

}
/// @nodoc
class _$HubMatchPreviewCopyWithImpl<$Res>
    implements $HubMatchPreviewCopyWith<$Res> {
  _$HubMatchPreviewCopyWithImpl(this._self, this._then);

  final HubMatchPreview _self;
  final $Res Function(HubMatchPreview) _then;

/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? homeForm = null,Object? awayForm = null,Object? headToHead = freezed,}) {
  return _then(_self.copyWith(
homeForm: null == homeForm ? _self.homeForm : homeForm // ignore: cast_nullable_to_non_nullable
as HubTeamForm,awayForm: null == awayForm ? _self.awayForm : awayForm // ignore: cast_nullable_to_non_nullable
as HubTeamForm,headToHead: freezed == headToHead ? _self.headToHead : headToHead // ignore: cast_nullable_to_non_nullable
as HubHeadToHead?,
  ));
}
/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamFormCopyWith<$Res> get homeForm {
  
  return $HubTeamFormCopyWith<$Res>(_self.homeForm, (value) {
    return _then(_self.copyWith(homeForm: value));
  });
}/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamFormCopyWith<$Res> get awayForm {
  
  return $HubTeamFormCopyWith<$Res>(_self.awayForm, (value) {
    return _then(_self.copyWith(awayForm: value));
  });
}/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubHeadToHeadCopyWith<$Res>? get headToHead {
    if (_self.headToHead == null) {
    return null;
  }

  return $HubHeadToHeadCopyWith<$Res>(_self.headToHead!, (value) {
    return _then(_self.copyWith(headToHead: value));
  });
}
}


/// Adds pattern-matching-related methods to [HubMatchPreview].
extension HubMatchPreviewPatterns on HubMatchPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubMatchPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubMatchPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubMatchPreview value)  $default,){
final _that = this;
switch (_that) {
case _HubMatchPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubMatchPreview value)?  $default,){
final _that = this;
switch (_that) {
case _HubMatchPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HubTeamForm homeForm,  HubTeamForm awayForm,  HubHeadToHead? headToHead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMatchPreview() when $default != null:
return $default(_that.homeForm,_that.awayForm,_that.headToHead);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HubTeamForm homeForm,  HubTeamForm awayForm,  HubHeadToHead? headToHead)  $default,) {final _that = this;
switch (_that) {
case _HubMatchPreview():
return $default(_that.homeForm,_that.awayForm,_that.headToHead);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HubTeamForm homeForm,  HubTeamForm awayForm,  HubHeadToHead? headToHead)?  $default,) {final _that = this;
switch (_that) {
case _HubMatchPreview() when $default != null:
return $default(_that.homeForm,_that.awayForm,_that.headToHead);case _:
  return null;

}
}

}

/// @nodoc


class _HubMatchPreview implements HubMatchPreview {
  const _HubMatchPreview({required this.homeForm, required this.awayForm, this.headToHead});
  

@override final  HubTeamForm homeForm;
@override final  HubTeamForm awayForm;
@override final  HubHeadToHead? headToHead;

/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMatchPreviewCopyWith<_HubMatchPreview> get copyWith => __$HubMatchPreviewCopyWithImpl<_HubMatchPreview>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMatchPreview&&(identical(other.homeForm, homeForm) || other.homeForm == homeForm)&&(identical(other.awayForm, awayForm) || other.awayForm == awayForm)&&(identical(other.headToHead, headToHead) || other.headToHead == headToHead));
}


@override
int get hashCode => Object.hash(runtimeType,homeForm,awayForm,headToHead);

@override
String toString() {
  return 'HubMatchPreview(homeForm: $homeForm, awayForm: $awayForm, headToHead: $headToHead)';
}


}

/// @nodoc
abstract mixin class _$HubMatchPreviewCopyWith<$Res> implements $HubMatchPreviewCopyWith<$Res> {
  factory _$HubMatchPreviewCopyWith(_HubMatchPreview value, $Res Function(_HubMatchPreview) _then) = __$HubMatchPreviewCopyWithImpl;
@override @useResult
$Res call({
 HubTeamForm homeForm, HubTeamForm awayForm, HubHeadToHead? headToHead
});


@override $HubTeamFormCopyWith<$Res> get homeForm;@override $HubTeamFormCopyWith<$Res> get awayForm;@override $HubHeadToHeadCopyWith<$Res>? get headToHead;

}
/// @nodoc
class __$HubMatchPreviewCopyWithImpl<$Res>
    implements _$HubMatchPreviewCopyWith<$Res> {
  __$HubMatchPreviewCopyWithImpl(this._self, this._then);

  final _HubMatchPreview _self;
  final $Res Function(_HubMatchPreview) _then;

/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? homeForm = null,Object? awayForm = null,Object? headToHead = freezed,}) {
  return _then(_HubMatchPreview(
homeForm: null == homeForm ? _self.homeForm : homeForm // ignore: cast_nullable_to_non_nullable
as HubTeamForm,awayForm: null == awayForm ? _self.awayForm : awayForm // ignore: cast_nullable_to_non_nullable
as HubTeamForm,headToHead: freezed == headToHead ? _self.headToHead : headToHead // ignore: cast_nullable_to_non_nullable
as HubHeadToHead?,
  ));
}

/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamFormCopyWith<$Res> get homeForm {
  
  return $HubTeamFormCopyWith<$Res>(_self.homeForm, (value) {
    return _then(_self.copyWith(homeForm: value));
  });
}/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamFormCopyWith<$Res> get awayForm {
  
  return $HubTeamFormCopyWith<$Res>(_self.awayForm, (value) {
    return _then(_self.copyWith(awayForm: value));
  });
}/// Create a copy of HubMatchPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubHeadToHeadCopyWith<$Res>? get headToHead {
    if (_self.headToHead == null) {
    return null;
  }

  return $HubHeadToHeadCopyWith<$Res>(_self.headToHead!, (value) {
    return _then(_self.copyWith(headToHead: value));
  });
}
}

// dart format on
