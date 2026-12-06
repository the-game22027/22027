// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'matches_hub_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchesHubState {

 int get selectedDayOffset; int get totalPoints; List<HubCompetition> get competitions; List<HubMatch> get dayMatches; Map<String, HubOwnPrediction> get ownPredictions;/// When the server sent the week; locks and countdowns are read against it.
 DateTime get serverTime; bool get isShowingSavedToast;
/// Create a copy of MatchesHubState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchesHubStateCopyWith<MatchesHubState> get copyWith => _$MatchesHubStateCopyWithImpl<MatchesHubState>(this as MatchesHubState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchesHubState&&(identical(other.selectedDayOffset, selectedDayOffset) || other.selectedDayOffset == selectedDayOffset)&&(identical(other.totalPoints, totalPoints) || other.totalPoints == totalPoints)&&const DeepCollectionEquality().equals(other.competitions, competitions)&&const DeepCollectionEquality().equals(other.dayMatches, dayMatches)&&const DeepCollectionEquality().equals(other.ownPredictions, ownPredictions)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.isShowingSavedToast, isShowingSavedToast) || other.isShowingSavedToast == isShowingSavedToast));
}


@override
int get hashCode => Object.hash(runtimeType,selectedDayOffset,totalPoints,const DeepCollectionEquality().hash(competitions),const DeepCollectionEquality().hash(dayMatches),const DeepCollectionEquality().hash(ownPredictions),serverTime,isShowingSavedToast);

@override
String toString() {
  return 'MatchesHubState(selectedDayOffset: $selectedDayOffset, totalPoints: $totalPoints, competitions: $competitions, dayMatches: $dayMatches, ownPredictions: $ownPredictions, serverTime: $serverTime, isShowingSavedToast: $isShowingSavedToast)';
}


}

/// @nodoc
abstract mixin class $MatchesHubStateCopyWith<$Res>  {
  factory $MatchesHubStateCopyWith(MatchesHubState value, $Res Function(MatchesHubState) _then) = _$MatchesHubStateCopyWithImpl;
@useResult
$Res call({
 int selectedDayOffset, int totalPoints, List<HubCompetition> competitions, List<HubMatch> dayMatches, Map<String, HubOwnPrediction> ownPredictions, DateTime serverTime, bool isShowingSavedToast
});




}
/// @nodoc
class _$MatchesHubStateCopyWithImpl<$Res>
    implements $MatchesHubStateCopyWith<$Res> {
  _$MatchesHubStateCopyWithImpl(this._self, this._then);

  final MatchesHubState _self;
  final $Res Function(MatchesHubState) _then;

/// Create a copy of MatchesHubState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selectedDayOffset = null,Object? totalPoints = null,Object? competitions = null,Object? dayMatches = null,Object? ownPredictions = null,Object? serverTime = null,Object? isShowingSavedToast = null,}) {
  return _then(_self.copyWith(
selectedDayOffset: null == selectedDayOffset ? _self.selectedDayOffset : selectedDayOffset // ignore: cast_nullable_to_non_nullable
as int,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as int,competitions: null == competitions ? _self.competitions : competitions // ignore: cast_nullable_to_non_nullable
as List<HubCompetition>,dayMatches: null == dayMatches ? _self.dayMatches : dayMatches // ignore: cast_nullable_to_non_nullable
as List<HubMatch>,ownPredictions: null == ownPredictions ? _self.ownPredictions : ownPredictions // ignore: cast_nullable_to_non_nullable
as Map<String, HubOwnPrediction>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,isShowingSavedToast: null == isShowingSavedToast ? _self.isShowingSavedToast : isShowingSavedToast // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchesHubState].
extension MatchesHubStatePatterns on MatchesHubState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchesHubState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchesHubState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchesHubState value)  $default,){
final _that = this;
switch (_that) {
case _MatchesHubState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchesHubState value)?  $default,){
final _that = this;
switch (_that) {
case _MatchesHubState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int selectedDayOffset,  int totalPoints,  List<HubCompetition> competitions,  List<HubMatch> dayMatches,  Map<String, HubOwnPrediction> ownPredictions,  DateTime serverTime,  bool isShowingSavedToast)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchesHubState() when $default != null:
return $default(_that.selectedDayOffset,_that.totalPoints,_that.competitions,_that.dayMatches,_that.ownPredictions,_that.serverTime,_that.isShowingSavedToast);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int selectedDayOffset,  int totalPoints,  List<HubCompetition> competitions,  List<HubMatch> dayMatches,  Map<String, HubOwnPrediction> ownPredictions,  DateTime serverTime,  bool isShowingSavedToast)  $default,) {final _that = this;
switch (_that) {
case _MatchesHubState():
return $default(_that.selectedDayOffset,_that.totalPoints,_that.competitions,_that.dayMatches,_that.ownPredictions,_that.serverTime,_that.isShowingSavedToast);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int selectedDayOffset,  int totalPoints,  List<HubCompetition> competitions,  List<HubMatch> dayMatches,  Map<String, HubOwnPrediction> ownPredictions,  DateTime serverTime,  bool isShowingSavedToast)?  $default,) {final _that = this;
switch (_that) {
case _MatchesHubState() when $default != null:
return $default(_that.selectedDayOffset,_that.totalPoints,_that.competitions,_that.dayMatches,_that.ownPredictions,_that.serverTime,_that.isShowingSavedToast);case _:
  return null;

}
}

}

