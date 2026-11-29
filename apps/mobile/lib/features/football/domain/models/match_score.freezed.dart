// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_score.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchScore {

 int get home; int get away;/// How a knockout match was decided, for example `PENALTIES`; `null` for regular time.
 String? get decidedBy; PenaltyShootoutScore? get penalties;
/// Create a copy of MatchScore
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchScoreCopyWith<MatchScore> get copyWith => _$MatchScoreCopyWithImpl<MatchScore>(this as MatchScore, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchScore&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away)&&(identical(other.decidedBy, decidedBy) || other.decidedBy == decidedBy)&&(identical(other.penalties, penalties) || other.penalties == penalties));
}


@override
int get hashCode => Object.hash(runtimeType,home,away,decidedBy,penalties);

@override
String toString() {
  return 'MatchScore(home: $home, away: $away, decidedBy: $decidedBy, penalties: $penalties)';
}


}

/// @nodoc
abstract mixin class $MatchScoreCopyWith<$Res>  {
  factory $MatchScoreCopyWith(MatchScore value, $Res Function(MatchScore) _then) = _$MatchScoreCopyWithImpl;
@useResult
$Res call({
 int home, int away, String? decidedBy, PenaltyShootoutScore? penalties
});


$PenaltyShootoutScoreCopyWith<$Res>? get penalties;

}
/// @nodoc
class _$MatchScoreCopyWithImpl<$Res>
    implements $MatchScoreCopyWith<$Res> {
  _$MatchScoreCopyWithImpl(this._self, this._then);

  final MatchScore _self;
  final $Res Function(MatchScore) _then;

/// Create a copy of MatchScore
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? home = null,Object? away = null,Object? decidedBy = freezed,Object? penalties = freezed,}) {
  return _then(_self.copyWith(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as int,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as int,decidedBy: freezed == decidedBy ? _self.decidedBy : decidedBy // ignore: cast_nullable_to_non_nullable
as String?,penalties: freezed == penalties ? _self.penalties : penalties // ignore: cast_nullable_to_non_nullable
as PenaltyShootoutScore?,
  ));
}
/// Create a copy of MatchScore
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PenaltyShootoutScoreCopyWith<$Res>? get penalties {
    if (_self.penalties == null) {
    return null;
  }

  return $PenaltyShootoutScoreCopyWith<$Res>(_self.penalties!, (value) {
    return _then(_self.copyWith(penalties: value));
  });
}
}


/// Adds pattern-matching-related methods to [MatchScore].
extension MatchScorePatterns on MatchScore {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchScore value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchScore() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchScore value)  $default,){
final _that = this;
switch (_that) {
case _MatchScore():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchScore value)?  $default,){
final _that = this;
switch (_that) {
case _MatchScore() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int home,  int away,  String? decidedBy,  PenaltyShootoutScore? penalties)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchScore() when $default != null:
return $default(_that.home,_that.away,_that.decidedBy,_that.penalties);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int home,  int away,  String? decidedBy,  PenaltyShootoutScore? penalties)  $default,) {final _that = this;
switch (_that) {
case _MatchScore():
return $default(_that.home,_that.away,_that.decidedBy,_that.penalties);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int home,  int away,  String? decidedBy,  PenaltyShootoutScore? penalties)?  $default,) {final _that = this;
switch (_that) {
case _MatchScore() when $default != null:
return $default(_that.home,_that.away,_that.decidedBy,_that.penalties);case _:
  return null;

}
}

}

/// @nodoc


class _MatchScore implements MatchScore {
  const _MatchScore({required this.home, required this.away, this.decidedBy, this.penalties});
  

@override final  int home;
@override final  int away;
/// How a knockout match was decided, for example `PENALTIES`; `null` for regular time.
@override final  String? decidedBy;
@override final  PenaltyShootoutScore? penalties;

/// Create a copy of MatchScore
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchScoreCopyWith<_MatchScore> get copyWith => __$MatchScoreCopyWithImpl<_MatchScore>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchScore&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away)&&(identical(other.decidedBy, decidedBy) || other.decidedBy == decidedBy)&&(identical(other.penalties, penalties) || other.penalties == penalties));
}


@override
int get hashCode => Object.hash(runtimeType,home,away,decidedBy,penalties);

@override
String toString() {
  return 'MatchScore(home: $home, away: $away, decidedBy: $decidedBy, penalties: $penalties)';
}


}

