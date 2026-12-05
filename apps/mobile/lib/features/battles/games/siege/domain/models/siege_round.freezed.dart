// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'siege_round.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SiegeLastMove {

 int get turnNo; String get participantId; SiegeCoord get from; SiegeCoord get to; EntityRef get answer;
/// Create a copy of SiegeLastMove
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiegeLastMoveCopyWith<SiegeLastMove> get copyWith => _$SiegeLastMoveCopyWithImpl<SiegeLastMove>(this as SiegeLastMove, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiegeLastMove&&(identical(other.turnNo, turnNo) || other.turnNo == turnNo)&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.answer, answer) || other.answer == answer));
}


@override
int get hashCode => Object.hash(runtimeType,turnNo,participantId,from,to,answer);

@override
String toString() {
  return 'SiegeLastMove(turnNo: $turnNo, participantId: $participantId, from: $from, to: $to, answer: $answer)';
}


}

/// @nodoc
abstract mixin class $SiegeLastMoveCopyWith<$Res>  {
  factory $SiegeLastMoveCopyWith(SiegeLastMove value, $Res Function(SiegeLastMove) _then) = _$SiegeLastMoveCopyWithImpl;
@useResult
$Res call({
 int turnNo, String participantId, SiegeCoord from, SiegeCoord to, EntityRef answer
});


$SiegeCoordCopyWith<$Res> get from;$SiegeCoordCopyWith<$Res> get to;

}
/// @nodoc
class _$SiegeLastMoveCopyWithImpl<$Res>
    implements $SiegeLastMoveCopyWith<$Res> {
  _$SiegeLastMoveCopyWithImpl(this._self, this._then);

  final SiegeLastMove _self;
  final $Res Function(SiegeLastMove) _then;

/// Create a copy of SiegeLastMove
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? turnNo = null,Object? participantId = null,Object? from = null,Object? to = null,Object? answer = null,}) {
  return _then(_self.copyWith(
turnNo: null == turnNo ? _self.turnNo : turnNo // ignore: cast_nullable_to_non_nullable
as int,participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as SiegeCoord,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as SiegeCoord,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as EntityRef,
  ));
}
/// Create a copy of SiegeLastMove
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeCoordCopyWith<$Res> get from {
  
  return $SiegeCoordCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of SiegeLastMove
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeCoordCopyWith<$Res> get to {
  
  return $SiegeCoordCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}


/// Adds pattern-matching-related methods to [SiegeLastMove].
extension SiegeLastMovePatterns on SiegeLastMove {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiegeLastMove value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiegeLastMove() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiegeLastMove value)  $default,){
final _that = this;
switch (_that) {
case _SiegeLastMove():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiegeLastMove value)?  $default,){
final _that = this;
switch (_that) {
case _SiegeLastMove() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int turnNo,  String participantId,  SiegeCoord from,  SiegeCoord to,  EntityRef answer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiegeLastMove() when $default != null:
return $default(_that.turnNo,_that.participantId,_that.from,_that.to,_that.answer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int turnNo,  String participantId,  SiegeCoord from,  SiegeCoord to,  EntityRef answer)  $default,) {final _that = this;
switch (_that) {
case _SiegeLastMove():
return $default(_that.turnNo,_that.participantId,_that.from,_that.to,_that.answer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int turnNo,  String participantId,  SiegeCoord from,  SiegeCoord to,  EntityRef answer)?  $default,) {final _that = this;
switch (_that) {
case _SiegeLastMove() when $default != null:
return $default(_that.turnNo,_that.participantId,_that.from,_that.to,_that.answer);case _:
  return null;

}
}

}

/// @nodoc


class _SiegeLastMove implements SiegeLastMove {
  const _SiegeLastMove({required this.turnNo, required this.participantId, required this.from, required this.to, required this.answer});
  

@override final  int turnNo;
@override final  String participantId;
@override final  SiegeCoord from;
@override final  SiegeCoord to;
@override final  EntityRef answer;

/// Create a copy of SiegeLastMove
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiegeLastMoveCopyWith<_SiegeLastMove> get copyWith => __$SiegeLastMoveCopyWithImpl<_SiegeLastMove>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiegeLastMove&&(identical(other.turnNo, turnNo) || other.turnNo == turnNo)&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.answer, answer) || other.answer == answer));
}


