// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hub_motm_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HubMotmPlayer {

 String get playerId; String get name; HubSide get side; double get rating;
/// Create a copy of HubMotmPlayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMotmPlayerCopyWith<HubMotmPlayer> get copyWith => _$HubMotmPlayerCopyWithImpl<HubMotmPlayer>(this as HubMotmPlayer, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMotmPlayer&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.side, side) || other.side == side)&&(identical(other.rating, rating) || other.rating == rating));
}


@override
int get hashCode => Object.hash(runtimeType,playerId,name,side,rating);

@override
String toString() {
  return 'HubMotmPlayer(playerId: $playerId, name: $name, side: $side, rating: $rating)';
}


}

/// @nodoc
abstract mixin class $HubMotmPlayerCopyWith<$Res>  {
  factory $HubMotmPlayerCopyWith(HubMotmPlayer value, $Res Function(HubMotmPlayer) _then) = _$HubMotmPlayerCopyWithImpl;
@useResult
$Res call({
 String playerId, String name, HubSide side, double rating
});




}
/// @nodoc
class _$HubMotmPlayerCopyWithImpl<$Res>
    implements $HubMotmPlayerCopyWith<$Res> {
  _$HubMotmPlayerCopyWithImpl(this._self, this._then);

  final HubMotmPlayer _self;
  final $Res Function(HubMotmPlayer) _then;

/// Create a copy of HubMotmPlayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playerId = null,Object? name = null,Object? side = null,Object? rating = null,}) {
  return _then(_self.copyWith(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as HubSide,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [HubMotmPlayer].
extension HubMotmPlayerPatterns on HubMotmPlayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubMotmPlayer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubMotmPlayer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubMotmPlayer value)  $default,){
final _that = this;
switch (_that) {
case _HubMotmPlayer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubMotmPlayer value)?  $default,){
final _that = this;
switch (_that) {
case _HubMotmPlayer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String playerId,  String name,  HubSide side,  double rating)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMotmPlayer() when $default != null:
return $default(_that.playerId,_that.name,_that.side,_that.rating);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String playerId,  String name,  HubSide side,  double rating)  $default,) {final _that = this;
switch (_that) {
case _HubMotmPlayer():
return $default(_that.playerId,_that.name,_that.side,_that.rating);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String playerId,  String name,  HubSide side,  double rating)?  $default,) {final _that = this;
switch (_that) {
case _HubMotmPlayer() when $default != null:
return $default(_that.playerId,_that.name,_that.side,_that.rating);case _:
  return null;

}
}

}

/// @nodoc


class _HubMotmPlayer implements HubMotmPlayer {
  const _HubMotmPlayer({required this.playerId, required this.name, required this.side, required this.rating});
  

@override final  String playerId;
@override final  String name;
@override final  HubSide side;
@override final  double rating;

/// Create a copy of HubMotmPlayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMotmPlayerCopyWith<_HubMotmPlayer> get copyWith => __$HubMotmPlayerCopyWithImpl<_HubMotmPlayer>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMotmPlayer&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.side, side) || other.side == side)&&(identical(other.rating, rating) || other.rating == rating));
}


@override
int get hashCode => Object.hash(runtimeType,playerId,name,side,rating);

@override
String toString() {
  return 'HubMotmPlayer(playerId: $playerId, name: $name, side: $side, rating: $rating)';
}


}

/// @nodoc
abstract mixin class _$HubMotmPlayerCopyWith<$Res> implements $HubMotmPlayerCopyWith<$Res> {
  factory _$HubMotmPlayerCopyWith(_HubMotmPlayer value, $Res Function(_HubMotmPlayer) _then) = __$HubMotmPlayerCopyWithImpl;
@override @useResult
$Res call({
 String playerId, String name, HubSide side, double rating
});




}
/// @nodoc
class __$HubMotmPlayerCopyWithImpl<$Res>
    implements _$HubMotmPlayerCopyWith<$Res> {
  __$HubMotmPlayerCopyWithImpl(this._self, this._then);

  final _HubMotmPlayer _self;
  final $Res Function(_HubMotmPlayer) _then;

/// Create a copy of HubMotmPlayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playerId = null,Object? name = null,Object? side = null,Object? rating = null,}) {
  return _then(_HubMotmPlayer(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as HubSide,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$HubMotmStanding {

 HubMotmStatus get status;/// The top three by rating while [status] is locked.
 List<HubMotmPlayer> get leaders;/// Everyone with the top rating when [status] is decided.
 List<HubMotmPlayer> get winners;
/// Create a copy of HubMotmStanding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMotmStandingCopyWith<HubMotmStanding> get copyWith => _$HubMotmStandingCopyWithImpl<HubMotmStanding>(this as HubMotmStanding, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMotmStanding&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.leaders, leaders)&&const DeepCollectionEquality().equals(other.winners, winners));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(leaders),const DeepCollectionEquality().hash(winners));

@override
String toString() {
  return 'HubMotmStanding(status: $status, leaders: $leaders, winners: $winners)';
}


}

/// @nodoc
abstract mixin class $HubMotmStandingCopyWith<$Res>  {
  factory $HubMotmStandingCopyWith(HubMotmStanding value, $Res Function(HubMotmStanding) _then) = _$HubMotmStandingCopyWithImpl;
@useResult
$Res call({
 HubMotmStatus status, List<HubMotmPlayer> leaders, List<HubMotmPlayer> winners
});




}
/// @nodoc
class _$HubMotmStandingCopyWithImpl<$Res>
    implements $HubMotmStandingCopyWith<$Res> {
  _$HubMotmStandingCopyWithImpl(this._self, this._then);

  final HubMotmStanding _self;
  final $Res Function(HubMotmStanding) _then;

/// Create a copy of HubMotmStanding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? leaders = null,Object? winners = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HubMotmStatus,leaders: null == leaders ? _self.leaders : leaders // ignore: cast_nullable_to_non_nullable
as List<HubMotmPlayer>,winners: null == winners ? _self.winners : winners // ignore: cast_nullable_to_non_nullable
as List<HubMotmPlayer>,
  ));
}

}