/// @nodoc


class _MatchesHubState extends MatchesHubState {
  const _MatchesHubState({required this.selectedDayOffset, required this.totalPoints, required final  List<HubCompetition> competitions, required final  List<HubMatch> dayMatches, required final  Map<String, HubOwnPrediction> ownPredictions, required this.serverTime, this.isShowingSavedToast = false}): _competitions = competitions,_dayMatches = dayMatches,_ownPredictions = ownPredictions,super._();
  

@override final  int selectedDayOffset;
@override final  int totalPoints;
 final  List<HubCompetition> _competitions;
@override List<HubCompetition> get competitions {
  if (_competitions is EqualUnmodifiableListView) return _competitions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_competitions);
}

 final  List<HubMatch> _dayMatches;
@override List<HubMatch> get dayMatches {
  if (_dayMatches is EqualUnmodifiableListView) return _dayMatches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dayMatches);
}

 final  Map<String, HubOwnPrediction> _ownPredictions;
@override Map<String, HubOwnPrediction> get ownPredictions {
  if (_ownPredictions is EqualUnmodifiableMapView) return _ownPredictions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ownPredictions);
}

/// When the server sent the week; locks and countdowns are read against it.
@override final  DateTime serverTime;
@override@JsonKey() final  bool isShowingSavedToast;

/// Create a copy of MatchesHubState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchesHubStateCopyWith<_MatchesHubState> get copyWith => __$MatchesHubStateCopyWithImpl<_MatchesHubState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchesHubState&&(identical(other.selectedDayOffset, selectedDayOffset) || other.selectedDayOffset == selectedDayOffset)&&(identical(other.totalPoints, totalPoints) || other.totalPoints == totalPoints)&&const DeepCollectionEquality().equals(other._competitions, _competitions)&&const DeepCollectionEquality().equals(other._dayMatches, _dayMatches)&&const DeepCollectionEquality().equals(other._ownPredictions, _ownPredictions)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.isShowingSavedToast, isShowingSavedToast) || other.isShowingSavedToast == isShowingSavedToast));
}


@override
int get hashCode => Object.hash(runtimeType,selectedDayOffset,totalPoints,const DeepCollectionEquality().hash(_competitions),const DeepCollectionEquality().hash(_dayMatches),const DeepCollectionEquality().hash(_ownPredictions),serverTime,isShowingSavedToast);

@override
String toString() {
  return 'MatchesHubState(selectedDayOffset: $selectedDayOffset, totalPoints: $totalPoints, competitions: $competitions, dayMatches: $dayMatches, ownPredictions: $ownPredictions, serverTime: $serverTime, isShowingSavedToast: $isShowingSavedToast)';
}


}

/// @nodoc
abstract mixin class _$MatchesHubStateCopyWith<$Res> implements $MatchesHubStateCopyWith<$Res> {
  factory _$MatchesHubStateCopyWith(_MatchesHubState value, $Res Function(_MatchesHubState) _then) = __$MatchesHubStateCopyWithImpl;
@override @useResult
$Res call({
 int selectedDayOffset, int totalPoints, List<HubCompetition> competitions, List<HubMatch> dayMatches, Map<String, HubOwnPrediction> ownPredictions, DateTime serverTime, bool isShowingSavedToast
});




}
/// @nodoc
class __$MatchesHubStateCopyWithImpl<$Res>
    implements _$MatchesHubStateCopyWith<$Res> {
  __$MatchesHubStateCopyWithImpl(this._self, this._then);

  final _MatchesHubState _self;
  final $Res Function(_MatchesHubState) _then;

/// Create a copy of MatchesHubState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedDayOffset = null,Object? totalPoints = null,Object? competitions = null,Object? dayMatches = null,Object? ownPredictions = null,Object? serverTime = null,Object? isShowingSavedToast = null,}) {
  return _then(_MatchesHubState(
selectedDayOffset: null == selectedDayOffset ? _self.selectedDayOffset : selectedDayOffset // ignore: cast_nullable_to_non_nullable
as int,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as int,competitions: null == competitions ? _self._competitions : competitions // ignore: cast_nullable_to_non_nullable
as List<HubCompetition>,dayMatches: null == dayMatches ? _self._dayMatches : dayMatches // ignore: cast_nullable_to_non_nullable
as List<HubMatch>,ownPredictions: null == ownPredictions ? _self._ownPredictions : ownPredictions // ignore: cast_nullable_to_non_nullable
as Map<String, HubOwnPrediction>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,isShowingSavedToast: null == isShowingSavedToast ? _self.isShowingSavedToast : isShowingSavedToast // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