@override
int get hashCode => Object.hash(runtimeType,turnNo,participantId,from,to,answer);

@override
String toString() {
  return 'SiegeLastMove(turnNo: $turnNo, participantId: $participantId, from: $from, to: $to, answer: $answer)';
}


}

/// @nodoc
abstract mixin class _$SiegeLastMoveCopyWith<$Res> implements $SiegeLastMoveCopyWith<$Res> {
  factory _$SiegeLastMoveCopyWith(_SiegeLastMove value, $Res Function(_SiegeLastMove) _then) = __$SiegeLastMoveCopyWithImpl;
@override @useResult
$Res call({
 int turnNo, String participantId, SiegeCoord from, SiegeCoord to, EntityRef answer
});


@override $SiegeCoordCopyWith<$Res> get from;@override $SiegeCoordCopyWith<$Res> get to;

}
/// @nodoc
class __$SiegeLastMoveCopyWithImpl<$Res>
    implements _$SiegeLastMoveCopyWith<$Res> {
  __$SiegeLastMoveCopyWithImpl(this._self, this._then);

  final _SiegeLastMove _self;
  final $Res Function(_SiegeLastMove) _then;

/// Create a copy of SiegeLastMove
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? turnNo = null,Object? participantId = null,Object? from = null,Object? to = null,Object? answer = null,}) {
  return _then(_SiegeLastMove(
turnNo: null == turnNo ? _self.turnNo : turnNo // ignore: cast_nullable_to_non_nullable
as int,participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as SiegeCoord,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as SiegeCoord,answer: null == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as EntityRef,
  ));
}

/// Create a copy of SiegeLastMove
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeCoordCopyWith<$Res> get from {
  
  return $SiegeCoordCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of SiegeLastMove
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeCoordCopyWith<$Res> get to {
  
  return $SiegeCoordCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}

/// @nodoc
mixin _$SiegeLastMiss {

 int get turnNo; String get participantId; SiegeCoord get cell; SiegeMissReason get reason; String? get text; String? get usedName;
/// Create a copy of SiegeLastMiss
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiegeLastMissCopyWith<SiegeLastMiss> get copyWith => _$SiegeLastMissCopyWithImpl<SiegeLastMiss>(this as SiegeLastMiss, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiegeLastMiss&&(identical(other.turnNo, turnNo) || other.turnNo == turnNo)&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.cell, cell) || other.cell == cell)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.text, text) || other.text == text)&&(identical(other.usedName, usedName) || other.usedName == usedName));
}


@override
int get hashCode => Object.hash(runtimeType,turnNo,participantId,cell,reason,text,usedName);

@override
String toString() {
  return 'SiegeLastMiss(turnNo: $turnNo, participantId: $participantId, cell: $cell, reason: $reason, text: $text, usedName: $usedName)';
}


}