/// @nodoc
abstract mixin class _$MatchScoreCopyWith<$Res> implements $MatchScoreCopyWith<$Res> {
  factory _$MatchScoreCopyWith(_MatchScore value, $Res Function(_MatchScore) _then) = __$MatchScoreCopyWithImpl;
@override @useResult
$Res call({
 int home, int away, String? decidedBy, PenaltyShootoutScore? penalties
});


@override $PenaltyShootoutScoreCopyWith<$Res>? get penalties;

}
/// @nodoc
class __$MatchScoreCopyWithImpl<$Res>
    implements _$MatchScoreCopyWith<$Res> {
  __$MatchScoreCopyWithImpl(this._self, this._then);

  final _MatchScore _self;
  final $Res Function(_MatchScore) _then;

/// Create a copy of MatchScore
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? home = null,Object? away = null,Object? decidedBy = freezed,Object? penalties = freezed,}) {
  return _then(_MatchScore(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as int,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as int,decidedBy: freezed == decidedBy ? _self.decidedBy : decidedBy // ignore: cast_nullable_to_non_nullable
as String?,penalties: freezed == penalties ? _self.penalties : penalties // ignore: cast_nullable_to_non_nullable
as PenaltyShootoutScore?,
  ));
}

/// Create a copy of MatchScore
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PenaltyShootoutScoreCopyWith<$Res>? get penalties {
    if (_self.penalties == null) {
    return null;
  }

  return $PenaltyShootoutScoreCopyWith<$Res>(_self.penalties!, (value) {
    return _then(_self.copyWith(penalties: value));
  });
}
}

/// @nodoc
mixin _$PenaltyShootoutScore {

 int get home; int get away;
/// Create a copy of PenaltyShootoutScore
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PenaltyShootoutScoreCopyWith<PenaltyShootoutScore> get copyWith => _$PenaltyShootoutScoreCopyWithImpl<PenaltyShootoutScore>(this as PenaltyShootoutScore, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PenaltyShootoutScore&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away));
}


@override
int get hashCode => Object.hash(runtimeType,home,away);

@override
String toString() {
  return 'PenaltyShootoutScore(home: $home, away: $away)';
}


}

/// @nodoc
abstract mixin class $PenaltyShootoutScoreCopyWith<$Res>  {
  factory $PenaltyShootoutScoreCopyWith(PenaltyShootoutScore value, $Res Function(PenaltyShootoutScore) _then) = _$PenaltyShootoutScoreCopyWithImpl;
@useResult
$Res call({
 int home, int away
});




}
/// @nodoc
class _$PenaltyShootoutScoreCopyWithImpl<$Res>
    implements $PenaltyShootoutScoreCopyWith<$Res> {
  _$PenaltyShootoutScoreCopyWithImpl(this._self, this._then);

  final PenaltyShootoutScore _self;
  final $Res Function(PenaltyShootoutScore) _then;

/// Create a copy of PenaltyShootoutScore
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? home = null,Object? away = null,}) {
  return _then(_self.copyWith(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as int,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PenaltyShootoutScore].
extension PenaltyShootoutScorePatterns on PenaltyShootoutScore {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PenaltyShootoutScore value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PenaltyShootoutScore() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PenaltyShootoutScore value)  $default,){
final _that = this;
switch (_that) {
case _PenaltyShootoutScore():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PenaltyShootoutScore value)?  $default,){
final _that = this;
switch (_that) {
case _PenaltyShootoutScore() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int home,  int away)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PenaltyShootoutScore() when $default != null:
return $default(_that.home,_that.away);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int home,  int away)  $default,) {final _that = this;
switch (_that) {
case _PenaltyShootoutScore():
return $default(_that.home,_that.away);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int home,  int away)?  $default,) {final _that = this;
switch (_that) {
case _PenaltyShootoutScore() when $default != null:
return $default(_that.home,_that.away);case _:
  return null;

}
}

}

/// @nodoc


class _PenaltyShootoutScore implements PenaltyShootoutScore {
  const _PenaltyShootoutScore({required this.home, required this.away});
  

@override final  int home;
@override final  int away;

/// Create a copy of PenaltyShootoutScore
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PenaltyShootoutScoreCopyWith<_PenaltyShootoutScore> get copyWith => __$PenaltyShootoutScoreCopyWithImpl<_PenaltyShootoutScore>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PenaltyShootoutScore&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away));
}


@override
int get hashCode => Object.hash(runtimeType,home,away);

@override
String toString() {
  return 'PenaltyShootoutScore(home: $home, away: $away)';
}


}

/// @nodoc
abstract mixin class _$PenaltyShootoutScoreCopyWith<$Res> implements $PenaltyShootoutScoreCopyWith<$Res> {
  factory _$PenaltyShootoutScoreCopyWith(_PenaltyShootoutScore value, $Res Function(_PenaltyShootoutScore) _then) = __$PenaltyShootoutScoreCopyWithImpl;
@override @useResult
$Res call({
 int home, int away
});




}
/// @nodoc
class __$PenaltyShootoutScoreCopyWithImpl<$Res>
    implements _$PenaltyShootoutScoreCopyWith<$Res> {
  __$PenaltyShootoutScoreCopyWithImpl(this._self, this._then);

  final _PenaltyShootoutScore _self;
  final $Res Function(_PenaltyShootoutScore) _then;

/// Create a copy of PenaltyShootoutScore
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? home = null,Object? away = null,}) {
  return _then(_PenaltyShootoutScore(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as int,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
