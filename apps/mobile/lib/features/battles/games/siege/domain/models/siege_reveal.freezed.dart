// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'siege_reveal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SiegeReveal {

 int get roundNo; SiegeOutcome get outcome; String? get trappedId; List<String?> get closedBy; Map<String, List<SiegeCoord>> get paths;/// Up to `revealAnswersPerCell` right names per burnt cell index when `revealAnswersAtEnd` is on.
 Map<int, List<String>> get answers; List<String> get winnerIds; Map<String, int> get pointsByParticipant;
/// Create a copy of SiegeReveal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiegeRevealCopyWith<SiegeReveal> get copyWith => _$SiegeRevealCopyWithImpl<SiegeReveal>(this as SiegeReveal, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiegeReveal&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.trappedId, trappedId) || other.trappedId == trappedId)&&const DeepCollectionEquality().equals(other.closedBy, closedBy)&&const DeepCollectionEquality().equals(other.paths, paths)&&const DeepCollectionEquality().equals(other.answers, answers)&&const DeepCollectionEquality().equals(other.winnerIds, winnerIds)&&const DeepCollectionEquality().equals(other.pointsByParticipant, pointsByParticipant));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,outcome,trappedId,const DeepCollectionEquality().hash(closedBy),const DeepCollectionEquality().hash(paths),const DeepCollectionEquality().hash(answers),const DeepCollectionEquality().hash(winnerIds),const DeepCollectionEquality().hash(pointsByParticipant));

@override
String toString() {
  return 'SiegeReveal(roundNo: $roundNo, outcome: $outcome, trappedId: $trappedId, closedBy: $closedBy, paths: $paths, answers: $answers, winnerIds: $winnerIds, pointsByParticipant: $pointsByParticipant)';
}


}

/// @nodoc
abstract mixin class $SiegeRevealCopyWith<$Res>  {
  factory $SiegeRevealCopyWith(SiegeReveal value, $Res Function(SiegeReveal) _then) = _$SiegeRevealCopyWithImpl;
@useResult
$Res call({
 int roundNo, SiegeOutcome outcome, String? trappedId, List<String?> closedBy, Map<String, List<SiegeCoord>> paths, Map<int, List<String>> answers, List<String> winnerIds, Map<String, int> pointsByParticipant
});




}
/// @nodoc
class _$SiegeRevealCopyWithImpl<$Res>
    implements $SiegeRevealCopyWith<$Res> {
  _$SiegeRevealCopyWithImpl(this._self, this._then);

  final SiegeReveal _self;
  final $Res Function(SiegeReveal) _then;

/// Create a copy of SiegeReveal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roundNo = null,Object? outcome = null,Object? trappedId = freezed,Object? closedBy = null,Object? paths = null,Object? answers = null,Object? winnerIds = null,Object? pointsByParticipant = null,}) {
  return _then(_self.copyWith(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SiegeOutcome,trappedId: freezed == trappedId ? _self.trappedId : trappedId // ignore: cast_nullable_to_non_nullable
as String?,closedBy: null == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as List<String?>,paths: null == paths ? _self.paths : paths // ignore: cast_nullable_to_non_nullable
as Map<String, List<SiegeCoord>>,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as Map<int, List<String>>,winnerIds: null == winnerIds ? _self.winnerIds : winnerIds // ignore: cast_nullable_to_non_nullable
as List<String>,pointsByParticipant: null == pointsByParticipant ? _self.pointsByParticipant : pointsByParticipant // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [SiegeReveal].
extension SiegeRevealPatterns on SiegeReveal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiegeReveal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiegeReveal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiegeReveal value)  $default,){
final _that = this;
switch (_that) {
case _SiegeReveal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiegeReveal value)?  $default,){
final _that = this;
switch (_that) {
case _SiegeReveal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roundNo,  SiegeOutcome outcome,  String? trappedId,  List<String?> closedBy,  Map<String, List<SiegeCoord>> paths,  Map<int, List<String>> answers,  List<String> winnerIds,  Map<String, int> pointsByParticipant)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiegeReveal() when $default != null:
return $default(_that.roundNo,_that.outcome,_that.trappedId,_that.closedBy,_that.paths,_that.answers,_that.winnerIds,_that.pointsByParticipant);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roundNo,  SiegeOutcome outcome,  String? trappedId,  List<String?> closedBy,  Map<String, List<SiegeCoord>> paths,  Map<int, List<String>> answers,  List<String> winnerIds,  Map<String, int> pointsByParticipant)  $default,) {final _that = this;
switch (_that) {
case _SiegeReveal():
return $default(_that.roundNo,_that.outcome,_that.trappedId,_that.closedBy,_that.paths,_that.answers,_that.winnerIds,_that.pointsByParticipant);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roundNo,  SiegeOutcome outcome,  String? trappedId,  List<String?> closedBy,  Map<String, List<SiegeCoord>> paths,  Map<int, List<String>> answers,  List<String> winnerIds,  Map<String, int> pointsByParticipant)?  $default,) {final _that = this;
switch (_that) {
case _SiegeReveal() when $default != null:
return $default(_that.roundNo,_that.outcome,_that.trappedId,_that.closedBy,_that.paths,_that.answers,_that.winnerIds,_that.pointsByParticipant);case _:
  return null;

}
}

}