/// @nodoc
abstract mixin class $SiegeLastMissCopyWith<$Res>  {
  factory $SiegeLastMissCopyWith(SiegeLastMiss value, $Res Function(SiegeLastMiss) _then) = _$SiegeLastMissCopyWithImpl;
@useResult
$Res call({
 int turnNo, String participantId, SiegeCoord cell, SiegeMissReason reason, String? text, String? usedName
});


$SiegeCoordCopyWith<$Res> get cell;

}
/// @nodoc
class _$SiegeLastMissCopyWithImpl<$Res>
    implements $SiegeLastMissCopyWith<$Res> {
  _$SiegeLastMissCopyWithImpl(this._self, this._then);

  final SiegeLastMiss _self;
  final $Res Function(SiegeLastMiss) _then;

/// Create a copy of SiegeLastMiss
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? turnNo = null,Object? participantId = null,Object? cell = null,Object? reason = null,Object? text = freezed,Object? usedName = freezed,}) {
  return _then(_self.copyWith(
turnNo: null == turnNo ? _self.turnNo : turnNo // ignore: cast_nullable_to_non_nullable
as int,participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,cell: null == cell ? _self.cell : cell // ignore: cast_nullable_to_non_nullable
as SiegeCoord,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SiegeMissReason,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,usedName: freezed == usedName ? _self.usedName : usedName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of SiegeLastMiss
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeCoordCopyWith<$Res> get cell {
  
  return $SiegeCoordCopyWith<$Res>(_self.cell, (value) {
    return _then(_self.copyWith(cell: value));
  });
}
}


/// Adds pattern-matching-related methods to [SiegeLastMiss].
extension SiegeLastMissPatterns on SiegeLastMiss {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiegeLastMiss value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiegeLastMiss() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiegeLastMiss value)  $default,){
final _that = this;
switch (_that) {
case _SiegeLastMiss():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiegeLastMiss value)?  $default,){
final _that = this;
switch (_that) {
case _SiegeLastMiss() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int turnNo,  String participantId,  SiegeCoord cell,  SiegeMissReason reason,  String? text,  String? usedName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiegeLastMiss() when $default != null:
return $default(_that.turnNo,_that.participantId,_that.cell,_that.reason,_that.text,_that.usedName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int turnNo,  String participantId,  SiegeCoord cell,  SiegeMissReason reason,  String? text,  String? usedName)  $default,) {final _that = this;
switch (_that) {
case _SiegeLastMiss():
return $default(_that.turnNo,_that.participantId,_that.cell,_that.reason,_that.text,_that.usedName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int turnNo,  String participantId,  SiegeCoord cell,  SiegeMissReason reason,  String? text,  String? usedName)?  $default,) {final _that = this;
switch (_that) {
case _SiegeLastMiss() when $default != null:
return $default(_that.turnNo,_that.participantId,_that.cell,_that.reason,_that.text,_that.usedName);case _:
  return null;

}
}

}

/// @nodoc


class _SiegeLastMiss implements SiegeLastMiss {
  const _SiegeLastMiss({required this.turnNo, required this.participantId, required this.cell, required this.reason, this.text, this.usedName});
  

@override final  int turnNo;
@override final  String participantId;
@override final  SiegeCoord cell;
@override final  SiegeMissReason reason;
@override final  String? text;
@override final  String? usedName;

/// Create a copy of SiegeLastMiss
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiegeLastMissCopyWith<_SiegeLastMiss> get copyWith => __$SiegeLastMissCopyWithImpl<_SiegeLastMiss>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiegeLastMiss&&(identical(other.turnNo, turnNo) || other.turnNo == turnNo)&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.cell, cell) || other.cell == cell)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.text, text) || other.text == text)&&(identical(other.usedName, usedName) || other.usedName == usedName));
}


@override
int get hashCode => Object.hash(runtimeType,turnNo,participantId,cell,reason,text,usedName);

@override
String toString() {
  return 'SiegeLastMiss(turnNo: $turnNo, participantId: $participantId, cell: $cell, reason: $reason, text: $text, usedName: $usedName)';
}


}

