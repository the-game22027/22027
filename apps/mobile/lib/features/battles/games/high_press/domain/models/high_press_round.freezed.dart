// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'high_press_round.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HighPressProof {

 PressProofKind get kind; String get callerId; String get proverId;
/// Create a copy of HighPressProof
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HighPressProofCopyWith<HighPressProof> get copyWith => _$HighPressProofCopyWithImpl<HighPressProof>(this as HighPressProof, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HighPressProof&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.callerId, callerId) || other.callerId == callerId)&&(identical(other.proverId, proverId) || other.proverId == proverId));
}


@override
int get hashCode => Object.hash(runtimeType,kind,callerId,proverId);

@override
String toString() {
  return 'HighPressProof(kind: $kind, callerId: $callerId, proverId: $proverId)';
}


}

/// @nodoc
abstract mixin class $HighPressProofCopyWith<$Res>  {
  factory $HighPressProofCopyWith(HighPressProof value, $Res Function(HighPressProof) _then) = _$HighPressProofCopyWithImpl;
@useResult
$Res call({
 PressProofKind kind, String callerId, String proverId
});




}
/// @nodoc
class _$HighPressProofCopyWithImpl<$Res>
    implements $HighPressProofCopyWith<$Res> {
  _$HighPressProofCopyWithImpl(this._self, this._then);

  final HighPressProof _self;
  final $Res Function(HighPressProof) _then;

/// Create a copy of HighPressProof
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? callerId = null,Object? proverId = null,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PressProofKind,callerId: null == callerId ? _self.callerId : callerId // ignore: cast_nullable_to_non_nullable
as String,proverId: null == proverId ? _self.proverId : proverId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HighPressProof].
extension HighPressProofPatterns on HighPressProof {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HighPressProof value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HighPressProof() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HighPressProof value)  $default,){
final _that = this;
switch (_that) {
case _HighPressProof():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HighPressProof value)?  $default,){
final _that = this;
switch (_that) {
case _HighPressProof() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PressProofKind kind,  String callerId,  String proverId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HighPressProof() when $default != null:
return $default(_that.kind,_that.callerId,_that.proverId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PressProofKind kind,  String callerId,  String proverId)  $default,) {final _that = this;
switch (_that) {
case _HighPressProof():
return $default(_that.kind,_that.callerId,_that.proverId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PressProofKind kind,  String callerId,  String proverId)?  $default,) {final _that = this;
switch (_that) {
case _HighPressProof() when $default != null:
return $default(_that.kind,_that.callerId,_that.proverId);case _:
  return null;

}
}

}

/// @nodoc


class _HighPressProof implements HighPressProof {
  const _HighPressProof({required this.kind, required this.callerId, required this.proverId});
  

@override final  PressProofKind kind;
@override final  String callerId;
@override final  String proverId;

/// Create a copy of HighPressProof
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HighPressProofCopyWith<_HighPressProof> get copyWith => __$HighPressProofCopyWithImpl<_HighPressProof>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HighPressProof&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.callerId, callerId) || other.callerId == callerId)&&(identical(other.proverId, proverId) || other.proverId == proverId));
}


@override
int get hashCode => Object.hash(runtimeType,kind,callerId,proverId);

@override
String toString() {
  return 'HighPressProof(kind: $kind, callerId: $callerId, proverId: $proverId)';
}


}

