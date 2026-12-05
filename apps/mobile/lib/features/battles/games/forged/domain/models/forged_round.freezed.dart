// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'forged_round.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ForgedRound {

 int get roundNo; ForgedPhase get phase; int get cleanBluffsLeft; int get lensesLeft; ForgedPointValues get pointValues;/// The true card going to your rival, while you forge.
 ForgedCard? get forgeCard; List<String> get forgeableSlotIds; DateTime? get forgeDeadlineAt; ForgedMyForge? get myForge;/// The card your rival forged for you.
 ForgedCard? get investigateCard; DateTime? get investigateDeadlineAt;/// What the lens told you.
 ForgedPart? get lens; ForgedVerdictKind? get myVerdict;/// Who is done in the current phase (never what they did).
 Set<String> get doneParticipantIds;
/// Create a copy of ForgedRound
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForgedRoundCopyWith<ForgedRound> get copyWith => _$ForgedRoundCopyWithImpl<ForgedRound>(this as ForgedRound, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForgedRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.cleanBluffsLeft, cleanBluffsLeft) || other.cleanBluffsLeft == cleanBluffsLeft)&&(identical(other.lensesLeft, lensesLeft) || other.lensesLeft == lensesLeft)&&(identical(other.pointValues, pointValues) || other.pointValues == pointValues)&&(identical(other.forgeCard, forgeCard) || other.forgeCard == forgeCard)&&const DeepCollectionEquality().equals(other.forgeableSlotIds, forgeableSlotIds)&&(identical(other.forgeDeadlineAt, forgeDeadlineAt) || other.forgeDeadlineAt == forgeDeadlineAt)&&(identical(other.myForge, myForge) || other.myForge == myForge)&&(identical(other.investigateCard, investigateCard) || other.investigateCard == investigateCard)&&(identical(other.investigateDeadlineAt, investigateDeadlineAt) || other.investigateDeadlineAt == investigateDeadlineAt)&&(identical(other.lens, lens) || other.lens == lens)&&(identical(other.myVerdict, myVerdict) || other.myVerdict == myVerdict)&&const DeepCollectionEquality().equals(other.doneParticipantIds, doneParticipantIds));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,phase,cleanBluffsLeft,lensesLeft,pointValues,forgeCard,const DeepCollectionEquality().hash(forgeableSlotIds),forgeDeadlineAt,myForge,investigateCard,investigateDeadlineAt,lens,myVerdict,const DeepCollectionEquality().hash(doneParticipantIds));

@override
String toString() {
  return 'ForgedRound(roundNo: $roundNo, phase: $phase, cleanBluffsLeft: $cleanBluffsLeft, lensesLeft: $lensesLeft, pointValues: $pointValues, forgeCard: $forgeCard, forgeableSlotIds: $forgeableSlotIds, forgeDeadlineAt: $forgeDeadlineAt, myForge: $myForge, investigateCard: $investigateCard, investigateDeadlineAt: $investigateDeadlineAt, lens: $lens, myVerdict: $myVerdict, doneParticipantIds: $doneParticipantIds)';
}


}