/// @nodoc
abstract mixin class _$SiegeLastMissCopyWith<$Res> implements $SiegeLastMissCopyWith<$Res> {
  factory _$SiegeLastMissCopyWith(_SiegeLastMiss value, $Res Function(_SiegeLastMiss) _then) = __$SiegeLastMissCopyWithImpl;
@override @useResult
$Res call({
 int turnNo, String participantId, SiegeCoord cell, SiegeMissReason reason, String? text, String? usedName
});


@override $SiegeCoordCopyWith<$Res> get cell;

}
/// @nodoc
class __$SiegeLastMissCopyWithImpl<$Res>
    implements _$SiegeLastMissCopyWith<$Res> {
  __$SiegeLastMissCopyWithImpl(this._self, this._then);

  final _SiegeLastMiss _self;
  final $Res Function(_SiegeLastMiss) _then;

/// Create a copy of SiegeLastMiss
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? turnNo = null,Object? participantId = null,Object? cell = null,Object? reason = null,Object? text = freezed,Object? usedName = freezed,}) {
  return _then(_SiegeLastMiss(
turnNo: null == turnNo ? _self.turnNo : turnNo // ignore: cast_nullable_to_non_nullable
as int,participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,cell: null == cell ? _self.cell : cell // ignore: cast_nullable_to_non_nullable
as SiegeCoord,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SiegeMissReason,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,usedName: freezed == usedName ? _self.usedName : usedName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of SiegeLastMiss
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeCoordCopyWith<$Res> get cell {
  
  return $SiegeCoordCopyWith<$Res>(_self.cell, (value) {
    return _then(_self.copyWith(cell: value));
  });
}
}

/// @nodoc
mixin _$SiegeRound {

 int get roundNo; SiegeBoard get board; String get firstMoverId; SiegePhase get phase;/// Length `size * size`: `'OPEN'`, a `participantId` who moved off the cell, or `null` (burnt).
 List<String?> get closedBy; Map<String, SiegeCoord> get positions; Map<String, List<SiegeCoord>> get paths; List<EntityRef> get usedNames; String? get turnParticipantId; int get turnNo; DateTime? get turnDeadlineAt; List<SiegeCoord> get reachable; SiegeLastMove? get lastMove; SiegeLastMiss? get lastMiss;
/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiegeRoundCopyWith<SiegeRound> get copyWith => _$SiegeRoundCopyWithImpl<SiegeRound>(this as SiegeRound, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiegeRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.board, board) || other.board == board)&&(identical(other.firstMoverId, firstMoverId) || other.firstMoverId == firstMoverId)&&(identical(other.phase, phase) || other.phase == phase)&&const DeepCollectionEquality().equals(other.closedBy, closedBy)&&const DeepCollectionEquality().equals(other.positions, positions)&&const DeepCollectionEquality().equals(other.paths, paths)&&const DeepCollectionEquality().equals(other.usedNames, usedNames)&&(identical(other.turnParticipantId, turnParticipantId) || other.turnParticipantId == turnParticipantId)&&(identical(other.turnNo, turnNo) || other.turnNo == turnNo)&&(identical(other.turnDeadlineAt, turnDeadlineAt) || other.turnDeadlineAt == turnDeadlineAt)&&const DeepCollectionEquality().equals(other.reachable, reachable)&&(identical(other.lastMove, lastMove) || other.lastMove == lastMove)&&(identical(other.lastMiss, lastMiss) || other.lastMiss == lastMiss));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,board,firstMoverId,phase,const DeepCollectionEquality().hash(closedBy),const DeepCollectionEquality().hash(positions),const DeepCollectionEquality().hash(paths),const DeepCollectionEquality().hash(usedNames),turnParticipantId,turnNo,turnDeadlineAt,const DeepCollectionEquality().hash(reachable),lastMove,lastMiss);

@override
String toString() {
  return 'SiegeRound(roundNo: $roundNo, board: $board, firstMoverId: $firstMoverId, phase: $phase, closedBy: $closedBy, positions: $positions, paths: $paths, usedNames: $usedNames, turnParticipantId: $turnParticipantId, turnNo: $turnNo, turnDeadlineAt: $turnDeadlineAt, reachable: $reachable, lastMove: $lastMove, lastMiss: $lastMiss)';
}


}