/// @nodoc
abstract mixin class _$HighPressProofCopyWith<$Res> implements $HighPressProofCopyWith<$Res> {
  factory _$HighPressProofCopyWith(_HighPressProof value, $Res Function(_HighPressProof) _then) = __$HighPressProofCopyWithImpl;
@override @useResult
$Res call({
 PressProofKind kind, String callerId, String proverId
});




}
/// @nodoc
class __$HighPressProofCopyWithImpl<$Res>
    implements _$HighPressProofCopyWith<$Res> {
  __$HighPressProofCopyWithImpl(this._self, this._then);

  final _HighPressProof _self;
  final $Res Function(_HighPressProof) _then;

/// Create a copy of HighPressProof
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? callerId = null,Object? proverId = null,}) {
  return _then(_HighPressProof(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PressProofKind,callerId: null == callerId ? _self.callerId : callerId // ignore: cast_nullable_to_non_nullable
as String,proverId: null == proverId ? _self.proverId : proverId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$HighPressRound {

 int get roundNo; PressCard get base;/// `pots[depth - 1]` is the pot at that depth.
 List<int> get pots;/// Null in a snapshot taken before the round started.
 int? get maxDepth;/// Not in a snapshot; [canClaim] says whether a claim is allowed now.
 int? get claimMinDepth;/// The base card first.
 List<StackedPressCard> get stack; int get pot; HighPressPhase get phase; String? get turnParticipantId; DateTime? get turnDeadlineAt;/// The cards dealt to you for this turn; empty when it is not your turn.
 List<PressCard> get yourCards; bool get canStack; bool get canChallenge; bool get canClaim; Map<String, int> get claimsLeft;/// Names said in earlier proofs of this battle; they no longer prove anything.
 List<EntityRef> get burned; HighPressProof? get proof; DateTime? get proveDeadlineAt;
/// Create a copy of HighPressRound
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HighPressRoundCopyWith<HighPressRound> get copyWith => _$HighPressRoundCopyWithImpl<HighPressRound>(this as HighPressRound, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HighPressRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.base, base) || other.base == base)&&const DeepCollectionEquality().equals(other.pots, pots)&&(identical(other.maxDepth, maxDepth) || other.maxDepth == maxDepth)&&(identical(other.claimMinDepth, claimMinDepth) || other.claimMinDepth == claimMinDepth)&&const DeepCollectionEquality().equals(other.stack, stack)&&(identical(other.pot, pot) || other.pot == pot)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.turnParticipantId, turnParticipantId) || other.turnParticipantId == turnParticipantId)&&(identical(other.turnDeadlineAt, turnDeadlineAt) || other.turnDeadlineAt == turnDeadlineAt)&&const DeepCollectionEquality().equals(other.yourCards, yourCards)&&(identical(other.canStack, canStack) || other.canStack == canStack)&&(identical(other.canChallenge, canChallenge) || other.canChallenge == canChallenge)&&(identical(other.canClaim, canClaim) || other.canClaim == canClaim)&&const DeepCollectionEquality().equals(other.claimsLeft, claimsLeft)&&const DeepCollectionEquality().equals(other.burned, burned)&&(identical(other.proof, proof) || other.proof == proof)&&(identical(other.proveDeadlineAt, proveDeadlineAt) || other.proveDeadlineAt == proveDeadlineAt));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,base,const DeepCollectionEquality().hash(pots),maxDepth,claimMinDepth,const DeepCollectionEquality().hash(stack),pot,phase,turnParticipantId,turnDeadlineAt,const DeepCollectionEquality().hash(yourCards),canStack,canChallenge,canClaim,const DeepCollectionEquality().hash(claimsLeft),const DeepCollectionEquality().hash(burned),proof,proveDeadlineAt);

@override
String toString() {
  return 'HighPressRound(roundNo: $roundNo, base: $base, pots: $pots, maxDepth: $maxDepth, claimMinDepth: $claimMinDepth, stack: $stack, pot: $pot, phase: $phase, turnParticipantId: $turnParticipantId, turnDeadlineAt: $turnDeadlineAt, yourCards: $yourCards, canStack: $canStack, canChallenge: $canChallenge, canClaim: $canClaim, claimsLeft: $claimsLeft, burned: $burned, proof: $proof, proveDeadlineAt: $proveDeadlineAt)';
}


}

