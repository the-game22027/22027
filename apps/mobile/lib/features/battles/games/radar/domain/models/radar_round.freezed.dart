// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'radar_round.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RadarRound {

 int get roundNo; RadarPhase get phase; List<RadarAxis> get axes;/// Your own deal.
 List<RadarCard> get cards; DateTime? get hideDeadlineAt; DateTime? get huntDeadlineAt;/// The card you hid for the other player, once you have.
 RadarCard? get hidden;/// Who has hidden (never which card).
 Set<String> get hiddenBy; int get maxGuesses; int get scoutsLeft; RadarScout? get scout;/// Every reading of the round by guesser, oldest first.
 Map<String, List<RadarGuess>> get guessesByParticipant;
/// Create a copy of RadarRound
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RadarRoundCopyWith<RadarRound> get copyWith => _$RadarRoundCopyWithImpl<RadarRound>(this as RadarRound, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RadarRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.phase, phase) || other.phase == phase)&&const DeepCollectionEquality().equals(other.axes, axes)&&const DeepCollectionEquality().equals(other.cards, cards)&&(identical(other.hideDeadlineAt, hideDeadlineAt) || other.hideDeadlineAt == hideDeadlineAt)&&(identical(other.huntDeadlineAt, huntDeadlineAt) || other.huntDeadlineAt == huntDeadlineAt)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&const DeepCollectionEquality().equals(other.hiddenBy, hiddenBy)&&(identical(other.maxGuesses, maxGuesses) || other.maxGuesses == maxGuesses)&&(identical(other.scoutsLeft, scoutsLeft) || other.scoutsLeft == scoutsLeft)&&(identical(other.scout, scout) || other.scout == scout)&&const DeepCollectionEquality().equals(other.guessesByParticipant, guessesByParticipant));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,phase,const DeepCollectionEquality().hash(axes),const DeepCollectionEquality().hash(cards),hideDeadlineAt,huntDeadlineAt,hidden,const DeepCollectionEquality().hash(hiddenBy),maxGuesses,scoutsLeft,scout,const DeepCollectionEquality().hash(guessesByParticipant));

@override
String toString() {
  return 'RadarRound(roundNo: $roundNo, phase: $phase, axes: $axes, cards: $cards, hideDeadlineAt: $hideDeadlineAt, huntDeadlineAt: $huntDeadlineAt, hidden: $hidden, hiddenBy: $hiddenBy, maxGuesses: $maxGuesses, scoutsLeft: $scoutsLeft, scout: $scout, guessesByParticipant: $guessesByParticipant)';
}


}

/// @nodoc
abstract mixin class $RadarRoundCopyWith<$Res>  {
  factory $RadarRoundCopyWith(RadarRound value, $Res Function(RadarRound) _then) = _$RadarRoundCopyWithImpl;
@useResult
$Res call({
 int roundNo, RadarPhase phase, List<RadarAxis> axes, List<RadarCard> cards, DateTime? hideDeadlineAt, DateTime? huntDeadlineAt, RadarCard? hidden, Set<String> hiddenBy, int maxGuesses, int scoutsLeft, RadarScout? scout, Map<String, List<RadarGuess>> guessesByParticipant
});




}
/// @nodoc
class _$RadarRoundCopyWithImpl<$Res>
    implements $RadarRoundCopyWith<$Res> {
  _$RadarRoundCopyWithImpl(this._self, this._then);

  final RadarRound _self;
  final $Res Function(RadarRound) _then;

/// Create a copy of RadarRound
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roundNo = null,Object? phase = null,Object? axes = null,Object? cards = null,Object? hideDeadlineAt = freezed,Object? huntDeadlineAt = freezed,Object? hidden = freezed,Object? hiddenBy = null,Object? maxGuesses = null,Object? scoutsLeft = null,Object? scout = freezed,Object? guessesByParticipant = null,}) {
  return _then(_self.copyWith(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as RadarPhase,axes: null == axes ? _self.axes : axes // ignore: cast_nullable_to_non_nullable
as List<RadarAxis>,cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as List<RadarCard>,hideDeadlineAt: freezed == hideDeadlineAt ? _self.hideDeadlineAt : hideDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,huntDeadlineAt: freezed == huntDeadlineAt ? _self.huntDeadlineAt : huntDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as RadarCard?,hiddenBy: null == hiddenBy ? _self.hiddenBy : hiddenBy // ignore: cast_nullable_to_non_nullable
as Set<String>,maxGuesses: null == maxGuesses ? _self.maxGuesses : maxGuesses // ignore: cast_nullable_to_non_nullable
as int,scoutsLeft: null == scoutsLeft ? _self.scoutsLeft : scoutsLeft // ignore: cast_nullable_to_non_nullable
as int,scout: freezed == scout ? _self.scout : scout // ignore: cast_nullable_to_non_nullable
as RadarScout?,guessesByParticipant: null == guessesByParticipant ? _self.guessesByParticipant : guessesByParticipant // ignore: cast_nullable_to_non_nullable
as Map<String, List<RadarGuess>>,
  ));
}

}