/// @nodoc
abstract mixin class $SiegeRoundCopyWith<$Res>  {
  factory $SiegeRoundCopyWith(SiegeRound value, $Res Function(SiegeRound) _then) = _$SiegeRoundCopyWithImpl;
@useResult
$Res call({
 int roundNo, SiegeBoard board, String firstMoverId, SiegePhase phase, List<String?> closedBy, Map<String, SiegeCoord> positions, Map<String, List<SiegeCoord>> paths, List<EntityRef> usedNames, String? turnParticipantId, int turnNo, DateTime? turnDeadlineAt, List<SiegeCoord> reachable, SiegeLastMove? lastMove, SiegeLastMiss? lastMiss
});


$SiegeBoardCopyWith<$Res> get board;$SiegeLastMoveCopyWith<$Res>? get lastMove;$SiegeLastMissCopyWith<$Res>? get lastMiss;

}
/// @nodoc
class _$SiegeRoundCopyWithImpl<$Res>
    implements $SiegeRoundCopyWith<$Res> {
  _$SiegeRoundCopyWithImpl(this._self, this._then);

  final SiegeRound _self;
  final $Res Function(SiegeRound) _then;

/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roundNo = null,Object? board = null,Object? firstMoverId = null,Object? phase = null,Object? closedBy = null,Object? positions = null,Object? paths = null,Object? usedNames = null,Object? turnParticipantId = freezed,Object? turnNo = null,Object? turnDeadlineAt = freezed,Object? reachable = null,Object? lastMove = freezed,Object? lastMiss = freezed,}) {
  return _then(_self.copyWith(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,board: null == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as SiegeBoard,firstMoverId: null == firstMoverId ? _self.firstMoverId : firstMoverId // ignore: cast_nullable_to_non_nullable
as String,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SiegePhase,closedBy: null == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as List<String?>,positions: null == positions ? _self.positions : positions // ignore: cast_nullable_to_non_nullable
as Map<String, SiegeCoord>,paths: null == paths ? _self.paths : paths // ignore: cast_nullable_to_non_nullable
as Map<String, List<SiegeCoord>>,usedNames: null == usedNames ? _self.usedNames : usedNames // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,turnParticipantId: freezed == turnParticipantId ? _self.turnParticipantId : turnParticipantId // ignore: cast_nullable_to_non_nullable
as String?,turnNo: null == turnNo ? _self.turnNo : turnNo // ignore: cast_nullable_to_non_nullable
as int,turnDeadlineAt: freezed == turnDeadlineAt ? _self.turnDeadlineAt : turnDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reachable: null == reachable ? _self.reachable : reachable // ignore: cast_nullable_to_non_nullable
as List<SiegeCoord>,lastMove: freezed == lastMove ? _self.lastMove : lastMove // ignore: cast_nullable_to_non_nullable
as SiegeLastMove?,lastMiss: freezed == lastMiss ? _self.lastMiss : lastMiss // ignore: cast_nullable_to_non_nullable
as SiegeLastMiss?,
  ));
}
/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeBoardCopyWith<$Res> get board {
  
  return $SiegeBoardCopyWith<$Res>(_self.board, (value) {
    return _then(_self.copyWith(board: value));
  });
}/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeLastMoveCopyWith<$Res>? get lastMove {
    if (_self.lastMove == null) {
    return null;
  }

  return $SiegeLastMoveCopyWith<$Res>(_self.lastMove!, (value) {
    return _then(_self.copyWith(lastMove: value));
  });
}/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeLastMissCopyWith<$Res>? get lastMiss {
    if (_self.lastMiss == null) {
    return null;
  }

  return $SiegeLastMissCopyWith<$Res>(_self.lastMiss!, (value) {
    return _then(_self.copyWith(lastMiss: value));
  });
}
}


/// Adds pattern-matching-related methods to [SiegeRound].
extension SiegeRoundPatterns on SiegeRound {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiegeRound value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiegeRound() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiegeRound value)  $default,){
final _that = this;
switch (_that) {
case _SiegeRound():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiegeRound value)?  $default,){
final _that = this;
switch (_that) {
case _SiegeRound() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roundNo,  SiegeBoard board,  String firstMoverId,  SiegePhase phase,  List<String?> closedBy,  Map<String, SiegeCoord> positions,  Map<String, List<SiegeCoord>> paths,  List<EntityRef> usedNames,  String? turnParticipantId,  int turnNo,  DateTime? turnDeadlineAt,  List<SiegeCoord> reachable,  SiegeLastMove? lastMove,  SiegeLastMiss? lastMiss)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiegeRound() when $default != null:
return $default(_that.roundNo,_that.board,_that.firstMoverId,_that.phase,_that.closedBy,_that.positions,_that.paths,_that.usedNames,_that.turnParticipantId,_that.turnNo,_that.turnDeadlineAt,_that.reachable,_that.lastMove,_that.lastMiss);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roundNo,  SiegeBoard board,  String firstMoverId,  SiegePhase phase,  List<String?> closedBy,  Map<String, SiegeCoord> positions,  Map<String, List<SiegeCoord>> paths,  List<EntityRef> usedNames,  String? turnParticipantId,  int turnNo,  DateTime? turnDeadlineAt,  List<SiegeCoord> reachable,  SiegeLastMove? lastMove,  SiegeLastMiss? lastMiss)  $default,) {final _that = this;
switch (_that) {
case _SiegeRound():
return $default(_that.roundNo,_that.board,_that.firstMoverId,_that.phase,_that.closedBy,_that.positions,_that.paths,_that.usedNames,_that.turnParticipantId,_that.turnNo,_that.turnDeadlineAt,_that.reachable,_that.lastMove,_that.lastMiss);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roundNo,  SiegeBoard board,  String firstMoverId,  SiegePhase phase,  List<String?> closedBy,  Map<String, SiegeCoord> positions,  Map<String, List<SiegeCoord>> paths,  List<EntityRef> usedNames,  String? turnParticipantId,  int turnNo,  DateTime? turnDeadlineAt,  List<SiegeCoord> reachable,  SiegeLastMove? lastMove,  SiegeLastMiss? lastMiss)?  $default,) {final _that = this;
switch (_that) {
case _SiegeRound() when $default != null:
return $default(_that.roundNo,_that.board,_that.firstMoverId,_that.phase,_that.closedBy,_that.positions,_that.paths,_that.usedNames,_that.turnParticipantId,_that.turnNo,_that.turnDeadlineAt,_that.reachable,_that.lastMove,_that.lastMiss);case _:
  return null;

}
}

}

