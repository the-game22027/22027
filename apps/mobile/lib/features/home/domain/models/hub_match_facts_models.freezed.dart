// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hub_match_facts_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HubMatchEvent {

 HubSide get side; int get minute; HubEventType get type; String get playerName; int? get extraMinute;/// The assist of a goal, or the player who came off for a substitution.
 String? get relatedPlayerName;
/// Create a copy of HubMatchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMatchEventCopyWith<HubMatchEvent> get copyWith => _$HubMatchEventCopyWithImpl<HubMatchEvent>(this as HubMatchEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMatchEvent&&(identical(other.side, side) || other.side == side)&&(identical(other.minute, minute) || other.minute == minute)&&(identical(other.type, type) || other.type == type)&&(identical(other.playerName, playerName) || other.playerName == playerName)&&(identical(other.extraMinute, extraMinute) || other.extraMinute == extraMinute)&&(identical(other.relatedPlayerName, relatedPlayerName) || other.relatedPlayerName == relatedPlayerName));
}


@override
int get hashCode => Object.hash(runtimeType,side,minute,type,playerName,extraMinute,relatedPlayerName);

@override
String toString() {
  return 'HubMatchEvent(side: $side, minute: $minute, type: $type, playerName: $playerName, extraMinute: $extraMinute, relatedPlayerName: $relatedPlayerName)';
}


}

/// @nodoc
abstract mixin class $HubMatchEventCopyWith<$Res>  {
  factory $HubMatchEventCopyWith(HubMatchEvent value, $Res Function(HubMatchEvent) _then) = _$HubMatchEventCopyWithImpl;
@useResult
$Res call({
 HubSide side, int minute, HubEventType type, String playerName, int? extraMinute, String? relatedPlayerName
});




}
/// @nodoc
class _$HubMatchEventCopyWithImpl<$Res>
    implements $HubMatchEventCopyWith<$Res> {
  _$HubMatchEventCopyWithImpl(this._self, this._then);

  final HubMatchEvent _self;
  final $Res Function(HubMatchEvent) _then;

/// Create a copy of HubMatchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? side = null,Object? minute = null,Object? type = null,Object? playerName = null,Object? extraMinute = freezed,Object? relatedPlayerName = freezed,}) {
  return _then(_self.copyWith(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as HubSide,minute: null == minute ? _self.minute : minute // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as HubEventType,playerName: null == playerName ? _self.playerName : playerName // ignore: cast_nullable_to_non_nullable
as String,extraMinute: freezed == extraMinute ? _self.extraMinute : extraMinute // ignore: cast_nullable_to_non_nullable
as int?,relatedPlayerName: freezed == relatedPlayerName ? _self.relatedPlayerName : relatedPlayerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HubMatchEvent].
extension HubMatchEventPatterns on HubMatchEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubMatchEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubMatchEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubMatchEvent value)  $default,){
final _that = this;
switch (_that) {
case _HubMatchEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubMatchEvent value)?  $default,){
final _that = this;
switch (_that) {
case _HubMatchEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HubSide side,  int minute,  HubEventType type,  String playerName,  int? extraMinute,  String? relatedPlayerName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMatchEvent() when $default != null:
return $default(_that.side,_that.minute,_that.type,_that.playerName,_that.extraMinute,_that.relatedPlayerName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HubSide side,  int minute,  HubEventType type,  String playerName,  int? extraMinute,  String? relatedPlayerName)  $default,) {final _that = this;
switch (_that) {
case _HubMatchEvent():
return $default(_that.side,_that.minute,_that.type,_that.playerName,_that.extraMinute,_that.relatedPlayerName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HubSide side,  int minute,  HubEventType type,  String playerName,  int? extraMinute,  String? relatedPlayerName)?  $default,) {final _that = this;
switch (_that) {
case _HubMatchEvent() when $default != null:
return $default(_that.side,_that.minute,_that.type,_that.playerName,_that.extraMinute,_that.relatedPlayerName);case _:
  return null;

}
}

}

/// @nodoc


class _HubMatchEvent implements HubMatchEvent {
  const _HubMatchEvent({required this.side, required this.minute, required this.type, required this.playerName, this.extraMinute, this.relatedPlayerName});
  

@override final  HubSide side;
@override final  int minute;
@override final  HubEventType type;
@override final  String playerName;
@override final  int? extraMinute;
/// The assist of a goal, or the player who came off for a substitution.
@override final  String? relatedPlayerName;

/// Create a copy of HubMatchEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMatchEventCopyWith<_HubMatchEvent> get copyWith => __$HubMatchEventCopyWithImpl<_HubMatchEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMatchEvent&&(identical(other.side, side) || other.side == side)&&(identical(other.minute, minute) || other.minute == minute)&&(identical(other.type, type) || other.type == type)&&(identical(other.playerName, playerName) || other.playerName == playerName)&&(identical(other.extraMinute, extraMinute) || other.extraMinute == extraMinute)&&(identical(other.relatedPlayerName, relatedPlayerName) || other.relatedPlayerName == relatedPlayerName));
}


@override
int get hashCode => Object.hash(runtimeType,side,minute,type,playerName,extraMinute,relatedPlayerName);

@override
String toString() {
  return 'HubMatchEvent(side: $side, minute: $minute, type: $type, playerName: $playerName, extraMinute: $extraMinute, relatedPlayerName: $relatedPlayerName)';
}


}