/// Adds pattern-matching-related methods to [RadarRound].
extension RadarRoundPatterns on RadarRound {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RadarRound value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RadarRound() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RadarRound value)  $default,){
final _that = this;
switch (_that) {
case _RadarRound():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RadarRound value)?  $default,){
final _that = this;
switch (_that) {
case _RadarRound() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roundNo,  RadarPhase phase,  List<RadarAxis> axes,  List<RadarCard> cards,  DateTime? hideDeadlineAt,  DateTime? huntDeadlineAt,  RadarCard? hidden,  Set<String> hiddenBy,  int maxGuesses,  int scoutsLeft,  RadarScout? scout,  Map<String, List<RadarGuess>> guessesByParticipant)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RadarRound() when $default != null:
return $default(_that.roundNo,_that.phase,_that.axes,_that.cards,_that.hideDeadlineAt,_that.huntDeadlineAt,_that.hidden,_that.hiddenBy,_that.maxGuesses,_that.scoutsLeft,_that.scout,_that.guessesByParticipant);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roundNo,  RadarPhase phase,  List<RadarAxis> axes,  List<RadarCard> cards,  DateTime? hideDeadlineAt,  DateTime? huntDeadlineAt,  RadarCard? hidden,  Set<String> hiddenBy,  int maxGuesses,  int scoutsLeft,  RadarScout? scout,  Map<String, List<RadarGuess>> guessesByParticipant)  $default,) {final _that = this;
switch (_that) {
case _RadarRound():
return $default(_that.roundNo,_that.phase,_that.axes,_that.cards,_that.hideDeadlineAt,_that.huntDeadlineAt,_that.hidden,_that.hiddenBy,_that.maxGuesses,_that.scoutsLeft,_that.scout,_that.guessesByParticipant);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roundNo,  RadarPhase phase,  List<RadarAxis> axes,  List<RadarCard> cards,  DateTime? hideDeadlineAt,  DateTime? huntDeadlineAt,  RadarCard? hidden,  Set<String> hiddenBy,  int maxGuesses,  int scoutsLeft,  RadarScout? scout,  Map<String, List<RadarGuess>> guessesByParticipant)?  $default,) {final _that = this;
switch (_that) {
case _RadarRound() when $default != null:
return $default(_that.roundNo,_that.phase,_that.axes,_that.cards,_that.hideDeadlineAt,_that.huntDeadlineAt,_that.hidden,_that.hiddenBy,_that.maxGuesses,_that.scoutsLeft,_that.scout,_that.guessesByParticipant);case _:
  return null;

}
}

}

/// @nodoc


class _RadarRound extends RadarRound {
  const _RadarRound({required this.roundNo, this.phase = RadarPhase.hiding, final  List<RadarAxis> axes = defaultRadarAxes, final  List<RadarCard> cards = const <RadarCard>[], this.hideDeadlineAt, this.huntDeadlineAt, this.hidden, final  Set<String> hiddenBy = const <String>{}, this.maxGuesses = 8, this.scoutsLeft = 0, this.scout, final  Map<String, List<RadarGuess>> guessesByParticipant = const <String, List<RadarGuess>>{}}): _axes = axes,_cards = cards,_hiddenBy = hiddenBy,_guessesByParticipant = guessesByParticipant,super._();
  

@override final  int roundNo;
@override@JsonKey() final  RadarPhase phase;
 final  List<RadarAxis> _axes;
@override@JsonKey() List<RadarAxis> get axes {
  if (_axes is EqualUnmodifiableListView) return _axes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_axes);
}

/// Your own deal.
 final  List<RadarCard> _cards;
/// Your own deal.
@override@JsonKey() List<RadarCard> get cards {
  if (_cards is EqualUnmodifiableListView) return _cards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cards);
}

@override final  DateTime? hideDeadlineAt;
@override final  DateTime? huntDeadlineAt;
/// The card you hid for the other player, once you have.
@override final  RadarCard? hidden;
/// Who has hidden (never which card).
 final  Set<String> _hiddenBy;
/// Who has hidden (never which card).
@override@JsonKey() Set<String> get hiddenBy {
  if (_hiddenBy is EqualUnmodifiableSetView) return _hiddenBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_hiddenBy);
}

@override@JsonKey() final  int maxGuesses;
@override@JsonKey() final  int scoutsLeft;
@override final  RadarScout? scout;
/// Every reading of the round by guesser, oldest first.
 final  Map<String, List<RadarGuess>> _guessesByParticipant;
