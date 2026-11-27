// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prediction_pick.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PredictionPick {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PredictionPick);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PredictionPick()';
}


}

/// @nodoc
class $PredictionPickCopyWith<$Res>  {
$PredictionPickCopyWith(PredictionPick _, $Res Function(PredictionPick) __);
}


/// Adds pattern-matching-related methods to [PredictionPick].
extension PredictionPickPatterns on PredictionPick {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ExactScorePick value)?  exactScore,TResult Function( ResultPick value)?  result,TResult Function( UnknownPick value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ExactScorePick() when exactScore != null:
return exactScore(_that);case ResultPick() when result != null:
return result(_that);case UnknownPick() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ExactScorePick value)  exactScore,required TResult Function( ResultPick value)  result,required TResult Function( UnknownPick value)  unknown,}){
final _that = this;
switch (_that) {
case ExactScorePick():
return exactScore(_that);case ResultPick():
return result(_that);case UnknownPick():
return unknown(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ExactScorePick value)?  exactScore,TResult? Function( ResultPick value)?  result,TResult? Function( UnknownPick value)?  unknown,}){
final _that = this;
switch (_that) {
case ExactScorePick() when exactScore != null:
return exactScore(_that);case ResultPick() when result != null:
return result(_that);case UnknownPick() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int home,  int away)?  exactScore,TResult Function( MatchOutcome outcome)?  result,TResult Function( String type)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ExactScorePick() when exactScore != null:
return exactScore(_that.home,_that.away);case ResultPick() when result != null:
return result(_that.outcome);case UnknownPick() when unknown != null:
return unknown(_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int home,  int away)  exactScore,required TResult Function( MatchOutcome outcome)  result,required TResult Function( String type)  unknown,}) {final _that = this;
switch (_that) {
case ExactScorePick():
return exactScore(_that.home,_that.away);case ResultPick():
return result(_that.outcome);case UnknownPick():
return unknown(_that.type);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int home,  int away)?  exactScore,TResult? Function( MatchOutcome outcome)?  result,TResult? Function( String type)?  unknown,}) {final _that = this;
switch (_that) {
case ExactScorePick() when exactScore != null:
return exactScore(_that.home,_that.away);case ResultPick() when result != null:
return result(_that.outcome);case UnknownPick() when unknown != null:
return unknown(_that.type);case _:
  return null;

}
}

}

/// @nodoc


class ExactScorePick implements PredictionPick {
  const ExactScorePick({required this.home, required this.away});
  

 final  int home;
 final  int away;

/// Create a copy of PredictionPick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExactScorePickCopyWith<ExactScorePick> get copyWith => _$ExactScorePickCopyWithImpl<ExactScorePick>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExactScorePick&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away));
}


@override
int get hashCode => Object.hash(runtimeType,home,away);

@override
String toString() {
  return 'PredictionPick.exactScore(home: $home, away: $away)';
}


}

/// @nodoc
abstract mixin class $ExactScorePickCopyWith<$Res> implements $PredictionPickCopyWith<$Res> {
  factory $ExactScorePickCopyWith(ExactScorePick value, $Res Function(ExactScorePick) _then) = _$ExactScorePickCopyWithImpl;
@useResult
$Res call({
 int home, int away
});




}
/// @nodoc
class _$ExactScorePickCopyWithImpl<$Res>
    implements $ExactScorePickCopyWith<$Res> {
  _$ExactScorePickCopyWithImpl(this._self, this._then);

  final ExactScorePick _self;
  final $Res Function(ExactScorePick) _then;

/// Create a copy of PredictionPick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? home = null,Object? away = null,}) {
  return _then(ExactScorePick(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as int,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ResultPick implements PredictionPick {
  const ResultPick(this.outcome);
  

 final  MatchOutcome outcome;

/// Create a copy of PredictionPick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResultPickCopyWith<ResultPick> get copyWith => _$ResultPickCopyWithImpl<ResultPick>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultPick&&(identical(other.outcome, outcome) || other.outcome == outcome));
}


@override
int get hashCode => Object.hash(runtimeType,outcome);

@override
String toString() {
  return 'PredictionPick.result(outcome: $outcome)';
}


}

/// @nodoc
abstract mixin class $ResultPickCopyWith<$Res> implements $PredictionPickCopyWith<$Res> {
  factory $ResultPickCopyWith(ResultPick value, $Res Function(ResultPick) _then) = _$ResultPickCopyWithImpl;
@useResult
$Res call({
 MatchOutcome outcome
});




}
/// @nodoc
class _$ResultPickCopyWithImpl<$Res>
    implements $ResultPickCopyWith<$Res> {
  _$ResultPickCopyWithImpl(this._self, this._then);

  final ResultPick _self;
  final $Res Function(ResultPick) _then;

/// Create a copy of PredictionPick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? outcome = null,}) {
  return _then(ResultPick(
null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as MatchOutcome,
  ));
}


}

/// @nodoc


class UnknownPick implements PredictionPick {
  const UnknownPick(this.type);
  

 final  String type;

/// Create a copy of PredictionPick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnknownPickCopyWith<UnknownPick> get copyWith => _$UnknownPickCopyWithImpl<UnknownPick>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownPick&&(identical(other.type, type) || other.type == type));
}


@override
int get hashCode => Object.hash(runtimeType,type);

@override
String toString() {
  return 'PredictionPick.unknown(type: $type)';
}


}

/// @nodoc
abstract mixin class $UnknownPickCopyWith<$Res> implements $PredictionPickCopyWith<$Res> {
  factory $UnknownPickCopyWith(UnknownPick value, $Res Function(UnknownPick) _then) = _$UnknownPickCopyWithImpl;
@useResult
$Res call({
 String type
});




}
/// @nodoc
class _$UnknownPickCopyWithImpl<$Res>
    implements $UnknownPickCopyWith<$Res> {
  _$UnknownPickCopyWithImpl(this._self, this._then);

  final UnknownPick _self;
  final $Res Function(UnknownPick) _then;

/// Create a copy of PredictionPick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,}) {
  return _then(UnknownPick(
null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