/// Adds pattern-matching-related methods to [HubMotmStanding].
extension HubMotmStandingPatterns on HubMotmStanding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubMotmStanding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubMotmStanding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubMotmStanding value)  $default,){
final _that = this;
switch (_that) {
case _HubMotmStanding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubMotmStanding value)?  $default,){
final _that = this;
switch (_that) {
case _HubMotmStanding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HubMotmStatus status,  List<HubMotmPlayer> leaders,  List<HubMotmPlayer> winners)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMotmStanding() when $default != null:
return $default(_that.status,_that.leaders,_that.winners);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HubMotmStatus status,  List<HubMotmPlayer> leaders,  List<HubMotmPlayer> winners)  $default,) {final _that = this;
switch (_that) {
case _HubMotmStanding():
return $default(_that.status,_that.leaders,_that.winners);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HubMotmStatus status,  List<HubMotmPlayer> leaders,  List<HubMotmPlayer> winners)?  $default,) {final _that = this;
switch (_that) {
case _HubMotmStanding() when $default != null:
return $default(_that.status,_that.leaders,_that.winners);case _:
  return null;

}
}

}

/// @nodoc


class _HubMotmStanding implements HubMotmStanding {
  const _HubMotmStanding({required this.status, final  List<HubMotmPlayer> leaders = const <HubMotmPlayer>[], final  List<HubMotmPlayer> winners = const <HubMotmPlayer>[]}): _leaders = leaders,_winners = winners;
  

@override final  HubMotmStatus status;
/// The top three by rating while [status] is locked.
 final  List<HubMotmPlayer> _leaders;
/// The top three by rating while [status] is locked.
@override@JsonKey() List<HubMotmPlayer> get leaders {
  if (_leaders is EqualUnmodifiableListView) return _leaders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_leaders);
}

/// Everyone with the top rating when [status] is decided.
 final  List<HubMotmPlayer> _winners;
/// Everyone with the top rating when [status] is decided.
@override@JsonKey() List<HubMotmPlayer> get winners {
  if (_winners is EqualUnmodifiableListView) return _winners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_winners);
}


/// Create a copy of HubMotmStanding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMotmStandingCopyWith<_HubMotmStanding> get copyWith => __$HubMotmStandingCopyWithImpl<_HubMotmStanding>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMotmStanding&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._leaders, _leaders)&&const DeepCollectionEquality().equals(other._winners, _winners));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_leaders),const DeepCollectionEquality().hash(_winners));

@override
String toString() {
  return 'HubMotmStanding(status: $status, leaders: $leaders, winners: $winners)';
}


}

/// @nodoc
abstract mixin class _$HubMotmStandingCopyWith<$Res> implements $HubMotmStandingCopyWith<$Res> {
  factory _$HubMotmStandingCopyWith(_HubMotmStanding value, $Res Function(_HubMotmStanding) _then) = __$HubMotmStandingCopyWithImpl;
@override @useResult
$Res call({
 HubMotmStatus status, List<HubMotmPlayer> leaders, List<HubMotmPlayer> winners
});




}
/// @nodoc
class __$HubMotmStandingCopyWithImpl<$Res>
    implements _$HubMotmStandingCopyWith<$Res> {
  __$HubMotmStandingCopyWithImpl(this._self, this._then);

  final _HubMotmStanding _self;
  final $Res Function(_HubMotmStanding) _then;

/// Create a copy of HubMotmStanding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? leaders = null,Object? winners = null,}) {
  return _then(_HubMotmStanding(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HubMotmStatus,leaders: null == leaders ? _self._leaders : leaders // ignore: cast_nullable_to_non_nullable
as List<HubMotmPlayer>,winners: null == winners ? _self._winners : winners // ignore: cast_nullable_to_non_nullable
as List<HubMotmPlayer>,
  ));
}


}

// dart format on
