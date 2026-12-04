// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'who_holds_round.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WhoHoldsRound {

 int get roundNo; WhoHoldsPhase get phase; String? get hostParticipantId; DateTime get pickDeadlineAt; DateTime? get chooseDeadlineAt; DateTime? get repickDeadlineAt; DateTime? get nextFlipAt; DateTime? get lockedUntil; DateTime? get endsAt; int get flipMs; int get starAt; int get wrongLockMs; List<String> get seatOrder; Map<String, WhoHoldsSeat> get seats; Map<String, WhoHoldsCard> get cards; WhoHoldsMyCard? get myCard; WhoHoldsPendingConditions? get pendingConditions; WhoHoldsNotice? get lastNotice; WhoHoldsStarMoment? get starMoment; Map<String, WhoHoldsCaughtCard> get recentCaught; WhoHoldsEndSummary? get endSummary; String? get endReason;
/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsRoundCopyWith<WhoHoldsRound> get copyWith => _$WhoHoldsRoundCopyWithImpl<WhoHoldsRound>(this as WhoHoldsRound, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.hostParticipantId, hostParticipantId) || other.hostParticipantId == hostParticipantId)&&(identical(other.pickDeadlineAt, pickDeadlineAt) || other.pickDeadlineAt == pickDeadlineAt)&&(identical(other.chooseDeadlineAt, chooseDeadlineAt) || other.chooseDeadlineAt == chooseDeadlineAt)&&(identical(other.repickDeadlineAt, repickDeadlineAt) || other.repickDeadlineAt == repickDeadlineAt)&&(identical(other.nextFlipAt, nextFlipAt) || other.nextFlipAt == nextFlipAt)&&(identical(other.lockedUntil, lockedUntil) || other.lockedUntil == lockedUntil)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.flipMs, flipMs) || other.flipMs == flipMs)&&(identical(other.starAt, starAt) || other.starAt == starAt)&&(identical(other.wrongLockMs, wrongLockMs) || other.wrongLockMs == wrongLockMs)&&const DeepCollectionEquality().equals(other.seatOrder, seatOrder)&&const DeepCollectionEquality().equals(other.seats, seats)&&const DeepCollectionEquality().equals(other.cards, cards)&&(identical(other.myCard, myCard) || other.myCard == myCard)&&(identical(other.pendingConditions, pendingConditions) || other.pendingConditions == pendingConditions)&&(identical(other.lastNotice, lastNotice) || other.lastNotice == lastNotice)&&(identical(other.starMoment, starMoment) || other.starMoment == starMoment)&&const DeepCollectionEquality().equals(other.recentCaught, recentCaught)&&(identical(other.endSummary, endSummary) || other.endSummary == endSummary)&&(identical(other.endReason, endReason) || other.endReason == endReason));
}


@override
int get hashCode => Object.hashAll([runtimeType,roundNo,phase,hostParticipantId,pickDeadlineAt,chooseDeadlineAt,repickDeadlineAt,nextFlipAt,lockedUntil,endsAt,flipMs,starAt,wrongLockMs,const DeepCollectionEquality().hash(seatOrder),const DeepCollectionEquality().hash(seats),const DeepCollectionEquality().hash(cards),myCard,pendingConditions,lastNotice,starMoment,const DeepCollectionEquality().hash(recentCaught),endSummary,endReason]);

