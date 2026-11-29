// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchCompetition {

 String get id; String get name; String get code;
/// Create a copy of MatchCompetition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchCompetitionCopyWith<MatchCompetition> get copyWith => _$MatchCompetitionCopyWithImpl<MatchCompetition>(this as MatchCompetition, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchCompetition&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,code);

@override
String toString() {
  return 'MatchCompetition(id: $id, name: $name, code: $code)';
}


}

/// @nodoc
abstract mixin class $MatchCompetitionCopyWith<$Res>  {
  factory $MatchCompetitionCopyWith(MatchCompetition value, $Res Function(MatchCompetition) _then) = _$MatchCompetitionCopyWithImpl;
@useResult
$Res call({
 String id, String name, String code
});




}
/// @nodoc
class _$MatchCompetitionCopyWithImpl<$Res>
    implements $MatchCompetitionCopyWith<$Res> {
  _$MatchCompetitionCopyWithImpl(this._self, this._then);

  final MatchCompetition _self;
  final $Res Function(MatchCompetition) _then;

/// Create a copy of MatchCompetition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchCompetition].
extension MatchCompetitionPatterns on MatchCompetition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchCompetition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchCompetition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchCompetition value)  $default,){
final _that = this;
switch (_that) {
case _MatchCompetition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchCompetition value)?  $default,){
final _that = this;
switch (_that) {
case _MatchCompetition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String code)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchCompetition() when $default != null:
return $default(_that.id,_that.name,_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String code)  $default,) {final _that = this;
switch (_that) {
case _MatchCompetition():
return $default(_that.id,_that.name,_that.code);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String code)?  $default,) {final _that = this;
switch (_that) {
case _MatchCompetition() when $default != null:
return $default(_that.id,_that.name,_that.code);case _:
  return null;

}
}

}

/// @nodoc


class _MatchCompetition implements MatchCompetition {
  const _MatchCompetition({required this.id, required this.name, required this.code});
  

@override final  String id;
@override final  String name;
@override final  String code;

/// Create a copy of MatchCompetition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchCompetitionCopyWith<_MatchCompetition> get copyWith => __$MatchCompetitionCopyWithImpl<_MatchCompetition>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchCompetition&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,code);

@override
String toString() {
  return 'MatchCompetition(id: $id, name: $name, code: $code)';
}


}

/// @nodoc
abstract mixin class _$MatchCompetitionCopyWith<$Res> implements $MatchCompetitionCopyWith<$Res> {
  factory _$MatchCompetitionCopyWith(_MatchCompetition value, $Res Function(_MatchCompetition) _then) = __$MatchCompetitionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String code
});




}
/// @nodoc
class __$MatchCompetitionCopyWithImpl<$Res>
    implements _$MatchCompetitionCopyWith<$Res> {
  __$MatchCompetitionCopyWithImpl(this._self, this._then);

  final _MatchCompetition _self;
  final $Res Function(_MatchCompetition) _then;

/// Create a copy of MatchCompetition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = null,}) {
  return _then(_MatchCompetition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$MatchSummary {

 String get id; MatchCompetition get competition; FootballTeam get homeTeam; FootballTeam get awayTeam; DateTime get kickoffAt; MatchStatus get status;/// Decided by the server (kickoff lock, status). The app never computes it from the clock.
 bool get isPredictable; String? get roundLabel; MatchScore? get score;
/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchSummaryCopyWith<MatchSummary> get copyWith => _$MatchSummaryCopyWithImpl<MatchSummary>(this as MatchSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.competition, competition) || other.competition == competition)&&(identical(other.homeTeam, homeTeam) || other.homeTeam == homeTeam)&&(identical(other.awayTeam, awayTeam) || other.awayTeam == awayTeam)&&(identical(other.kickoffAt, kickoffAt) || other.kickoffAt == kickoffAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.isPredictable, isPredictable) || other.isPredictable == isPredictable)&&(identical(other.roundLabel, roundLabel) || other.roundLabel == roundLabel)&&(identical(other.score, score) || other.score == score));
}


@override
int get hashCode => Object.hash(runtimeType,id,competition,homeTeam,awayTeam,kickoffAt,status,isPredictable,roundLabel,score);

@override
String toString() {
  return 'MatchSummary(id: $id, competition: $competition, homeTeam: $homeTeam, awayTeam: $awayTeam, kickoffAt: $kickoffAt, status: $status, isPredictable: $isPredictable, roundLabel: $roundLabel, score: $score)';
}


}