/// @nodoc
abstract mixin class $HighPressRoundCopyWith<$Res>  {
  factory $HighPressRoundCopyWith(HighPressRound value, $Res Function(HighPressRound) _then) = _$HighPressRoundCopyWithImpl;
@useResult
$Res call({
 int roundNo, PressCard base, List<int> pots, int? maxDepth, int? claimMinDepth, List<StackedPressCard> stack, int pot, HighPressPhase phase, String? turnParticipantId, DateTime? turnDeadlineAt, List<PressCard> yourCards, bool canStack, bool canChallenge, bool canClaim, Map<String, int> claimsLeft, List<EntityRef> burned, HighPressProof? proof, DateTime? proveDeadlineAt
});


$PressCardCopyWith<$Res> get base;$HighPressProofCopyWith<$Res>? get proof;

}
/// @nodoc
class _$HighPressRoundCopyWithImpl<$Res>
    implements $HighPressRoundCopyWith<$Res> {
  _$HighPressRoundCopyWithImpl(this._self, this._then);

  final HighPressRound _self;
  final $Res Function(HighPressRound) _then;

/// Create a copy of HighPressRound
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roundNo = null,Object? base = null,Object? pots = null,Object? maxDepth = freezed,Object? claimMinDepth = freezed,Object? stack = null,Object? pot = null,Object? phase = null,Object? turnParticipantId = freezed,Object? turnDeadlineAt = freezed,Object? yourCards = null,Object? canStack = null,Object? canChallenge = null,Object? canClaim = null,Object? claimsLeft = null,Object? burned = null,Object? proof = freezed,Object? proveDeadlineAt = freezed,}) {
  return _then(_self.copyWith(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as PressCard,pots: null == pots ? _self.pots : pots // ignore: cast_nullable_to_non_nullable
as List<int>,maxDepth: freezed == maxDepth ? _self.maxDepth : maxDepth // ignore: cast_nullable_to_non_nullable
as int?,claimMinDepth: freezed == claimMinDepth ? _self.claimMinDepth : claimMinDepth // ignore: cast_nullable_to_non_nullable
as int?,stack: null == stack ? _self.stack : stack // ignore: cast_nullable_to_non_nullable
as List<StackedPressCard>,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as HighPressPhase,turnParticipantId: freezed == turnParticipantId ? _self.turnParticipantId : turnParticipantId // ignore: cast_nullable_to_non_nullable
as String?,turnDeadlineAt: freezed == turnDeadlineAt ? _self.turnDeadlineAt : turnDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,yourCards: null == yourCards ? _self.yourCards : yourCards // ignore: cast_nullable_to_non_nullable
as List<PressCard>,canStack: null == canStack ? _self.canStack : canStack // ignore: cast_nullable_to_non_nullable
as bool,canChallenge: null == canChallenge ? _self.canChallenge : canChallenge // ignore: cast_nullable_to_non_nullable
as bool,canClaim: null == canClaim ? _self.canClaim : canClaim // ignore: cast_nullable_to_non_nullable
as bool,claimsLeft: null == claimsLeft ? _self.claimsLeft : claimsLeft // ignore: cast_nullable_to_non_nullable
as Map<String, int>,burned: null == burned ? _self.burned : burned // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,proof: freezed == proof ? _self.proof : proof // ignore: cast_nullable_to_non_nullable
as HighPressProof?,proveDeadlineAt: freezed == proveDeadlineAt ? _self.proveDeadlineAt : proveDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of HighPressRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PressCardCopyWith<$Res> get base {
  
  return $PressCardCopyWith<$Res>(_self.base, (value) {
    return _then(_self.copyWith(base: value));
  });
}/// Create a copy of HighPressRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HighPressProofCopyWith<$Res>? get proof {
    if (_self.proof == null) {
    return null;
  }

  return $HighPressProofCopyWith<$Res>(_self.proof!, (value) {
    return _then(_self.copyWith(proof: value));
  });
}
}


/// Adds pattern-matching-related methods to [HighPressRound].
extension HighPressRoundPatterns on HighPressRound {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HighPressRound value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HighPressRound() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HighPressRound value)  $default,){
final _that = this;
switch (_that) {
case _HighPressRound():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HighPressRound value)?  $default,){
final _that = this;
switch (_that) {
case _HighPressRound() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roundNo,  PressCard base,  List<int> pots,  int? maxDepth,  int? claimMinDepth,  List<StackedPressCard> stack,  int pot,  HighPressPhase phase,  String? turnParticipantId,  DateTime? turnDeadlineAt,  List<PressCard> yourCards,  bool canStack,  bool canChallenge,  bool canClaim,  Map<String, int> claimsLeft,  List<EntityRef> burned,  HighPressProof? proof,  DateTime? proveDeadlineAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HighPressRound() when $default != null:
return $default(_that.roundNo,_that.base,_that.pots,_that.maxDepth,_that.claimMinDepth,_that.stack,_that.pot,_that.phase,_that.turnParticipantId,_that.turnDeadlineAt,_that.yourCards,_that.canStack,_that.canChallenge,_that.canClaim,_that.claimsLeft,_that.burned,_that.proof,_that.proveDeadlineAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roundNo,  PressCard base,  List<int> pots,  int? maxDepth,  int? claimMinDepth,  List<StackedPressCard> stack,  int pot,  HighPressPhase phase,  String? turnParticipantId,  DateTime? turnDeadlineAt,  List<PressCard> yourCards,  bool canStack,  bool canChallenge,  bool canClaim,  Map<String, int> claimsLeft,  List<EntityRef> burned,  HighPressProof? proof,  DateTime? proveDeadlineAt)  $default,) {final _that = this;
switch (_that) {
case _HighPressRound():
return $default(_that.roundNo,_that.base,_that.pots,_that.maxDepth,_that.claimMinDepth,_that.stack,_that.pot,_that.phase,_that.turnParticipantId,_that.turnDeadlineAt,_that.yourCards,_that.canStack,_that.canChallenge,_that.canClaim,_that.claimsLeft,_that.burned,_that.proof,_that.proveDeadlineAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roundNo,  PressCard base,  List<int> pots,  int? maxDepth,  int? claimMinDepth,  List<StackedPressCard> stack,  int pot,  HighPressPhase phase,  String? turnParticipantId,  DateTime? turnDeadlineAt,  List<PressCard> yourCards,  bool canStack,  bool canChallenge,  bool canClaim,  Map<String, int> claimsLeft,  List<EntityRef> burned,  HighPressProof? proof,  DateTime? proveDeadlineAt)?  $default,) {final _that = this;
switch (_that) {
case _HighPressRound() when $default != null:
return $default(_that.roundNo,_that.base,_that.pots,_that.maxDepth,_that.claimMinDepth,_that.stack,_that.pot,_that.phase,_that.turnParticipantId,_that.turnDeadlineAt,_that.yourCards,_that.canStack,_that.canChallenge,_that.canClaim,_that.claimsLeft,_that.burned,_that.proof,_that.proveDeadlineAt);case _:
  return null;

}
}

}

/// @nodoc


class _HighPressRound extends HighPressRound {
  const _HighPressRound({required this.roundNo, required this.base, final  List<int> pots = const <int>[], this.maxDepth, this.claimMinDepth, final  List<StackedPressCard> stack = const <StackedPressCard>[], this.pot = 0, this.phase = HighPressPhase.turn, this.turnParticipantId, this.turnDeadlineAt, final  List<PressCard> yourCards = const <PressCard>[], this.canStack = false, this.canChallenge = false, this.canClaim = false, final  Map<String, int> claimsLeft = const <String, int>{}, final  List<EntityRef> burned = const <EntityRef>[], this.proof, this.proveDeadlineAt}): _pots = pots,_stack = stack,_yourCards = yourCards,_claimsLeft = claimsLeft,_burned = burned,super._();
  

@override final  int roundNo;
@override final  PressCard base;
/// `pots[depth - 1]` is the pot at that depth.
 final  List<int> _pots;
/// `pots[depth - 1]` is the pot at that depth.
@override@JsonKey() List<int> get pots {
  if (_pots is EqualUnmodifiableListView) return _pots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pots);
}

/// Null in a snapshot taken before the round started.
@override final  int? maxDepth;
/// Not in a snapshot; [canClaim] says whether a claim is allowed now.
@override final  int? claimMinDepth;
/// The base card first.
 final  List<StackedPressCard> _stack;
/// The base card first.
@override@JsonKey() List<StackedPressCard> get stack {
  if (_stack is EqualUnmodifiableListView) return _stack;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stack);
}