/// @nodoc
abstract mixin class _$HubMatchEventCopyWith<$Res> implements $HubMatchEventCopyWith<$Res> {
  factory _$HubMatchEventCopyWith(_HubMatchEvent value, $Res Function(_HubMatchEvent) _then) = __$HubMatchEventCopyWithImpl;
@override @useResult
$Res call({
 HubSide side, int minute, HubEventType type, String playerName, int? extraMinute, String? relatedPlayerName
});




}
/// @nodoc
class __$HubMatchEventCopyWithImpl<$Res>
    implements _$HubMatchEventCopyWith<$Res> {
  __$HubMatchEventCopyWithImpl(this._self, this._then);

  final _HubMatchEvent _self;
  final $Res Function(_HubMatchEvent) _then;

/// Create a copy of HubMatchEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? side = null,Object? minute = null,Object? type = null,Object? playerName = null,Object? extraMinute = freezed,Object? relatedPlayerName = freezed,}) {
  return _then(_HubMatchEvent(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as HubSide,minute: null == minute ? _self.minute : minute // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as HubEventType,playerName: null == playerName ? _self.playerName : playerName // ignore: cast_nullable_to_non_nullable
as String,extraMinute: freezed == extraMinute ? _self.extraMinute : extraMinute // ignore: cast_nullable_to_non_nullable
as int?,relatedPlayerName: freezed == relatedPlayerName ? _self.relatedPlayerName : relatedPlayerName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$HubTeamStat {

 HubStatKey get key; double get home; double get away;
/// Create a copy of HubTeamStat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubTeamStatCopyWith<HubTeamStat> get copyWith => _$HubTeamStatCopyWithImpl<HubTeamStat>(this as HubTeamStat, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubTeamStat&&(identical(other.key, key) || other.key == key)&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away));
}


@override
int get hashCode => Object.hash(runtimeType,key,home,away);

@override
String toString() {
  return 'HubTeamStat(key: $key, home: $home, away: $away)';
}


}

/// @nodoc
abstract mixin class $HubTeamStatCopyWith<$Res>  {
  factory $HubTeamStatCopyWith(HubTeamStat value, $Res Function(HubTeamStat) _then) = _$HubTeamStatCopyWithImpl;
@useResult
$Res call({
 HubStatKey key, double home, double away
});




}
/// @nodoc
class _$HubTeamStatCopyWithImpl<$Res>
    implements $HubTeamStatCopyWith<$Res> {
  _$HubTeamStatCopyWithImpl(this._self, this._then);

  final HubTeamStat _self;
  final $Res Function(HubTeamStat) _then;

/// Create a copy of HubTeamStat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? home = null,Object? away = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as HubStatKey,home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as double,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [HubTeamStat].
extension HubTeamStatPatterns on HubTeamStat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubTeamStat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubTeamStat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubTeamStat value)  $default,){
final _that = this;
switch (_that) {
case _HubTeamStat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubTeamStat value)?  $default,){
final _that = this;
switch (_that) {
case _HubTeamStat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HubStatKey key,  double home,  double away)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubTeamStat() when $default != null:
return $default(_that.key,_that.home,_that.away);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HubStatKey key,  double home,  double away)  $default,) {final _that = this;
switch (_that) {
case _HubTeamStat():
return $default(_that.key,_that.home,_that.away);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HubStatKey key,  double home,  double away)?  $default,) {final _that = this;
switch (_that) {
case _HubTeamStat() when $default != null:
return $default(_that.key,_that.home,_that.away);case _:
  return null;

}
}

}

/// @nodoc