/// @nodoc
abstract mixin class $MatchSummaryCopyWith<$Res>  {
  factory $MatchSummaryCopyWith(MatchSummary value, $Res Function(MatchSummary) _then) = _$MatchSummaryCopyWithImpl;
@useResult
$Res call({
 String id, MatchCompetition competition, FootballTeam homeTeam, FootballTeam awayTeam, DateTime kickoffAt, MatchStatus status, bool isPredictable, String? roundLabel, MatchScore? score
});


$MatchCompetitionCopyWith<$Res> get competition;$FootballTeamCopyWith<$Res> get homeTeam;$FootballTeamCopyWith<$Res> get awayTeam;$MatchScoreCopyWith<$Res>? get score;

}
/// @nodoc
class _$MatchSummaryCopyWithImpl<$Res>
    implements $MatchSummaryCopyWith<$Res> {
  _$MatchSummaryCopyWithImpl(this._self, this._then);

  final MatchSummary _self;
  final $Res Function(MatchSummary) _then;

/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? competition = null,Object? homeTeam = null,Object? awayTeam = null,Object? kickoffAt = null,Object? status = null,Object? isPredictable = null,Object? roundLabel = freezed,Object? score = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,competition: null == competition ? _self.competition : competition // ignore: cast_nullable_to_non_nullable
as MatchCompetition,homeTeam: null == homeTeam ? _self.homeTeam : homeTeam // ignore: cast_nullable_to_non_nullable
as FootballTeam,awayTeam: null == awayTeam ? _self.awayTeam : awayTeam // ignore: cast_nullable_to_non_nullable
as FootballTeam,kickoffAt: null == kickoffAt ? _self.kickoffAt : kickoffAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus,isPredictable: null == isPredictable ? _self.isPredictable : isPredictable // ignore: cast_nullable_to_non_nullable
as bool,roundLabel: freezed == roundLabel ? _self.roundLabel : roundLabel // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as MatchScore?,
  ));
}
/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchCompetitionCopyWith<$Res> get competition {
  
  return $MatchCompetitionCopyWith<$Res>(_self.competition, (value) {
    return _then(_self.copyWith(competition: value));
  });
}/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FootballTeamCopyWith<$Res> get homeTeam {
  
  return $FootballTeamCopyWith<$Res>(_self.homeTeam, (value) {
    return _then(_self.copyWith(homeTeam: value));
  });
}/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FootballTeamCopyWith<$Res> get awayTeam {
  
  return $FootballTeamCopyWith<$Res>(_self.awayTeam, (value) {
    return _then(_self.copyWith(awayTeam: value));
  });
}/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchScoreCopyWith<$Res>? get score {
    if (_self.score == null) {
    return null;
  }

  return $MatchScoreCopyWith<$Res>(_self.score!, (value) {
    return _then(_self.copyWith(score: value));
  });
}
}


/// Adds pattern-matching-related methods to [MatchSummary].
extension MatchSummaryPatterns on MatchSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchSummary value)  $default,){
final _that = this;
switch (_that) {
case _MatchSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchSummary value)?  $default,){
final _that = this;
switch (_that) {
case _MatchSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MatchCompetition competition,  FootballTeam homeTeam,  FootballTeam awayTeam,  DateTime kickoffAt,  MatchStatus status,  bool isPredictable,  String? roundLabel,  MatchScore? score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchSummary() when $default != null:
return $default(_that.id,_that.competition,_that.homeTeam,_that.awayTeam,_that.kickoffAt,_that.status,_that.isPredictable,_that.roundLabel,_that.score);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MatchCompetition competition,  FootballTeam homeTeam,  FootballTeam awayTeam,  DateTime kickoffAt,  MatchStatus status,  bool isPredictable,  String? roundLabel,  MatchScore? score)  $default,) {final _that = this;
switch (_that) {
case _MatchSummary():
return $default(_that.id,_that.competition,_that.homeTeam,_that.awayTeam,_that.kickoffAt,_that.status,_that.isPredictable,_that.roundLabel,_that.score);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MatchCompetition competition,  FootballTeam homeTeam,  FootballTeam awayTeam,  DateTime kickoffAt,  MatchStatus status,  bool isPredictable,  String? roundLabel,  MatchScore? score)?  $default,) {final _that = this;
switch (_that) {
case _MatchSummary() when $default != null:
return $default(_that.id,_that.competition,_that.homeTeam,_that.awayTeam,_that.kickoffAt,_that.status,_that.isPredictable,_that.roundLabel,_that.score);case _:
  return null;

}
}

}

/// @nodoc