/// @nodoc
abstract mixin class $ForgedRoundCopyWith<$Res>  {
  factory $ForgedRoundCopyWith(ForgedRound value, $Res Function(ForgedRound) _then) = _$ForgedRoundCopyWithImpl;
@useResult
$Res call({
 int roundNo, ForgedPhase phase, int cleanBluffsLeft, int lensesLeft, ForgedPointValues pointValues, ForgedCard? forgeCard, List<String> forgeableSlotIds, DateTime? forgeDeadlineAt, ForgedMyForge? myForge, ForgedCard? investigateCard, DateTime? investigateDeadlineAt, ForgedPart? lens, ForgedVerdictKind? myVerdict, Set<String> doneParticipantIds
});




}
/// @nodoc
class _$ForgedRoundCopyWithImpl<$Res>
    implements $ForgedRoundCopyWith<$Res> {
  _$ForgedRoundCopyWithImpl(this._self, this._then);

  final ForgedRound _self;
  final $Res Function(ForgedRound) _then;

/// Create a copy of ForgedRound
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roundNo = null,Object? phase = null,Object? cleanBluffsLeft = null,Object? lensesLeft = null,Object? pointValues = null,Object? forgeCard = freezed,Object? forgeableSlotIds = null,Object? forgeDeadlineAt = freezed,Object? myForge = freezed,Object? investigateCard = freezed,Object? investigateDeadlineAt = freezed,Object? lens = freezed,Object? myVerdict = freezed,Object? doneParticipantIds = null,}) {
  return _then(_self.copyWith(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ForgedPhase,cleanBluffsLeft: null == cleanBluffsLeft ? _self.cleanBluffsLeft : cleanBluffsLeft // ignore: cast_nullable_to_non_nullable
as int,lensesLeft: null == lensesLeft ? _self.lensesLeft : lensesLeft // ignore: cast_nullable_to_non_nullable
as int,pointValues: null == pointValues ? _self.pointValues : pointValues // ignore: cast_nullable_to_non_nullable
as ForgedPointValues,forgeCard: freezed == forgeCard ? _self.forgeCard : forgeCard // ignore: cast_nullable_to_non_nullable
as ForgedCard?,forgeableSlotIds: null == forgeableSlotIds ? _self.forgeableSlotIds : forgeableSlotIds // ignore: cast_nullable_to_non_nullable
as List<String>,forgeDeadlineAt: freezed == forgeDeadlineAt ? _self.forgeDeadlineAt : forgeDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myForge: freezed == myForge ? _self.myForge : myForge // ignore: cast_nullable_to_non_nullable
as ForgedMyForge?,investigateCard: freezed == investigateCard ? _self.investigateCard : investigateCard // ignore: cast_nullable_to_non_nullable
as ForgedCard?,investigateDeadlineAt: freezed == investigateDeadlineAt ? _self.investigateDeadlineAt : investigateDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lens: freezed == lens ? _self.lens : lens // ignore: cast_nullable_to_non_nullable
as ForgedPart?,myVerdict: freezed == myVerdict ? _self.myVerdict : myVerdict // ignore: cast_nullable_to_non_nullable
as ForgedVerdictKind?,doneParticipantIds: null == doneParticipantIds ? _self.doneParticipantIds : doneParticipantIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ForgedRound].
extension ForgedRoundPatterns on ForgedRound {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ForgedRound value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ForgedRound() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ForgedRound value)  $default,){
final _that = this;
switch (_that) {
case _ForgedRound():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ForgedRound value)?  $default,){
final _that = this;
switch (_that) {
case _ForgedRound() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roundNo,  ForgedPhase phase,  int cleanBluffsLeft,  int lensesLeft,  ForgedPointValues pointValues,  ForgedCard? forgeCard,  List<String> forgeableSlotIds,  DateTime? forgeDeadlineAt,  ForgedMyForge? myForge,  ForgedCard? investigateCard,  DateTime? investigateDeadlineAt,  ForgedPart? lens,  ForgedVerdictKind? myVerdict,  Set<String> doneParticipantIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ForgedRound() when $default != null:
return $default(_that.roundNo,_that.phase,_that.cleanBluffsLeft,_that.lensesLeft,_that.pointValues,_that.forgeCard,_that.forgeableSlotIds,_that.forgeDeadlineAt,_that.myForge,_that.investigateCard,_that.investigateDeadlineAt,_that.lens,_that.myVerdict,_that.doneParticipantIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roundNo,  ForgedPhase phase,  int cleanBluffsLeft,  int lensesLeft,  ForgedPointValues pointValues,  ForgedCard? forgeCard,  List<String> forgeableSlotIds,  DateTime? forgeDeadlineAt,  ForgedMyForge? myForge,  ForgedCard? investigateCard,  DateTime? investigateDeadlineAt,  ForgedPart? lens,  ForgedVerdictKind? myVerdict,  Set<String> doneParticipantIds)  $default,) {final _that = this;
switch (_that) {
case _ForgedRound():
return $default(_that.roundNo,_that.phase,_that.cleanBluffsLeft,_that.lensesLeft,_that.pointValues,_that.forgeCard,_that.forgeableSlotIds,_that.forgeDeadlineAt,_that.myForge,_that.investigateCard,_that.investigateDeadlineAt,_that.lens,_that.myVerdict,_that.doneParticipantIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roundNo,  ForgedPhase phase,  int cleanBluffsLeft,  int lensesLeft,  ForgedPointValues pointValues,  ForgedCard? forgeCard,  List<String> forgeableSlotIds,  DateTime? forgeDeadlineAt,  ForgedMyForge? myForge,  ForgedCard? investigateCard,  DateTime? investigateDeadlineAt,  ForgedPart? lens,  ForgedVerdictKind? myVerdict,  Set<String> doneParticipantIds)?  $default,) {final _that = this;
switch (_that) {
case _ForgedRound() when $default != null:
return $default(_that.roundNo,_that.phase,_that.cleanBluffsLeft,_that.lensesLeft,_that.pointValues,_that.forgeCard,_that.forgeableSlotIds,_that.forgeDeadlineAt,_that.myForge,_that.investigateCard,_that.investigateDeadlineAt,_that.lens,_that.myVerdict,_that.doneParticipantIds);case _:
  return null;

}
}

}

/// @nodoc


class _ForgedRound extends ForgedRound {
  const _ForgedRound({required this.roundNo, this.phase = ForgedPhase.forge, this.cleanBluffsLeft = 0, this.lensesLeft = 0, this.pointValues = const ForgedPointValues(), this.forgeCard, final  List<String> forgeableSlotIds = const <String>[], this.forgeDeadlineAt, this.myForge, this.investigateCard, this.investigateDeadlineAt, this.lens, this.myVerdict, final  Set<String> doneParticipantIds = const <String>{}}): _forgeableSlotIds = forgeableSlotIds,_doneParticipantIds = doneParticipantIds,super._();
  

@override final  int roundNo;
@override@JsonKey() final  ForgedPhase phase;
@override@JsonKey() final  int cleanBluffsLeft;
@override@JsonKey() final  int lensesLeft;
@override@JsonKey() final  ForgedPointValues pointValues;
/// The true card going to your rival, while you forge.
@override final  ForgedCard? forgeCard;
 final  List<String> _forgeableSlotIds;
@override@JsonKey() List<String> get forgeableSlotIds {
  if (_forgeableSlotIds is EqualUnmodifiableListView) return _forgeableSlotIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_forgeableSlotIds);
}

@override final  DateTime? forgeDeadlineAt;
@override final  ForgedMyForge? myForge;
/// The card your rival forged for you.
@override final  ForgedCard? investigateCard;
@override final  DateTime? investigateDeadlineAt;
/// What the lens told you.
@override final  ForgedPart? lens;
@override final  ForgedVerdictKind? myVerdict;
/// Who is done in the current phase (never what they did).
 final  Set<String> _doneParticipantIds;
/// Who is done in the current phase (never what they did).
@override@JsonKey() Set<String> get doneParticipantIds {
  if (_doneParticipantIds is EqualUnmodifiableSetView) return _doneParticipantIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_doneParticipantIds);
}


/// Create a copy of ForgedRound
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForgedRoundCopyWith<_ForgedRound> get copyWith => __$ForgedRoundCopyWithImpl<_ForgedRound>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForgedRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.cleanBluffsLeft, cleanBluffsLeft) || other.cleanBluffsLeft == cleanBluffsLeft)&&(identical(other.lensesLeft, lensesLeft) || other.lensesLeft == lensesLeft)&&(identical(other.pointValues, pointValues) || other.pointValues == pointValues)&&(identical(other.forgeCard, forgeCard) || other.forgeCard == forgeCard)&&const DeepCollectionEquality().equals(other._forgeableSlotIds, _forgeableSlotIds)&&(identical(other.forgeDeadlineAt, forgeDeadlineAt) || other.forgeDeadlineAt == forgeDeadlineAt)&&(identical(other.myForge, myForge) || other.myForge == myForge)&&(identical(other.investigateCard, investigateCard) || other.investigateCard == investigateCard)&&(identical(other.investigateDeadlineAt, investigateDeadlineAt) || other.investigateDeadlineAt == investigateDeadlineAt)&&(identical(other.lens, lens) || other.lens == lens)&&(identical(other.myVerdict, myVerdict) || other.myVerdict == myVerdict)&&const DeepCollectionEquality().equals(other._doneParticipantIds, _doneParticipantIds));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,phase,cleanBluffsLeft,lensesLeft,pointValues,forgeCard,const DeepCollectionEquality().hash(_forgeableSlotIds),forgeDeadlineAt,myForge,investigateCard,investigateDeadlineAt,lens,myVerdict,const DeepCollectionEquality().hash(_doneParticipantIds));