@override@JsonKey() final  int pot;
@override@JsonKey() final  HighPressPhase phase;
@override final  String? turnParticipantId;
@override final  DateTime? turnDeadlineAt;
/// The cards dealt to you for this turn; empty when it is not your turn.
 final  List<PressCard> _yourCards;
/// The cards dealt to you for this turn; empty when it is not your turn.
@override@JsonKey() List<PressCard> get yourCards {
  if (_yourCards is EqualUnmodifiableListView) return _yourCards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_yourCards);
}

@override@JsonKey() final  bool canStack;
@override@JsonKey() final  bool canChallenge;
@override@JsonKey() final  bool canClaim;
 final  Map<String, int> _claimsLeft;
@override@JsonKey() Map<String, int> get claimsLeft {
  if (_claimsLeft is EqualUnmodifiableMapView) return _claimsLeft;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_claimsLeft);
}

/// Names said in earlier proofs of this battle; they no longer prove anything.
 final  List<EntityRef> _burned;
/// Names said in earlier proofs of this battle; they no longer prove anything.
@override@JsonKey() List<EntityRef> get burned {
  if (_burned is EqualUnmodifiableListView) return _burned;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_burned);
}

@override final  HighPressProof? proof;
@override final  DateTime? proveDeadlineAt;

/// Create a copy of HighPressRound
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HighPressRoundCopyWith<_HighPressRound> get copyWith => __$HighPressRoundCopyWithImpl<_HighPressRound>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HighPressRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.base, base) || other.base == base)&&const DeepCollectionEquality().equals(other._pots, _pots)&&(identical(other.maxDepth, maxDepth) || other.maxDepth == maxDepth)&&(identical(other.claimMinDepth, claimMinDepth) || other.claimMinDepth == claimMinDepth)&&const DeepCollectionEquality().equals(other._stack, _stack)&&(identical(other.pot, pot) || other.pot == pot)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.turnParticipantId, turnParticipantId) || other.turnParticipantId == turnParticipantId)&&(identical(other.turnDeadlineAt, turnDeadlineAt) || other.turnDeadlineAt == turnDeadlineAt)&&const DeepCollectionEquality().equals(other._yourCards, _yourCards)&&(identical(other.canStack, canStack) || other.canStack == canStack)&&(identical(other.canChallenge, canChallenge) || other.canChallenge == canChallenge)&&(identical(other.canClaim, canClaim) || other.canClaim == canClaim)&&const DeepCollectionEquality().equals(other._claimsLeft, _claimsLeft)&&const DeepCollectionEquality().equals(other._burned, _burned)&&(identical(other.proof, proof) || other.proof == proof)&&(identical(other.proveDeadlineAt, proveDeadlineAt) || other.proveDeadlineAt == proveDeadlineAt));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,base,const DeepCollectionEquality().hash(_pots),maxDepth,claimMinDepth,const DeepCollectionEquality().hash(_stack),pot,phase,turnParticipantId,turnDeadlineAt,const DeepCollectionEquality().hash(_yourCards),canStack,canChallenge,canClaim,const DeepCollectionEquality().hash(_claimsLeft),const DeepCollectionEquality().hash(_burned),proof,proveDeadlineAt);