class _MatchSummary implements MatchSummary {
  const _MatchSummary({required this.id, required this.competition, required this.homeTeam, required this.awayTeam, required this.kickoffAt, required this.status, required this.isPredictable, this.roundLabel, this.score});
  

@override final  String id;
@override final  MatchCompetition competition;
@override final  FootballTeam homeTeam;
@override final  FootballTeam awayTeam;
@override final  DateTime kickoffAt;
@override final  MatchStatus status;
/// Decided by the server (kickoff lock, status). The app never computes it from the clock.
@override final  bool isPredictable;
@override final  String? roundLabel;
@override final  MatchScore? score;

/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchSummaryCopyWith<_MatchSummary> get copyWith => __$MatchSummaryCopyWithImpl<_MatchSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.competition, competition) || other.competition == competition)&&(identical(other.homeTeam, homeTeam) || other.homeTeam == homeTeam)&&(identical(other.awayTeam, awayTeam) || other.awayTeam == awayTeam)&&(identical(other.kickoffAt, kickoffAt) || other.kickoffAt == kickoffAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.isPredictable, isPredictable) || other.isPredictable == isPredictable)&&(identical(other.roundLabel, roundLabel) || other.roundLabel == roundLabel)&&(identical(other.score, score) || other.score == score));
}


@override
int get hashCode => Object.hash(runtimeType,id,competition,homeTeam,awayTeam,kickoffAt,status,isPredictable,roundLabel,score);

@override
String toString() {
  return 'MatchSummary(id: $id, competition: $competition, homeTeam: $homeTeam, awayTeam: $awayTeam, kickoffAt: $kickoffAt, status: $status, isPredictable: $isPredictable, roundLabel: $roundLabel, score: $score)';
}


}

/// @nodoc
abstract mixin class _$MatchSummaryCopyWith<$Res> implements $MatchSummaryCopyWith<$Res> {
  factory _$MatchSummaryCopyWith(_MatchSummary value, $Res Function(_MatchSummary) _then) = __$MatchSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, MatchCompetition competition, FootballTeam homeTeam, FootballTeam awayTeam, DateTime kickoffAt, MatchStatus status, bool isPredictable, String? roundLabel, MatchScore? score
});


@override $MatchCompetitionCopyWith<$Res> get competition;@override $FootballTeamCopyWith<$Res> get homeTeam;@override $FootballTeamCopyWith<$Res> get awayTeam;@override $MatchScoreCopyWith<$Res>? get score;

}
/// @nodoc
class __$MatchSummaryCopyWithImpl<$Res>
    implements _$MatchSummaryCopyWith<$Res> {
  __$MatchSummaryCopyWithImpl(this._self, this._then);

  final _MatchSummary _self;
  final $Res Function(_MatchSummary) _then;

/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? competition = null,Object? homeTeam = null,Object? awayTeam = null,Object? kickoffAt = null,Object? status = null,Object? isPredictable = null,Object? roundLabel = freezed,Object? score = freezed,}) {
  return _then(_MatchSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,competition: null == competition ? _self.competition : competition // ignore: cast_nullable_to_non_nullable
as MatchCompetition,homeTeam: null == homeTeam ? _self.homeTeam : homeTeam // ignore: cast_nullable_to_non_nullable
as FootballTeam,awayTeam: null == awayTeam ? _self.awayTeam : awayTeam // ignore: cast_nullable_to_non_nullable
as FootballTeam,kickoffAt: null == kickoffAt ? _self.kickoffAt : kickoffAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus,isPredictable: null == isPredictable ? _self.isPredictable : isPredictable // ignore: cast_nullable_to_non_nullable
as bool,roundLabel: freezed == roundLabel ? _self.roundLabel : roundLabel // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as MatchScore?,
  ));
}

/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchCompetitionCopyWith<$Res> get competition {
  
  return $MatchCompetitionCopyWith<$Res>(_self.competition, (value) {
    return _then(_self.copyWith(competition: value));
  });
}/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FootballTeamCopyWith<$Res> get homeTeam {
  
  return $FootballTeamCopyWith<$Res>(_self.homeTeam, (value) {
    return _then(_self.copyWith(homeTeam: value));
  });
}/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FootballTeamCopyWith<$Res> get awayTeam {
  
  return $FootballTeamCopyWith<$Res>(_self.awayTeam, (value) {
    return _then(_self.copyWith(awayTeam: value));
  });
}/// Create a copy of MatchSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchScoreCopyWith<$Res>? get score {
    if (_self.score == null) {
    return null;
  }

  return $MatchScoreCopyWith<$Res>(_self.score!, (value) {
    return _then(_self.copyWith(score: value));
  });
}
}

// dart format on