/// @nodoc


class _SiegeRound extends SiegeRound {
  const _SiegeRound({required this.roundNo, required this.board, required this.firstMoverId, this.phase = SiegePhase.playing, required final  List<String?> closedBy, required final  Map<String, SiegeCoord> positions, required final  Map<String, List<SiegeCoord>> paths, final  List<EntityRef> usedNames = const <EntityRef>[], this.turnParticipantId, this.turnNo = 0, this.turnDeadlineAt, final  List<SiegeCoord> reachable = const <SiegeCoord>[], this.lastMove, this.lastMiss}): _closedBy = closedBy,_positions = positions,_paths = paths,_usedNames = usedNames,_reachable = reachable,super._();
  

@override final  int roundNo;
@override final  SiegeBoard board;
@override final  String firstMoverId;
@override@JsonKey() final  SiegePhase phase;
/// Length `size * size`: `'OPEN'`, a `participantId` who moved off the cell, or `null` (burnt).
 final  List<String?> _closedBy;
/// Length `size * size`: `'OPEN'`, a `participantId` who moved off the cell, or `null` (burnt).
@override List<String?> get closedBy {
  if (_closedBy is EqualUnmodifiableListView) return _closedBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_closedBy);
}

 final  Map<String, SiegeCoord> _positions;
@override Map<String, SiegeCoord> get positions {
  if (_positions is EqualUnmodifiableMapView) return _positions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_positions);
}

 final  Map<String, List<SiegeCoord>> _paths;
@override Map<String, List<SiegeCoord>> get paths {
  if (_paths is EqualUnmodifiableMapView) return _paths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_paths);
}

 final  List<EntityRef> _usedNames;
@override@JsonKey() List<EntityRef> get usedNames {
  if (_usedNames is EqualUnmodifiableListView) return _usedNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_usedNames);
}

@override final  String? turnParticipantId;
@override@JsonKey() final  int turnNo;
@override final  DateTime? turnDeadlineAt;
 final  List<SiegeCoord> _reachable;
@override@JsonKey() List<SiegeCoord> get reachable {
  if (_reachable is EqualUnmodifiableListView) return _reachable;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reachable);
}

@override final  SiegeLastMove? lastMove;
@override final  SiegeLastMiss? lastMiss;

/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiegeRoundCopyWith<_SiegeRound> get copyWith => __$SiegeRoundCopyWithImpl<_SiegeRound>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiegeRound&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.board, board) || other.board == board)&&(identical(other.firstMoverId, firstMoverId) || other.firstMoverId == firstMoverId)&&(identical(other.phase, phase) || other.phase == phase)&&const DeepCollectionEquality().equals(other._closedBy, _closedBy)&&const DeepCollectionEquality().equals(other._positions, _positions)&&const DeepCollectionEquality().equals(other._paths, _paths)&&const DeepCollectionEquality().equals(other._usedNames, _usedNames)&&(identical(other.turnParticipantId, turnParticipantId) || other.turnParticipantId == turnParticipantId)&&(identical(other.turnNo, turnNo) || other.turnNo == turnNo)&&(identical(other.turnDeadlineAt, turnDeadlineAt) || other.turnDeadlineAt == turnDeadlineAt)&&const DeepCollectionEquality().equals(other._reachable, _reachable)&&(identical(other.lastMove, lastMove) || other.lastMove == lastMove)&&(identical(other.lastMiss, lastMiss) || other.lastMiss == lastMiss));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,board,firstMoverId,phase,const DeepCollectionEquality().hash(_closedBy),const DeepCollectionEquality().hash(_positions),const DeepCollectionEquality().hash(_paths),const DeepCollectionEquality().hash(_usedNames),turnParticipantId,turnNo,turnDeadlineAt,const DeepCollectionEquality().hash(_reachable),lastMove,lastMiss);