@override
String toString() {
  return 'ForgedRound(roundNo: $roundNo, phase: $phase, cleanBluffsLeft: $cleanBluffsLeft, lensesLeft: $lensesLeft, pointValues: $pointValues, forgeCard: $forgeCard, forgeableSlotIds: $forgeableSlotIds, forgeDeadlineAt: $forgeDeadlineAt, myForge: $myForge, investigateCard: $investigateCard, investigateDeadlineAt: $investigateDeadlineAt, lens: $lens, myVerdict: $myVerdict, doneParticipantIds: $doneParticipantIds)';
}


}

/// @nodoc
abstract mixin class _$ForgedRoundCopyWith<$Res> implements $ForgedRoundCopyWith<$Res> {
  factory _$ForgedRoundCopyWith(_ForgedRound value, $Res Function(_ForgedRound) _then) = __$ForgedRoundCopyWithImpl;
@override @useResult
$Res call({
 int roundNo, ForgedPhase phase, int cleanBluffsLeft, int lensesLeft, ForgedPointValues pointValues, ForgedCard? forgeCard, List<String> forgeableSlotIds, DateTime? forgeDeadlineAt, ForgedMyForge? myForge, ForgedCard? investigateCard, DateTime? investigateDeadlineAt, ForgedPart? lens, ForgedVerdictKind? myVerdict, Set<String> doneParticipantIds
});




}
/// @nodoc
class __$ForgedRoundCopyWithImpl<$Res>
    implements _$ForgedRoundCopyWith<$Res> {
  __$ForgedRoundCopyWithImpl(this._self, this._then);

  final _ForgedRound _self;
  final $Res Function(_ForgedRound) _then;

/// Create a copy of ForgedRound
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roundNo = null,Object? phase = null,Object? cleanBluffsLeft = null,Object? lensesLeft = null,Object? pointValues = null,Object? forgeCard = freezed,Object? forgeableSlotIds = null,Object? forgeDeadlineAt = freezed,Object? myForge = freezed,Object? investigateCard = freezed,Object? investigateDeadlineAt = freezed,Object? lens = freezed,Object? myVerdict = freezed,Object? doneParticipantIds = null,}) {
  return _then(_ForgedRound(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as ForgedPhase,cleanBluffsLeft: null == cleanBluffsLeft ? _self.cleanBluffsLeft : cleanBluffsLeft // ignore: cast_nullable_to_non_nullable
as int,lensesLeft: null == lensesLeft ? _self.lensesLeft : lensesLeft // ignore: cast_nullable_to_non_nullable
as int,pointValues: null == pointValues ? _self.pointValues : pointValues // ignore: cast_nullable_to_non_nullable
as ForgedPointValues,forgeCard: freezed == forgeCard ? _self.forgeCard : forgeCard // ignore: cast_nullable_to_non_nullable
as ForgedCard?,forgeableSlotIds: null == forgeableSlotIds ? _self._forgeableSlotIds : forgeableSlotIds // ignore: cast_nullable_to_non_nullable
as List<String>,forgeDeadlineAt: freezed == forgeDeadlineAt ? _self.forgeDeadlineAt : forgeDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myForge: freezed == myForge ? _self.myForge : myForge // ignore: cast_nullable_to_non_nullable
as ForgedMyForge?,investigateCard: freezed == investigateCard ? _self.investigateCard : investigateCard // ignore: cast_nullable_to_non_nullable
as ForgedCard?,investigateDeadlineAt: freezed == investigateDeadlineAt ? _self.investigateDeadlineAt : investigateDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lens: freezed == lens ? _self.lens : lens // ignore: cast_nullable_to_non_nullable
as ForgedPart?,myVerdict: freezed == myVerdict ? _self.myVerdict : myVerdict // ignore: cast_nullable_to_non_nullable
as ForgedVerdictKind?,doneParticipantIds: null == doneParticipantIds ? _self._doneParticipantIds : doneParticipantIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