@override
String toString() {
  return 'WhoHoldsRound(roundNo: $roundNo, phase: $phase, hostParticipantId: $hostParticipantId, pickDeadlineAt: $pickDeadlineAt, chooseDeadlineAt: $chooseDeadlineAt, repickDeadlineAt: $repickDeadlineAt, nextFlipAt: $nextFlipAt, lockedUntil: $lockedUntil, endsAt: $endsAt, flipMs: $flipMs, starAt: $starAt, wrongLockMs: $wrongLockMs, seatOrder: $seatOrder, seats: $seats, cards: $cards, myCard: $myCard, pendingConditions: $pendingConditions, lastNotice: $lastNotice, starMoment: $starMoment, recentCaught: $recentCaught, endSummary: $endSummary, endReason: $endReason)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsRoundCopyWith<$Res>  {
  factory $WhoHoldsRoundCopyWith(WhoHoldsRound value, $Res Function(WhoHoldsRound) _then) = _$WhoHoldsRoundCopyWithImpl;
@useResult
$Res call({
 int roundNo, WhoHoldsPhase phase, String? hostParticipantId, DateTime pickDeadlineAt, DateTime? chooseDeadlineAt, DateTime? repickDeadlineAt, DateTime? nextFlipAt, DateTime? lockedUntil, DateTime? endsAt, int flipMs, int starAt, int wrongLockMs, List<String> seatOrder, Map<String, WhoHoldsSeat> seats, Map<String, WhoHoldsCard> cards, WhoHoldsMyCard? myCard, WhoHoldsPendingConditions? pendingConditions, WhoHoldsNotice? lastNotice, WhoHoldsStarMoment? starMoment, Map<String, WhoHoldsCaughtCard> recentCaught, WhoHoldsEndSummary? endSummary, String? endReason
});


$WhoHoldsMyCardCopyWith<$Res>? get myCard;$WhoHoldsPendingConditionsCopyWith<$Res>? get pendingConditions;$WhoHoldsNoticeCopyWith<$Res>? get lastNotice;$WhoHoldsStarMomentCopyWith<$Res>? get starMoment;$WhoHoldsEndSummaryCopyWith<$Res>? get endSummary;

}
/// @nodoc
class _$WhoHoldsRoundCopyWithImpl<$Res>
    implements $WhoHoldsRoundCopyWith<$Res> {
  _$WhoHoldsRoundCopyWithImpl(this._self, this._then);

  final WhoHoldsRound _self;
  final $Res Function(WhoHoldsRound) _then;

/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roundNo = null,Object? phase = null,Object? hostParticipantId = freezed,Object? pickDeadlineAt = null,Object? chooseDeadlineAt = freezed,Object? repickDeadlineAt = freezed,Object? nextFlipAt = freezed,Object? lockedUntil = freezed,Object? endsAt = freezed,Object? flipMs = null,Object? starAt = null,Object? wrongLockMs = null,Object? seatOrder = null,Object? seats = null,Object? cards = null,Object? myCard = freezed,Object? pendingConditions = freezed,Object? lastNotice = freezed,Object? starMoment = freezed,Object? recentCaught = null,Object? endSummary = freezed,Object? endReason = freezed,}) {
  return _then(_self.copyWith(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as WhoHoldsPhase,hostParticipantId: freezed == hostParticipantId ? _self.hostParticipantId : hostParticipantId // ignore: cast_nullable_to_non_nullable
as String?,pickDeadlineAt: null == pickDeadlineAt ? _self.pickDeadlineAt : pickDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime,chooseDeadlineAt: freezed == chooseDeadlineAt ? _self.chooseDeadlineAt : chooseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,repickDeadlineAt: freezed == repickDeadlineAt ? _self.repickDeadlineAt : repickDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextFlipAt: freezed == nextFlipAt ? _self.nextFlipAt : nextFlipAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lockedUntil: freezed == lockedUntil ? _self.lockedUntil : lockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,flipMs: null == flipMs ? _self.flipMs : flipMs // ignore: cast_nullable_to_non_nullable
as int,starAt: null == starAt ? _self.starAt : starAt // ignore: cast_nullable_to_non_nullable
as int,wrongLockMs: null == wrongLockMs ? _self.wrongLockMs : wrongLockMs // ignore: cast_nullable_to_non_nullable
as int,seatOrder: null == seatOrder ? _self.seatOrder : seatOrder // ignore: cast_nullable_to_non_nullable
as List<String>,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as Map<String, WhoHoldsSeat>,cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as Map<String, WhoHoldsCard>,myCard: freezed == myCard ? _self.myCard : myCard // ignore: cast_nullable_to_non_nullable
as WhoHoldsMyCard?,pendingConditions: freezed == pendingConditions ? _self.pendingConditions : pendingConditions // ignore: cast_nullable_to_non_nullable
as WhoHoldsPendingConditions?,lastNotice: freezed == lastNotice ? _self.lastNotice : lastNotice // ignore: cast_nullable_to_non_nullable
as WhoHoldsNotice?,starMoment: freezed == starMoment ? _self.starMoment : starMoment // ignore: cast_nullable_to_non_nullable
as WhoHoldsStarMoment?,recentCaught: null == recentCaught ? _self.recentCaught : recentCaught // ignore: cast_nullable_to_non_nullable
as Map<String, WhoHoldsCaughtCard>,endSummary: freezed == endSummary ? _self.endSummary : endSummary // ignore: cast_nullable_to_non_nullable
as WhoHoldsEndSummary?,endReason: freezed == endReason ? _self.endReason : endReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsMyCardCopyWith<$Res>? get myCard {
    if (_self.myCard == null) {
    return null;
  }

  return $WhoHoldsMyCardCopyWith<$Res>(_self.myCard!, (value) {
    return _then(_self.copyWith(myCard: value));
  });
}/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsPendingConditionsCopyWith<$Res>? get pendingConditions {
    if (_self.pendingConditions == null) {
    return null;
  }

  return $WhoHoldsPendingConditionsCopyWith<$Res>(_self.pendingConditions!, (value) {
    return _then(_self.copyWith(pendingConditions: value));
  });
}/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsNoticeCopyWith<$Res>? get lastNotice {
    if (_self.lastNotice == null) {
    return null;
  }

  return $WhoHoldsNoticeCopyWith<$Res>(_self.lastNotice!, (value) {
    return _then(_self.copyWith(lastNotice: value));
  });
}/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsStarMomentCopyWith<$Res>? get starMoment {
    if (_self.starMoment == null) {
    return null;
  }

  return $WhoHoldsStarMomentCopyWith<$Res>(_self.starMoment!, (value) {
    return _then(_self.copyWith(starMoment: value));
  });
}/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsEndSummaryCopyWith<$Res>? get endSummary {
    if (_self.endSummary == null) {
    return null;
  }

  return $WhoHoldsEndSummaryCopyWith<$Res>(_self.endSummary!, (value) {
    return _then(_self.copyWith(endSummary: value));
  });
}
}


/// Adds pattern-matching-related methods to [WhoHoldsRound].
extension WhoHoldsRoundPatterns on WhoHoldsRound {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsRound value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsRound() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsRound value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsRound():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsRound value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsRound() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roundNo,  WhoHoldsPhase phase,  String? hostParticipantId,  DateTime pickDeadlineAt,  DateTime? chooseDeadlineAt,  DateTime? repickDeadlineAt,  DateTime? nextFlipAt,  DateTime? lockedUntil,  DateTime? endsAt,  int flipMs,  int starAt,  int wrongLockMs,  List<String> seatOrder,  Map<String, WhoHoldsSeat> seats,  Map<String, WhoHoldsCard> cards,  WhoHoldsMyCard? myCard,  WhoHoldsPendingConditions? pendingConditions,  WhoHoldsNotice? lastNotice,  WhoHoldsStarMoment? starMoment,  Map<String, WhoHoldsCaughtCard> recentCaught,  WhoHoldsEndSummary? endSummary,  String? endReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsRound() when $default != null:
return $default(_that.roundNo,_that.phase,_that.hostParticipantId,_that.pickDeadlineAt,_that.chooseDeadlineAt,_that.repickDeadlineAt,_that.nextFlipAt,_that.lockedUntil,_that.endsAt,_that.flipMs,_that.starAt,_that.wrongLockMs,_that.seatOrder,_that.seats,_that.cards,_that.myCard,_that.pendingConditions,_that.lastNotice,_that.starMoment,_that.recentCaught,_that.endSummary,_that.endReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roundNo,  WhoHoldsPhase phase,  String? hostParticipantId,  DateTime pickDeadlineAt,  DateTime? chooseDeadlineAt,  DateTime? repickDeadlineAt,  DateTime? nextFlipAt,  DateTime? lockedUntil,  DateTime? endsAt,  int flipMs,  int starAt,  int wrongLockMs,  List<String> seatOrder,  Map<String, WhoHoldsSeat> seats,  Map<String, WhoHoldsCard> cards,  WhoHoldsMyCard? myCard,  WhoHoldsPendingConditions? pendingConditions,  WhoHoldsNotice? lastNotice,  WhoHoldsStarMoment? starMoment,  Map<String, WhoHoldsCaughtCard> recentCaught,  WhoHoldsEndSummary? endSummary,  String? endReason)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsRound():
return $default(_that.roundNo,_that.phase,_that.hostParticipantId,_that.pickDeadlineAt,_that.chooseDeadlineAt,_that.repickDeadlineAt,_that.nextFlipAt,_that.lockedUntil,_that.endsAt,_that.flipMs,_that.starAt,_that.wrongLockMs,_that.seatOrder,_that.seats,_that.cards,_that.myCard,_that.pendingConditions,_that.lastNotice,_that.starMoment,_that.recentCaught,_that.endSummary,_that.endReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roundNo,  WhoHoldsPhase phase,  String? hostParticipantId,  DateTime pickDeadlineAt,  DateTime? chooseDeadlineAt,  DateTime? repickDeadlineAt,  DateTime? nextFlipAt,  DateTime? lockedUntil,  DateTime? endsAt,  int flipMs,  int starAt,  int wrongLockMs,  List<String> seatOrder,  Map<String, WhoHoldsSeat> seats,  Map<String, WhoHoldsCard> cards,  WhoHoldsMyCard? myCard,  WhoHoldsPendingConditions? pendingConditions,  WhoHoldsNotice? lastNotice,  WhoHoldsStarMoment? starMoment,  Map<String, WhoHoldsCaughtCard> recentCaught,  WhoHoldsEndSummary? endSummary,  String? endReason)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsRound() when $default != null:
return $default(_that.roundNo,_that.phase,_that.hostParticipantId,_that.pickDeadlineAt,_that.chooseDeadlineAt,_that.repickDeadlineAt,_that.nextFlipAt,_that.lockedUntil,_that.endsAt,_that.flipMs,_that.starAt,_that.wrongLockMs,_that.seatOrder,_that.seats,_that.cards,_that.myCard,_that.pendingConditions,_that.lastNotice,_that.starMoment,_that.recentCaught,_that.endSummary,_that.endReason);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsRound extends WhoHoldsRound {
  const _WhoHoldsRound({required this.roundNo, this.phase = WhoHoldsPhase.picking, this.hostParticipantId, required this.pickDeadlineAt, this.chooseDeadlineAt, this.repickDeadlineAt, this.nextFlipAt, this.lockedUntil, this.endsAt, this.flipMs = 5000, this.starAt = 15, this.wrongLockMs = 4000, final  List<String> seatOrder = const <String>[], final  Map<String, WhoHoldsSeat> seats = const <String, WhoHoldsSeat>{}, final  Map<String, WhoHoldsCard> cards = const <String, WhoHoldsCard>{}, this.myCard, this.pendingConditions, this.lastNotice, this.starMoment, final  Map<String, WhoHoldsCaughtCard> recentCaught = const <String, WhoHoldsCaughtCard>{}, this.endSummary, this.endReason}): _seatOrder = seatOrder,_seats = seats,_cards = cards,_recentCaught = recentCaught,super._();
  

@override final  int roundNo;
@override@JsonKey() final  WhoHoldsPhase phase;
@override final  String? hostParticipantId;
@override final  DateTime pickDeadlineAt;
@override final  DateTime? chooseDeadlineAt;
@override final  DateTime? repickDeadlineAt;
@override final  DateTime? nextFlipAt;
@override final  DateTime? lockedUntil;
@override final  DateTime? endsAt;
@override@JsonKey() final  int flipMs;
@override@JsonKey() final  int starAt;
@override@JsonKey() final  int wrongLockMs;
 final  List<String> _seatOrder;
@override@JsonKey() List<String> get seatOrder {
  if (_seatOrder is EqualUnmodifiableListView) return _seatOrder;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seatOrder);
}

 final  Map<String, WhoHoldsSeat> _seats;
@override@JsonKey() Map<String, WhoHoldsSeat> get seats {
  if (_seats is EqualUnmodifiableMapView) return _seats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_seats);
}

 final  Map<String, WhoHoldsCard> _cards;
@override@JsonKey() Map<String, WhoHoldsCard> get cards {
  if (_cards is EqualUnmodifiableMapView) return _cards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_cards);
}

@override final  WhoHoldsMyCard? myCard;
@override final  WhoHoldsPendingConditions? pendingConditions;
@override final  WhoHoldsNotice? lastNotice;
@override final  WhoHoldsStarMoment? starMoment;
 final  Map<String, WhoHoldsCaughtCard> _recentCaught;
@override@JsonKey() Map<String, WhoHoldsCaughtCard> get recentCaught {
  if (_recentCaught is EqualUnmodifiableMapView) return _recentCaught;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_recentCaught);
}