/// @nodoc


class _SiegeReveal implements SiegeReveal {
  const _SiegeReveal({required this.roundNo, required this.outcome, this.trappedId, required final  List<String?> closedBy, required final  Map<String, List<SiegeCoord>> paths, final  Map<int, List<String>> answers = const <int, List<String>>{}, final  List<String> winnerIds = const <String>[], final  Map<String, int> pointsByParticipant = const <String, int>{}}): _closedBy = closedBy,_paths = paths,_answers = answers,_winnerIds = winnerIds,_pointsByParticipant = pointsByParticipant;
  

@override final  int roundNo;
@override final  SiegeOutcome outcome;
@override final  String? trappedId;
 final  List<String?> _closedBy;
@override List<String?> get closedBy {
  if (_closedBy is EqualUnmodifiableListView) return _closedBy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_closedBy);
}

 final  Map<String, List<SiegeCoord>> _paths;
@override Map<String, List<SiegeCoord>> get paths {
  if (_paths is EqualUnmodifiableMapView) return _paths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_paths);
}

/// Up to `revealAnswersPerCell` right names per burnt cell index when `revealAnswersAtEnd` is on.
 final  Map<int, List<String>> _answers;
/// Up to `revealAnswersPerCell` right names per burnt cell index when `revealAnswersAtEnd` is on.
@override@JsonKey() Map<int, List<String>> get answers {
  if (_answers is EqualUnmodifiableMapView) return _answers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_answers);
}

 final  List<String> _winnerIds;
@override@JsonKey() List<String> get winnerIds {
  if (_winnerIds is EqualUnmodifiableListView) return _winnerIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_winnerIds);
}

 final  Map<String, int> _pointsByParticipant;
@override@JsonKey() Map<String, int> get pointsByParticipant {
  if (_pointsByParticipant is EqualUnmodifiableMapView) return _pointsByParticipant;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pointsByParticipant);
}


/// Create a copy of SiegeReveal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiegeRevealCopyWith<_SiegeReveal> get copyWith => __$SiegeRevealCopyWithImpl<_SiegeReveal>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiegeReveal&&(identical(other.roundNo, roundNo) || other.roundNo == roundNo)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.trappedId, trappedId) || other.trappedId == trappedId)&&const DeepCollectionEquality().equals(other._closedBy, _closedBy)&&const DeepCollectionEquality().equals(other._paths, _paths)&&const DeepCollectionEquality().equals(other._answers, _answers)&&const DeepCollectionEquality().equals(other._winnerIds, _winnerIds)&&const DeepCollectionEquality().equals(other._pointsByParticipant, _pointsByParticipant));
}


@override
int get hashCode => Object.hash(runtimeType,roundNo,outcome,trappedId,const DeepCollectionEquality().hash(_closedBy),const DeepCollectionEquality().hash(_paths),const DeepCollectionEquality().hash(_answers),const DeepCollectionEquality().hash(_winnerIds),const DeepCollectionEquality().hash(_pointsByParticipant));

@override
String toString() {
  return 'SiegeReveal(roundNo: $roundNo, outcome: $outcome, trappedId: $trappedId, closedBy: $closedBy, paths: $paths, answers: $answers, winnerIds: $winnerIds, pointsByParticipant: $pointsByParticipant)';
}


}

/// @nodoc
abstract mixin class _$SiegeRevealCopyWith<$Res> implements $SiegeRevealCopyWith<$Res> {
  factory _$SiegeRevealCopyWith(_SiegeReveal value, $Res Function(_SiegeReveal) _then) = __$SiegeRevealCopyWithImpl;
@override @useResult
$Res call({
 int roundNo, SiegeOutcome outcome, String? trappedId, List<String?> closedBy, Map<String, List<SiegeCoord>> paths, Map<int, List<String>> answers, List<String> winnerIds, Map<String, int> pointsByParticipant
});




}
/// @nodoc
class __$SiegeRevealCopyWithImpl<$Res>
    implements _$SiegeRevealCopyWith<$Res> {
  __$SiegeRevealCopyWithImpl(this._self, this._then);

  final _SiegeReveal _self;
  final $Res Function(_SiegeReveal) _then;

/// Create a copy of SiegeReveal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roundNo = null,Object? outcome = null,Object? trappedId = freezed,Object? closedBy = null,Object? paths = null,Object? answers = null,Object? winnerIds = null,Object? pointsByParticipant = null,}) {
  return _then(_SiegeReveal(
roundNo: null == roundNo ? _self.roundNo : roundNo // ignore: cast_nullable_to_non_nullable
as int,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SiegeOutcome,trappedId: freezed == trappedId ? _self.trappedId : trappedId // ignore: cast_nullable_to_non_nullable
as String?,closedBy: null == closedBy ? _self._closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as List<String?>,paths: null == paths ? _self._paths : paths // ignore: cast_nullable_to_non_nullable
as Map<String, List<SiegeCoord>>,answers: null == answers ? _self._answers : answers // ignore: cast_nullable_to_non_nullable
as Map<int, List<String>>,winnerIds: null == winnerIds ? _self._winnerIds : winnerIds // ignore: cast_nullable_to_non_nullable
as List<String>,pointsByParticipant: null == pointsByParticipant ? _self._pointsByParticipant : pointsByParticipant // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}

// dart format on