class _HubTeamStat implements HubTeamStat {
  const _HubTeamStat({required this.key, required this.home, required this.away});
  

@override final  HubStatKey key;
@override final  double home;
@override final  double away;

/// Create a copy of HubTeamStat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubTeamStatCopyWith<_HubTeamStat> get copyWith => __$HubTeamStatCopyWithImpl<_HubTeamStat>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubTeamStat&&(identical(other.key, key) || other.key == key)&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away));
}


@override
int get hashCode => Object.hash(runtimeType,key,home,away);

@override
String toString() {
  return 'HubTeamStat(key: $key, home: $home, away: $away)';
}


}

/// @nodoc
abstract mixin class _$HubTeamStatCopyWith<$Res> implements $HubTeamStatCopyWith<$Res> {
  factory _$HubTeamStatCopyWith(_HubTeamStat value, $Res Function(_HubTeamStat) _then) = __$HubTeamStatCopyWithImpl;
@override @useResult
$Res call({
 HubStatKey key, double home, double away
});




}
/// @nodoc
class __$HubTeamStatCopyWithImpl<$Res>
    implements _$HubTeamStatCopyWith<$Res> {
  __$HubTeamStatCopyWithImpl(this._self, this._then);

  final _HubTeamStat _self;
  final $Res Function(_HubTeamStat) _then;

/// Create a copy of HubTeamStat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? home = null,Object? away = null,}) {
  return _then(_HubTeamStat(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as HubStatKey,home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as double,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$HubLineupPlayer {

 String get playerId; String get name; int? get shirtNumber;/// Row on the pitch from the own goal (keeper = 1) and column; null on the bench.
 int? get gridRow; int? get gridColumn;/// The provider's match rating; null before the player has one.
 double? get rating;
/// Create a copy of HubLineupPlayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubLineupPlayerCopyWith<HubLineupPlayer> get copyWith => _$HubLineupPlayerCopyWithImpl<HubLineupPlayer>(this as HubLineupPlayer, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubLineupPlayer&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.shirtNumber, shirtNumber) || other.shirtNumber == shirtNumber)&&(identical(other.gridRow, gridRow) || other.gridRow == gridRow)&&(identical(other.gridColumn, gridColumn) || other.gridColumn == gridColumn)&&(identical(other.rating, rating) || other.rating == rating));
}


@override
int get hashCode => Object.hash(runtimeType,playerId,name,shirtNumber,gridRow,gridColumn,rating);

@override
String toString() {
  return 'HubLineupPlayer(playerId: $playerId, name: $name, shirtNumber: $shirtNumber, gridRow: $gridRow, gridColumn: $gridColumn, rating: $rating)';
}


}

/// @nodoc
abstract mixin class $HubLineupPlayerCopyWith<$Res>  {
  factory $HubLineupPlayerCopyWith(HubLineupPlayer value, $Res Function(HubLineupPlayer) _then) = _$HubLineupPlayerCopyWithImpl;
@useResult
$Res call({
 String playerId, String name, int? shirtNumber, int? gridRow, int? gridColumn, double? rating
});




}
/// @nodoc
class _$HubLineupPlayerCopyWithImpl<$Res>
    implements $HubLineupPlayerCopyWith<$Res> {
  _$HubLineupPlayerCopyWithImpl(this._self, this._then);

  final HubLineupPlayer _self;
  final $Res Function(HubLineupPlayer) _then;

/// Create a copy of HubLineupPlayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playerId = null,Object? name = null,Object? shirtNumber = freezed,Object? gridRow = freezed,Object? gridColumn = freezed,Object? rating = freezed,}) {
  return _then(_self.copyWith(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shirtNumber: freezed == shirtNumber ? _self.shirtNumber : shirtNumber // ignore: cast_nullable_to_non_nullable
as int?,gridRow: freezed == gridRow ? _self.gridRow : gridRow // ignore: cast_nullable_to_non_nullable
as int?,gridColumn: freezed == gridColumn ? _self.gridColumn : gridColumn // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [HubLineupPlayer].
extension HubLineupPlayerPatterns on HubLineupPlayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubLineupPlayer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubLineupPlayer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubLineupPlayer value)  $default,){
final _that = this;
switch (_that) {
case _HubLineupPlayer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubLineupPlayer value)?  $default,){
final _that = this;
switch (_that) {
case _HubLineupPlayer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String playerId,  String name,  int? shirtNumber,  int? gridRow,  int? gridColumn,  double? rating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubLineupPlayer() when $default != null:
return $default(_that.playerId,_that.name,_that.shirtNumber,_that.gridRow,_that.gridColumn,_that.rating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String playerId,  String name,  int? shirtNumber,  int? gridRow,  int? gridColumn,  double? rating)  $default,) {final _that = this;
switch (_that) {
case _HubLineupPlayer():
return $default(_that.playerId,_that.name,_that.shirtNumber,_that.gridRow,_that.gridColumn,_that.rating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String playerId,  String name,  int? shirtNumber,  int? gridRow,  int? gridColumn,  double? rating)?  $default,) {final _that = this;
switch (_that) {
case _HubLineupPlayer() when $default != null:
return $default(_that.playerId,_that.name,_that.shirtNumber,_that.gridRow,_that.gridColumn,_that.rating);case _:
  return null;

}
}

}

/// @nodoc


class _HubLineupPlayer implements HubLineupPlayer {
  const _HubLineupPlayer({required this.playerId, required this.name, this.shirtNumber, this.gridRow, this.gridColumn, this.rating});
  

@override final  String playerId;
@override final  String name;
@override final  int? shirtNumber;
/// Row on the pitch from the own goal (keeper = 1) and column; null on the bench.
@override final  int? gridRow;
@override final  int? gridColumn;
/// The provider's match rating; null before the player has one.
@override final  double? rating;

/// Create a copy of HubLineupPlayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubLineupPlayerCopyWith<_HubLineupPlayer> get copyWith => __$HubLineupPlayerCopyWithImpl<_HubLineupPlayer>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubLineupPlayer&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.shirtNumber, shirtNumber) || other.shirtNumber == shirtNumber)&&(identical(other.gridRow, gridRow) || other.gridRow == gridRow)&&(identical(other.gridColumn, gridColumn) || other.gridColumn == gridColumn)&&(identical(other.rating, rating) || other.rating == rating));
}


@override
int get hashCode => Object.hash(runtimeType,playerId,name,shirtNumber,gridRow,gridColumn,rating);

@override
String toString() {
  return 'HubLineupPlayer(playerId: $playerId, name: $name, shirtNumber: $shirtNumber, gridRow: $gridRow, gridColumn: $gridColumn, rating: $rating)';
}


}

/// @nodoc
abstract mixin class _$HubLineupPlayerCopyWith<$Res> implements $HubLineupPlayerCopyWith<$Res> {
  factory _$HubLineupPlayerCopyWith(_HubLineupPlayer value, $Res Function(_HubLineupPlayer) _then) = __$HubLineupPlayerCopyWithImpl;
@override @useResult
$Res call({
 String playerId, String name, int? shirtNumber, int? gridRow, int? gridColumn, double? rating
});




}
/// @nodoc
class __$HubLineupPlayerCopyWithImpl<$Res>
    implements _$HubLineupPlayerCopyWith<$Res> {
  __$HubLineupPlayerCopyWithImpl(this._self, this._then);

  final _HubLineupPlayer _self;
  final $Res Function(_HubLineupPlayer) _then;

/// Create a copy of HubLineupPlayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playerId = null,Object? name = null,Object? shirtNumber = freezed,Object? gridRow = freezed,Object? gridColumn = freezed,Object? rating = freezed,}) {
  return _then(_HubLineupPlayer(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shirtNumber: freezed == shirtNumber ? _self.shirtNumber : shirtNumber // ignore: cast_nullable_to_non_nullable
as int?,gridRow: freezed == gridRow ? _self.gridRow : gridRow // ignore: cast_nullable_to_non_nullable
as int?,gridColumn: freezed == gridColumn ? _self.gridColumn : gridColumn // ignore: cast_nullable_to_non_nullable
as int?,rating: freezed == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$HubLineup {

 HubSide get side; List<HubLineupPlayer> get starters; List<HubLineupPlayer> get bench; String? get formation;
/// Create a copy of HubLineup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubLineupCopyWith<HubLineup> get copyWith => _$HubLineupCopyWithImpl<HubLineup>(this as HubLineup, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubLineup&&(identical(other.side, side) || other.side == side)&&const DeepCollectionEquality().equals(other.starters, starters)&&const DeepCollectionEquality().equals(other.bench, bench)&&(identical(other.formation, formation) || other.formation == formation));
}


@override
int get hashCode => Object.hash(runtimeType,side,const DeepCollectionEquality().hash(starters),const DeepCollectionEquality().hash(bench),formation);

@override
String toString() {
  return 'HubLineup(side: $side, starters: $starters, bench: $bench, formation: $formation)';
}


}

/// @nodoc
abstract mixin class $HubLineupCopyWith<$Res>  {
  factory $HubLineupCopyWith(HubLineup value, $Res Function(HubLineup) _then) = _$HubLineupCopyWithImpl;
@useResult
$Res call({
 HubSide side, List<HubLineupPlayer> starters, List<HubLineupPlayer> bench, String? formation
});




}
/// @nodoc
class _$HubLineupCopyWithImpl<$Res>
    implements $HubLineupCopyWith<$Res> {
  _$HubLineupCopyWithImpl(this._self, this._then);

  final HubLineup _self;
  final $Res Function(HubLineup) _then;

/// Create a copy of HubLineup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? side = null,Object? starters = null,Object? bench = null,Object? formation = freezed,}) {
  return _then(_self.copyWith(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as HubSide,starters: null == starters ? _self.starters : starters // ignore: cast_nullable_to_non_nullable
as List<HubLineupPlayer>,bench: null == bench ? _self.bench : bench // ignore: cast_nullable_to_non_nullable
as List<HubLineupPlayer>,formation: freezed == formation ? _self.formation : formation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HubLineup].
extension HubLineupPatterns on HubLineup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubLineup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubLineup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubLineup value)  $default,){
final _that = this;
switch (_that) {
case _HubLineup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubLineup value)?  $default,){
final _that = this;
switch (_that) {
case _HubLineup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HubSide side,  List<HubLineupPlayer> starters,  List<HubLineupPlayer> bench,  String? formation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubLineup() when $default != null:
return $default(_that.side,_that.starters,_that.bench,_that.formation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HubSide side,  List<HubLineupPlayer> starters,  List<HubLineupPlayer> bench,  String? formation)  $default,) {final _that = this;
switch (_that) {
case _HubLineup():
return $default(_that.side,_that.starters,_that.bench,_that.formation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HubSide side,  List<HubLineupPlayer> starters,  List<HubLineupPlayer> bench,  String? formation)?  $default,) {final _that = this;
switch (_that) {
case _HubLineup() when $default != null:
return $default(_that.side,_that.starters,_that.bench,_that.formation);case _:
  return null;

}
}

}

/// @nodoc


class _HubLineup implements HubLineup {
  const _HubLineup({required this.side, required final  List<HubLineupPlayer> starters, required final  List<HubLineupPlayer> bench, this.formation}): _starters = starters,_bench = bench;
  

@override final  HubSide side;
 final  List<HubLineupPlayer> _starters;
@override List<HubLineupPlayer> get starters {
  if (_starters is EqualUnmodifiableListView) return _starters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_starters);
}

 final  List<HubLineupPlayer> _bench;
@override List<HubLineupPlayer> get bench {
  if (_bench is EqualUnmodifiableListView) return _bench;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bench);
}

@override final  String? formation;

/// Create a copy of HubLineup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubLineupCopyWith<_HubLineup> get copyWith => __$HubLineupCopyWithImpl<_HubLineup>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubLineup&&(identical(other.side, side) || other.side == side)&&const DeepCollectionEquality().equals(other._starters, _starters)&&const DeepCollectionEquality().equals(other._bench, _bench)&&(identical(other.formation, formation) || other.formation == formation));
}


@override
int get hashCode => Object.hash(runtimeType,side,const DeepCollectionEquality().hash(_starters),const DeepCollectionEquality().hash(_bench),formation);

@override
String toString() {
  return 'HubLineup(side: $side, starters: $starters, bench: $bench, formation: $formation)';
}


}

/// @nodoc
abstract mixin class _$HubLineupCopyWith<$Res> implements $HubLineupCopyWith<$Res> {
  factory _$HubLineupCopyWith(_HubLineup value, $Res Function(_HubLineup) _then) = __$HubLineupCopyWithImpl;
@override @useResult
$Res call({
 HubSide side, List<HubLineupPlayer> starters, List<HubLineupPlayer> bench, String? formation
});




}
/// @nodoc
class __$HubLineupCopyWithImpl<$Res>
    implements _$HubLineupCopyWith<$Res> {
  __$HubLineupCopyWithImpl(this._self, this._then);

  final _HubLineup _self;
  final $Res Function(_HubLineup) _then;

/// Create a copy of HubLineup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? side = null,Object? starters = null,Object? bench = null,Object? formation = freezed,}) {
  return _then(_HubLineup(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as HubSide,starters: null == starters ? _self._starters : starters // ignore: cast_nullable_to_non_nullable
as List<HubLineupPlayer>,bench: null == bench ? _self._bench : bench // ignore: cast_nullable_to_non_nullable
as List<HubLineupPlayer>,formation: freezed == formation ? _self.formation : formation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