@override final  WhoHoldsEndSummary? endSummary;
@override final  String? endReason;

/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsRoundCopyWith<_WhoHoldsRound> get copyWith => __$WhoHoldsRoundCopyWithImpl<_WhoHoldsRound>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.hostParticipantId, hostParticipantId) || other.hostParticipantId == hostParticipantId)&&(identical(other.pickDeadlineAt, pickDeadlineAt) || other.pickDeadlineAt == pickDeadlineAt)&&(identical(other.chooseDeadlineAt, chooseDeadlineAt) || other.chooseDeadlineAt == chooseDeadlineAt)&&(identical(other.repickDeadlineAt, repickDeadlineAt) || other.repickDeadlineAt == repickDeadlineAt)&&(identical(other.nextFlipAt, nextFlipAt) || other.nextFlipAt == nextFlipAt)&&(identical(other.lockedUntil, lockedUntil) || other.lockedUntil == lockedUntil)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.flipMs, flipMs) || other.flipMs == flipMs)&&(identical(other.starAt, starAt) || other.starAt == starAt)&&(identical(other.wrongLockMs, wrongLockMs) || other.wrongLockMs == wrongLockMs)&&const DeepCollectionEquality().equals(other._seatOrder, _seatOrder)&&const DeepCollectionEquality().equals(other._seats, _seats)&&const DeepCollectionEquality().equals(other._cards, _cards)&&(identical(other.myCard, myCard) || other.myCard == myCard)&&(identical(other.pendingConditions, pendingConditions) || other.pendingConditions == pendingConditions)&&(identical(other.lastNotice, lastNotice) || other.lastNotice == lastNotice)&&(identical(other.starMoment, starMoment) || other.starMoment == starMoment)&&const DeepCollectionEquality().equals(other._recentCaught, _recentCaught)&&(identical(other.endSummary, endSummary) || other.endSummary == endSummary)&&(identical(other.endReason, endReason) || other.endReason == endReason));
}