/// Every reading of the round by guesser, oldest first.
@override@JsonKey() Map<String, List<RadarGuess>> get guessesByParticipant {
  if (_guessesByParticipant is EqualUnmodifiableMapView) return _guessesByParticipant;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_guessesByParticipant);
}


/// Create a copy of RadarRound
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RadarRoundCopyWith<_RadarRound> get copyWith => __$RadarRoundCopyWithImpl<_RadarRound>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RadarRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.phase, phase) || other.phase == phase)&&const DeepCollectionEquality().equals(other._axes, _axes)&&const DeepCollectionEquality().equals(other._cards, _cards)&&(identical(other.hideDeadlineAt, hideDeadlineAt) || other.hideDeadlineAt == hideDeadlineAt)&&(identical(other.huntDeadlineAt, huntDeadlineAt) || other.huntDeadlineAt == huntDeadlineAt)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&const DeepCollectionEquality().equals(other._hiddenBy, _hiddenBy)&&(identical(other.maxGuesses, maxGuesses) || other.maxGuesses == maxGuesses)&&(identical(other.scoutsLeft, scoutsLeft) || other.scoutsLeft == scoutsLeft)&&(identical(other.scout, scout) || other.scout == scout)&&const DeepCollectionEquality().equals(other._guessesByParticipant, _guessesByParticipant));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,phase,const DeepCollectionEquality().hash(_axes),const DeepCollectionEquality().hash(_cards),hideDeadlineAt,huntDeadlineAt,hidden,const DeepCollectionEquality().hash(_hiddenBy),maxGuesses,scoutsLeft,scout,const DeepCollectionEquality().hash(_guessesByParticipant));

@override
String toString() {
  return 'RadarRound(roundNo: $roundNo, phase: $phase, axes: $axes, cards: $cards, hideDeadlineAt: $hideDeadlineAt, huntDeadlineAt: $huntDeadlineAt, hidden: $hidden, hiddenBy: $hiddenBy, maxGuesses: $maxGuesses, scoutsLeft: $scoutsLeft, scout: $scout, guessesByParticipant: $guessesByParticipant)';
}


}

/// @nodoc
abstract mixin class _$RadarRoundCopyWith<$Res> implements $RadarRoundCopyWith<$Res> {
  factory _$RadarRoundCopyWith(_RadarRound value, $Res Function(_RadarRound) _then) = __$RadarRoundCopyWithImpl;
@override @useResult
$Res call({
 int roundNo, RadarPhase phase, List<RadarAxis> axes, List<RadarCard> cards, DateTime? hideDeadlineAt, DateTime? huntDeadlineAt, RadarCard? hidden, Set<String> hiddenBy, int maxGuesses, int scoutsLeft, RadarScout? scout, Map<String, List<RadarGuess>> guessesByParticipant
});




}
/// @nodoc
class __$RadarRoundCopyWithImpl<$Res>
    implements _$RadarRoundCopyWith<$Res> {
  __$RadarRoundCopyWithImpl(this._self, this._then);

  final _RadarRound _self;
  final $Res Function(_RadarRound) _then;

/// Create a copy of RadarRound
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roundNo = null,Object? phase = null,Object? axes = null,Object? cards = null,Object? hideDeadlineAt = freezed,Object? huntDeadlineAt = freezed,Object? hidden = freezed,Object? hiddenBy = null,Object? maxGuesses = null,Object? scoutsLeft = null,Object? scout = freezed,Object? guessesByParticipant = null,}) {
  return _then(_RadarRound(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as RadarPhase,axes: null == axes ? _self._axes : axes // ignore: cast_nullable_to_non_nullable
as List<RadarAxis>,cards: null == cards ? _self._cards : cards // ignore: cast_nullable_to_non_nullable
as List<RadarCard>,hideDeadlineAt: freezed == hideDeadlineAt ? _self.hideDeadlineAt : hideDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,huntDeadlineAt: freezed == huntDeadlineAt ? _self.huntDeadlineAt : huntDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as RadarCard?,hiddenBy: null == hiddenBy ? _self._hiddenBy : hiddenBy // ignore: cast_nullable_to_non_nullable
as Set<String>,maxGuesses: null == maxGuesses ? _self.maxGuesses : maxGuesses // ignore: cast_nullable_to_non_nullable
as int,scoutsLeft: null == scoutsLeft ? _self.scoutsLeft : scoutsLeft // ignore: cast_nullable_to_non_nullable
as int,scout: freezed == scout ? _self.scout : scout // ignore: cast_nullable_to_non_nullable
as RadarScout?,guessesByParticipant: null == guessesByParticipant ? _self._guessesByParticipant : guessesByParticipant // ignore: cast_nullable_to_non_nullable
as Map<String, List<RadarGuess>>,
  ));
}


}

// dart format on