@override
String toString() {
  return 'HighPressRound(roundNo: $roundNo, base: $base, pots: $pots, maxDepth: $maxDepth, claimMinDepth: $claimMinDepth, stack: $stack, pot: $pot, phase: $phase, turnParticipantId: $turnParticipantId, turnDeadlineAt: $turnDeadlineAt, yourCards: $yourCards, canStack: $canStack, canChallenge: $canChallenge, canClaim: $canClaim, claimsLeft: $claimsLeft, burned: $burned, proof: $proof, proveDeadlineAt: $proveDeadlineAt)';
}


}

/// @nodoc
abstract mixin class _$HighPressRoundCopyWith<$Res> implements $HighPressRoundCopyWith<$Res> {
  factory _$HighPressRoundCopyWith(_HighPressRound value, $Res Function(_HighPressRound) _then) = __$HighPressRoundCopyWithImpl;
@override @useResult
$Res call({
 int roundNo, PressCard base, List<int> pots, int? maxDepth, int? claimMinDepth, List<StackedPressCard> stack, int pot, HighPressPhase phase, String? turnParticipantId, DateTime? turnDeadlineAt, List<PressCard> yourCards, bool canStack, bool canChallenge, bool canClaim, Map<String, int> claimsLeft, List<EntityRef> burned, HighPressProof? proof, DateTime? proveDeadlineAt
});


@override $PressCardCopyWith<$Res> get base;@override $HighPressProofCopyWith<$Res>? get proof;

}
/// @nodoc
class __$HighPressRoundCopyWithImpl<$Res>
    implements _$HighPressRoundCopyWith<$Res> {
  __$HighPressRoundCopyWithImpl(this._self, this._then);

  final _HighPressRound _self;
  final $Res Function(_HighPressRound) _then;

/// Create a copy of HighPressRound
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roundNo = null,Object? base = null,Object? pots = null,Object? maxDepth = freezed,Object? claimMinDepth = freezed,Object? stack = null,Object? pot = null,Object? phase = null,Object? turnParticipantId = freezed,Object? turnDeadlineAt = freezed,Object? yourCards = null,Object? canStack = null,Object? canChallenge = null,Object? canClaim = null,Object? claimsLeft = null,Object? burned = null,Object? proof = freezed,Object? proveDeadlineAt = freezed,}) {
  return _then(_HighPressRound(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,base: null == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as PressCard,pots: null == pots ? _self._pots : pots // ignore: cast_nullable_to_non_nullable
as List<int>,maxDepth: freezed == maxDepth ? _self.maxDepth : maxDepth // ignore: cast_nullable_to_non_nullable
as int?,claimMinDepth: freezed == claimMinDepth ? _self.claimMinDepth : claimMinDepth // ignore: cast_nullable_to_non_nullable
as int?,stack: null == stack ? _self._stack : stack // ignore: cast_nullable_to_non_nullable
as List<StackedPressCard>,pot: null == pot ? _self.pot : pot // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as HighPressPhase,turnParticipantId: freezed == turnParticipantId ? _self.turnParticipantId : turnParticipantId // ignore: cast_nullable_to_non_nullable
as String?,turnDeadlineAt: freezed == turnDeadlineAt ? _self.turnDeadlineAt : turnDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,yourCards: null == yourCards ? _self._yourCards : yourCards // ignore: cast_nullable_to_non_nullable
as List<PressCard>,canStack: null == canStack ? _self.canStack : canStack // ignore: cast_nullable_to_non_nullable
as bool,canChallenge: null == canChallenge ? _self.canChallenge : canChallenge // ignore: cast_nullable_to_non_nullable
as bool,canClaim: null == canClaim ? _self.canClaim : canClaim // ignore: cast_nullable_to_non_nullable
as bool,claimsLeft: null == claimsLeft ? _self._claimsLeft : claimsLeft // ignore: cast_nullable_to_non_nullable
as Map<String, int>,burned: null == burned ? _self._burned : burned // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,proof: freezed == proof ? _self.proof : proof // ignore: cast_nullable_to_non_nullable
as HighPressProof?,proveDeadlineAt: freezed == proveDeadlineAt ? _self.proveDeadlineAt : proveDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of HighPressRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PressCardCopyWith<$Res> get base {
  
  return $PressCardCopyWith<$Res>(_self.base, (value) {
    return _then(_self.copyWith(base: value));
  });
}/// Create a copy of HighPressRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HighPressProofCopyWith<$Res>? get proof {
    if (_self.proof == null) {
    return null;
  }

  return $HighPressProofCopyWith<$Res>(_self.proof!, (value) {
    return _then(_self.copyWith(proof: value));
  });
}
}

// dart format on