@override
String toString() {
  return 'SiegeRound(roundNo: $roundNo, board: $board, firstMoverId: $firstMoverId, phase: $phase, closedBy: $closedBy, positions: $positions, paths: $paths, usedNames: $usedNames, turnParticipantId: $turnParticipantId, turnNo: $turnNo, turnDeadlineAt: $turnDeadlineAt, reachable: $reachable, lastMove: $lastMove, lastMiss: $lastMiss)';
}


}

/// @nodoc
abstract mixin class _$SiegeRoundCopyWith<$Res> implements $SiegeRoundCopyWith<$Res> {
  factory _$SiegeRoundCopyWith(_SiegeRound value, $Res Function(_SiegeRound) _then) = __$SiegeRoundCopyWithImpl;
@override @useResult
$Res call({
 int roundNo, SiegeBoard board, String firstMoverId, SiegePhase phase, List<String?> closedBy, Map<String, SiegeCoord> positions, Map<String, List<SiegeCoord>> paths, List<EntityRef> usedNames, String? turnParticipantId, int turnNo, DateTime? turnDeadlineAt, List<SiegeCoord> reachable, SiegeLastMove? lastMove, SiegeLastMiss? lastMiss
});


@override $SiegeBoardCopyWith<$Res> get board;@override $SiegeLastMoveCopyWith<$Res>? get lastMove;@override $SiegeLastMissCopyWith<$Res>? get lastMiss;

}
/// @nodoc
class __$SiegeRoundCopyWithImpl<$Res>
    implements _$SiegeRoundCopyWith<$Res> {
  __$SiegeRoundCopyWithImpl(this._self, this._then);

  final _SiegeRound _self;
  final $Res Function(_SiegeRound) _then;

/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roundNo = null,Object? board = null,Object? firstMoverId = null,Object? phase = null,Object? closedBy = null,Object? positions = null,Object? paths = null,Object? usedNames = null,Object? turnParticipantId = freezed,Object? turnNo = null,Object? turnDeadlineAt = freezed,Object? reachable = null,Object? lastMove = freezed,Object? lastMiss = freezed,}) {
  return _then(_SiegeRound(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,board: null == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as SiegeBoard,firstMoverId: null == firstMoverId ? _self.firstMoverId : firstMoverId // ignore: cast_nullable_to_non_nullable
as String,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SiegePhase,closedBy: null == closedBy ? _self._closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as List<String?>,positions: null == positions ? _self._positions : positions // ignore: cast_nullable_to_non_nullable
as Map<String, SiegeCoord>,paths: null == paths ? _self._paths : paths // ignore: cast_nullable_to_non_nullable
as Map<String, List<SiegeCoord>>,usedNames: null == usedNames ? _self._usedNames : usedNames // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,turnParticipantId: freezed == turnParticipantId ? _self.turnParticipantId : turnParticipantId // ignore: cast_nullable_to_non_nullable
as String?,turnNo: null == turnNo ? _self.turnNo : turnNo // ignore: cast_nullable_to_non_nullable
as int,turnDeadlineAt: freezed == turnDeadlineAt ? _self.turnDeadlineAt : turnDeadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reachable: null == reachable ? _self._reachable : reachable // ignore: cast_nullable_to_non_nullable
as List<SiegeCoord>,lastMove: freezed == lastMove ? _self.lastMove : lastMove // ignore: cast_nullable_to_non_nullable
as SiegeLastMove?,lastMiss: freezed == lastMiss ? _self.lastMiss : lastMiss // ignore: cast_nullable_to_non_nullable
as SiegeLastMiss?,
  ));
}

/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeBoardCopyWith<$Res> get board {
  
  return $SiegeBoardCopyWith<$Res>(_self.board, (value) {
    return _then(_self.copyWith(board: value));
  });
}/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeLastMoveCopyWith<$Res>? get lastMove {
    if (_self.lastMove == null) {
    return null;
  }

  return $SiegeLastMoveCopyWith<$Res>(_self.lastMove!, (value) {
    return _then(_self.copyWith(lastMove: value));
  });
}/// Create a copy of SiegeRound
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeLastMissCopyWith<$Res>? get lastMiss {
    if (_self.lastMiss == null) {
    return null;
  }

  return $SiegeLastMissCopyWith<$Res>(_self.lastMiss!, (value) {
    return _then(_self.copyWith(lastMiss: value));
  });
}
}

// dart format on