@override
int get hashCode => Object.hashAll([runtimeType,roundNo,phase,hostParticipantId,pickDeadlineAt,chooseDeadlineAt,repickDeadlineAt,nextFlipAt,lockedUntil,endsAt,flipMs,starAt,wrongLockMs,const DeepCollectionEquality().hash(_seatOrder),const DeepCollectionEquality().hash(_seats),const DeepCollectionEquality().hash(_cards),myCard,pendingConditions,lastNotice,starMoment,const DeepCollectionEquality().hash(_recentCaught),endSummary,endReason]);

@override
String toString() {
  return 'WhoHoldsRound(roundNo: $roundNo, phase: $phase, hostParticipantId: $hostParticipantId, pickDeadlineAt: $pickDeadlineAt, chooseDeadlineAt: $chooseDeadlineAt, repickDeadlineAt: $repickDeadlineAt, nextFlipAt: $nextFlipAt, lockedUntil: $lockedUntil, endsAt: $endsAt, flipMs: $flipMs, starAt: $starAt, wrongLockMs: $wrongLockMs, seatOrder: $seatOrder, seats: $seats, cards: $cards, myCard: $myCard, pendingConditions: $pendingConditions, lastNotice: $lastNotice, starMoment: $starMoment, recentCaught: $recentCaught, endSummary: $endSummary, endReason: $endReason)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsRoundCopyWith<$Res> implements $WhoHoldsRoundCopyWith<$Res> {
  factory _$WhoHoldsRoundCopyWith(_WhoHoldsRound value, $Res Function(_WhoHoldsRound) _then) = __$WhoHoldsRoundCopyWithImpl;
@override @useResult
$Res call({
 int roundNo, WhoHoldsPhase phase, String? hostParticipantId, DateTime pickDeadlineAt, DateTime? chooseDeadlineAt, DateTime? repickDeadlineAt, DateTime? nextFlipAt, DateTime? lockedUntil, DateTime? endsAt, int flipMs, int starAt, int wrongLockMs, List<String> seatOrder, Map<String, WhoHoldsSeat> seats, Map<String, WhoHoldsCard> cards, WhoHoldsMyCard? myCard, WhoHoldsPendingConditions? pendingConditions, WhoHoldsNotice? lastNotice, WhoHoldsStarMoment? starMoment, Map<String, WhoHoldsCaughtCard> recentCaught, WhoHoldsEndSummary? endSummary, String? endReason
});


@override $WhoHoldsMyCardCopyWith<$Res>? get myCard;@override $WhoHoldsPendingConditionsCopyWith<$Res>? get pendingConditions;@override $WhoHoldsNoticeCopyWith<$Res>? get lastNotice;@override $WhoHoldsStarMomentCopyWith<$Res>? get starMoment;@override $WhoHoldsEndSummaryCopyWith<$Res>? get endSummary;

}
/// @nodoc
class __$WhoHoldsRoundCopyWithImpl<$Res>
    implements _$WhoHoldsRoundCopyWith<$Res> {
  __$WhoHoldsRoundCopyWithImpl(this._self, this._then);

  final _WhoHoldsRound _self;
  final $Res Function(_WhoHoldsRound) _then;

/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roundNo = null,Object? phase = null,Object? hostParticipantId = freezed,Object? pickDeadlineAt = null,Object? chooseDeadlineAt = freezed,Object? repickDeadlineAt = freezed,Object? nextFlipAt = freezed,Object? lockedUntil = freezed,Object? endsAt = freezed,Object? flipMs = null,Object? starAt = null,Object? wrongLockMs = null,Object? seatOrder = null,Object? seats = null,Object? cards = null,Object? myCard = freezed,Object? pendingConditions = freezed,Object? lastNotice = freezed,Object? starMoment = freezed,Object? recentCaught = null,Object? endSummary = freezed,Object? endReason = freezed,}) {
  return _then(_WhoHoldsRound(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as WhoHoldsPhase,hostParticipantId: freezed == hostParticipantId ? _self.hostParticipantId : hostParticipantId // ignore: cast_nullable_to_non_nullable
as String?,pickDeadlineAt: null == pickDeadlineAt ? _self.pickDeadlineAt : pickDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime,chooseDeadlineAt: freezed == chooseDeadlineAt ? _self.chooseDeadlineAt : chooseDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,repickDeadlineAt: freezed == repickDeadlineAt ? _self.repickDeadlineAt : repickDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextFlipAt: freezed == nextFlipAt ? _self.nextFlipAt : nextFlipAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lockedUntil: freezed == lockedUntil ? _self.lockedUntil : lockedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,flipMs: null == flipMs ? _self.flipMs : flipMs // ignore: cast_nullable_to_non_nullable
as int,starAt: null == starAt ? _self.starAt : starAt // ignore: cast_nullable_to_non_nullable
as int,wrongLockMs: null == wrongLockMs ? _self.wrongLockMs : wrongLockMs // ignore: cast_nullable_to_non_nullable
as int,seatOrder: null == seatOrder ? _self._seatOrder : seatOrder // ignore: cast_nullable_to_non_nullable
as List<String>,seats: null == seats ? _self._seats : seats // ignore: cast_nullable_to_non_nullable
as Map<String, WhoHoldsSeat>,cards: null == cards ? _self._cards : cards // ignore: cast_nullable_to_non_nullable
as Map<String, WhoHoldsCard>,myCard: freezed == myCard ? _self.myCard : myCard // ignore: cast_nullable_to_non_nullable
as WhoHoldsMyCard?,pendingConditions: freezed == pendingConditions ? _self.pendingConditions : pendingConditions // ignore: cast_nullable_to_non_nullable
as WhoHoldsPendingConditions?,lastNotice: freezed == lastNotice ? _self.lastNotice : lastNotice // ignore: cast_nullable_to_non_nullable
as WhoHoldsNotice?,starMoment: freezed == starMoment ? _self.starMoment : starMoment // ignore: cast_nullable_to_non_nullable
as WhoHoldsStarMoment?,recentCaught: null == recentCaught ? _self._recentCaught : recentCaught // ignore: cast_nullable_to_non_nullable
as Map<String, WhoHoldsCaughtCard>,endSummary: freezed == endSummary ? _self.endSummary : endSummary // ignore: cast_nullable_to_non_nullable
as WhoHoldsEndSummary?,endReason: freezed == endReason ? _self.endReason : endReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsMyCardCopyWith<$Res>? get myCard {
    if (_self.myCard == null) {
    return null;
  }

  return $WhoHoldsMyCardCopyWith<$Res>(_self.myCard!, (value) {
    return _then(_self.copyWith(myCard: value));
  });
}/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsPendingConditionsCopyWith<$Res>? get pendingConditions {
    if (_self.pendingConditions == null) {
    return null;
  }

  return $WhoHoldsPendingConditionsCopyWith<$Res>(_self.pendingConditions!, (value) {
    return _then(_self.copyWith(pendingConditions: value));
  });
}/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsNoticeCopyWith<$Res>? get lastNotice {
    if (_self.lastNotice == null) {
    return null;
  }

  return $WhoHoldsNoticeCopyWith<$Res>(_self.lastNotice!, (value) {
    return _then(_self.copyWith(lastNotice: value));
  });
}/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsStarMomentCopyWith<$Res>? get starMoment {
    if (_self.starMoment == null) {
    return null;
  }

  return $WhoHoldsStarMomentCopyWith<$Res>(_self.starMoment!, (value) {
    return _then(_self.copyWith(starMoment: value));
  });
}/// Create a copy of WhoHoldsRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsEndSummaryCopyWith<$Res>? get endSummary {
    if (_self.endSummary == null) {
    return null;
  }

  return $WhoHoldsEndSummaryCopyWith<$Res>(_self.endSummary!, (value) {
    return _then(_self.copyWith(endSummary: value));
  });
}
}

// dart format on
