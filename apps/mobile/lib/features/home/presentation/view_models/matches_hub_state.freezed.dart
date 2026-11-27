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
mixin _$MatchesDayGroup {

 String get groupKey; String get headerLabel; List<HubMatch> get matches;
/// Create a copy of MatchesDayGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchesDayGroupCopyWith<MatchesDayGroup> get copyWith => _$MatchesDayGroupCopyWithImpl<MatchesDayGroup>(this as MatchesDayGroup, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchesDayGroup&&(identical(other.groupKey, groupKey) || other.groupKey == groupKey)&&(identical(other.headerLabel, headerLabel) || other.headerLabel == headerLabel)&&const DeepCollectionEquality().equals(other.matches, matches));
}


@override
int get hashCode => Object.hash(runtimeType,groupKey,headerLabel,const DeepCollectionEquality().hash(matches));

@override
String toString() {
  return 'MatchesDayGroup(groupKey: $groupKey, headerLabel: $headerLabel, matches: $matches)';
}


}

/// @nodoc
abstract mixin class $MatchesDayGroupCopyWith<$Res>  {
  factory $MatchesDayGroupCopyWith(MatchesDayGroup value, $Res Function(MatchesDayGroup) _then) = _$MatchesDayGroupCopyWithImpl;
@useResult
$Res call({
 String groupKey, String headerLabel, List<HubMatch> matches
});




}
/// @nodoc
class _$MatchesDayGroupCopyWithImpl<$Res>
    implements $MatchesDayGroupCopyWith<$Res> {
  _$MatchesDayGroupCopyWithImpl(this._self, this._then);

  final MatchesDayGroup _self;
  final $Res Function(MatchesDayGroup) _then;

/// Create a copy of MatchesDayGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupKey = null,Object? headerLabel = null,Object? matches = null,}) {
  return _then(_self.copyWith(
groupKey: null == groupKey ? _self.groupKey : groupKey // ignore: cast_nullable_to_non_nullable
as String,headerLabel: null == headerLabel ? _self.headerLabel : headerLabel // ignore: cast_nullable_to_non_nullable
as String,matches: null == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<HubMatch>,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchesDayGroup].
extension MatchesDayGroupPatterns on MatchesDayGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchesDayGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchesDayGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchesDayGroup value)  $default,){
final _that = this;
switch (_that) {
case _MatchesDayGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchesDayGroup value)?  $default,){
final _that = this;
switch (_that) {
case _MatchesDayGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String groupKey,  String headerLabel,  List<HubMatch> matches)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchesDayGroup() when $default != null:
return $default(_that.groupKey,_that.headerLabel,_that.matches);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String groupKey,  String headerLabel,  List<HubMatch> matches)  $default,) {final _that = this;
switch (_that) {
case _MatchesDayGroup():
return $default(_that.groupKey,_that.headerLabel,_that.matches);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String groupKey,  String headerLabel,  List<HubMatch> matches)?  $default,) {final _that = this;
switch (_that) {
case _MatchesDayGroup() when $default != null:
return $default(_that.groupKey,_that.headerLabel,_that.matches);case _:
  return null;

}
}

}

/// @nodoc


class _MatchesDayGroup implements MatchesDayGroup {
  const _MatchesDayGroup({required this.groupKey, required this.headerLabel, required final  List<HubMatch> matches}): _matches = matches;
  

@override final  String groupKey;
@override final  String headerLabel;
 final  List<HubMatch> _matches;
@override List<HubMatch> get matches {
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matches);
}


/// Create a copy of MatchesDayGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchesDayGroupCopyWith<_MatchesDayGroup> get copyWith => __$MatchesDayGroupCopyWithImpl<_MatchesDayGroup>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchesDayGroup&&(identical(other.groupKey, groupKey) || other.groupKey == groupKey)&&(identical(other.headerLabel, headerLabel) || other.headerLabel == headerLabel)&&const DeepCollectionEquality().equals(other._matches, _matches));
}


@override
int get hashCode => Object.hash(runtimeType,groupKey,headerLabel,const DeepCollectionEquality().hash(_matches));

@override
String toString() {
  return 'MatchesDayGroup(groupKey: $groupKey, headerLabel: $headerLabel, matches: $matches)';
}


}

/// @nodoc
abstract mixin class _$MatchesDayGroupCopyWith<$Res> implements $MatchesDayGroupCopyWith<$Res> {
  factory _$MatchesDayGroupCopyWith(_MatchesDayGroup value, $Res Function(_MatchesDayGroup) _then) = __$MatchesDayGroupCopyWithImpl;
@override @useResult
$Res call({
 String groupKey, String headerLabel, List<HubMatch> matches
});




}
/// @nodoc
class __$MatchesDayGroupCopyWithImpl<$Res>
    implements _$MatchesDayGroupCopyWith<$Res> {
  __$MatchesDayGroupCopyWithImpl(this._self, this._then);

  final _MatchesDayGroup _self;
  final $Res Function(_MatchesDayGroup) _then;

/// Create a copy of MatchesDayGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupKey = null,Object? headerLabel = null,Object? matches = null,}) {
  return _then(_MatchesDayGroup(
groupKey: null == groupKey ? _self.groupKey : groupKey // ignore: cast_nullable_to_non_nullable
as String,headerLabel: null == headerLabel ? _self.headerLabel : headerLabel // ignore: cast_nullable_to_non_nullable
as String,matches: null == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<HubMatch>,
  ));
}


}

/// @nodoc
mixin _$MatchesHubState {

 int get selectedDayOffset; int get totalPoints; List<HubCompetition> get competitions; List<HubMatch> get dayMatches; Map<String, HubOwnPrediction> get ownPredictions; String? get selectedCompetitionId; bool get isShowingSavedToast;
/// Create a copy of MatchesHubState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchesHubStateCopyWith<MatchesHubState> get copyWith => _$MatchesHubStateCopyWithImpl<MatchesHubState>(this as MatchesHubState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchesHubState&&(identical(other.selectedDayOffset, selectedDayOffset) || other.selectedDayOffset == selectedDayOffset)&&(identical(other.totalPoints, totalPoints) || other.totalPoints == totalPoints)&&const DeepCollectionEquality().equals(other.competitions, competitions)&&const DeepCollectionEquality().equals(other.dayMatches, dayMatches)&&const DeepCollectionEquality().equals(other.ownPredictions, ownPredictions)&&(identical(other.selectedCompetitionId, selectedCompetitionId) || other.selectedCompetitionId == selectedCompetitionId)&&(identical(other.isShowingSavedToast, isShowingSavedToast) || other.isShowingSavedToast == isShowingSavedToast));
}


@override
int get hashCode => Object.hash(runtimeType,selectedDayOffset,totalPoints,const DeepCollectionEquality().hash(competitions),const DeepCollectionEquality().hash(dayMatches),const DeepCollectionEquality().hash(ownPredictions),selectedCompetitionId,isShowingSavedToast);

@override
String toString() {
  return 'MatchesHubState(selectedDayOffset: $selectedDayOffset, totalPoints: $totalPoints, competitions: $competitions, dayMatches: $dayMatches, ownPredictions: $ownPredictions, selectedCompetitionId: $selectedCompetitionId, isShowingSavedToast: $isShowingSavedToast)';
}


}

/// @nodoc
abstract mixin class $MatchesHubStateCopyWith<$Res>  {
  factory $MatchesHubStateCopyWith(MatchesHubState value, $Res Function(MatchesHubState) _then) = _$MatchesHubStateCopyWithImpl;
@useResult
$Res call({
 int selectedDayOffset, int totalPoints, List<HubCompetition> competitions, List<HubMatch> dayMatches, Map<String, HubOwnPrediction> ownPredictions, String? selectedCompetitionId, bool isShowingSavedToast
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
@pragma('vm:prefer-inline') @override $Res call({Object? selectedDayOffset = null,Object? totalPoints = null,Object? competitions = null,Object? dayMatches = null,Object? ownPredictions = null,Object? selectedCompetitionId = freezed,Object? isShowingSavedToast = null,}) {
  return _then(_self.copyWith(
selectedDayOffset: null == selectedDayOffset ? _self.selectedDayOffset : selectedDayOffset // ignore: cast_nullable_to_non_nullable
as int,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as int,competitions: null == competitions ? _self.competitions : competitions // ignore: cast_nullable_to_non_nullable
as List<HubCompetition>,dayMatches: null == dayMatches ? _self.dayMatches : dayMatches // ignore: cast_nullable_to_non_nullable
as List<HubMatch>,ownPredictions: null == ownPredictions ? _self.ownPredictions : ownPredictions // ignore: cast_nullable_to_non_nullable
as Map<String, HubOwnPrediction>,selectedCompetitionId: freezed == selectedCompetitionId ? _self.selectedCompetitionId : selectedCompetitionId // ignore: cast_nullable_to_non_nullable
as String?,isShowingSavedToast: null == isShowingSavedToast ? _self.isShowingSavedToast : isShowingSavedToast // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int selectedDayOffset,  int totalPoints,  List<HubCompetition> competitions,  List<HubMatch> dayMatches,  Map<String, HubOwnPrediction> ownPredictions,  String? selectedCompetitionId,  bool isShowingSavedToast)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchesHubState() when $default != null:
return $default(_that.selectedDayOffset,_that.totalPoints,_that.competitions,_that.dayMatches,_that.ownPredictions,_that.selectedCompetitionId,_that.isShowingSavedToast);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int selectedDayOffset,  int totalPoints,  List<HubCompetition> competitions,  List<HubMatch> dayMatches,  Map<String, HubOwnPrediction> ownPredictions,  String? selectedCompetitionId,  bool isShowingSavedToast)  $default,) {final _that = this;
switch (_that) {
case _MatchesHubState():
return $default(_that.selectedDayOffset,_that.totalPoints,_that.competitions,_that.dayMatches,_that.ownPredictions,_that.selectedCompetitionId,_that.isShowingSavedToast);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int selectedDayOffset,  int totalPoints,  List<HubCompetition> competitions,  List<HubMatch> dayMatches,  Map<String, HubOwnPrediction> ownPredictions,  String? selectedCompetitionId,  bool isShowingSavedToast)?  $default,) {final _that = this;
switch (_that) {
case _MatchesHubState() when $default != null:
return $default(_that.selectedDayOffset,_that.totalPoints,_that.competitions,_that.dayMatches,_that.ownPredictions,_that.selectedCompetitionId,_that.isShowingSavedToast);case _:
  return null;

}
}

}

/// @nodoc


class _MatchesHubState extends MatchesHubState {
  const _MatchesHubState({required this.selectedDayOffset, required this.totalPoints, required final  List<HubCompetition> competitions, required final  List<HubMatch> dayMatches, required final  Map<String, HubOwnPrediction> ownPredictions, this.selectedCompetitionId, this.isShowingSavedToast = false}): _competitions = competitions,_dayMatches = dayMatches,_ownPredictions = ownPredictions,super._();
  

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

@override final  String? selectedCompetitionId;
@override@JsonKey() final  bool isShowingSavedToast;

/// Create a copy of MatchesHubState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchesHubStateCopyWith<_MatchesHubState> get copyWith => __$MatchesHubStateCopyWithImpl<_MatchesHubState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchesHubState&&(identical(other.selectedDayOffset, selectedDayOffset) || other.selectedDayOffset == selectedDayOffset)&&(identical(other.totalPoints, totalPoints) || other.totalPoints == totalPoints)&&const DeepCollectionEquality().equals(other._competitions, _competitions)&&const DeepCollectionEquality().equals(other._dayMatches, _dayMatches)&&const DeepCollectionEquality().equals(other._ownPredictions, _ownPredictions)&&(identical(other.selectedCompetitionId, selectedCompetitionId) || other.selectedCompetitionId == selectedCompetitionId)&&(identical(other.isShowingSavedToast, isShowingSavedToast) || other.isShowingSavedToast == isShowingSavedToast));
}


@override
int get hashCode => Object.hash(runtimeType,selectedDayOffset,totalPoints,const DeepCollectionEquality().hash(_competitions),const DeepCollectionEquality().hash(_dayMatches),const DeepCollectionEquality().hash(_ownPredictions),selectedCompetitionId,isShowingSavedToast);

@override
String toString() {
  return 'MatchesHubState(selectedDayOffset: $selectedDayOffset, totalPoints: $totalPoints, competitions: $competitions, dayMatches: $dayMatches, ownPredictions: $ownPredictions, selectedCompetitionId: $selectedCompetitionId, isShowingSavedToast: $isShowingSavedToast)';
}


}

/// @nodoc
abstract mixin class _$MatchesHubStateCopyWith<$Res> implements $MatchesHubStateCopyWith<$Res> {
  factory _$MatchesHubStateCopyWith(_MatchesHubState value, $Res Function(_MatchesHubState) _then) = __$MatchesHubStateCopyWithImpl;
@override @useResult
$Res call({
 int selectedDayOffset, int totalPoints, List<HubCompetition> competitions, List<HubMatch> dayMatches, Map<String, HubOwnPrediction> ownPredictions, String? selectedCompetitionId, bool isShowingSavedToast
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
@override @pragma('vm:prefer-inline') $Res call({Object? selectedDayOffset = null,Object? totalPoints = null,Object? competitions = null,Object? dayMatches = null,Object? ownPredictions = null,Object? selectedCompetitionId = freezed,Object? isShowingSavedToast = null,}) {
  return _then(_MatchesHubState(
selectedDayOffset: null == selectedDayOffset ? _self.selectedDayOffset : selectedDayOffset // ignore: cast_nullable_to_non_nullable
as int,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as int,competitions: null == competitions ? _self._competitions : competitions // ignore: cast_nullable_to_non_nullable
as List<HubCompetition>,dayMatches: null == dayMatches ? _self._dayMatches : dayMatches // ignore: cast_nullable_to_non_nullable
as List<HubMatch>,ownPredictions: null == ownPredictions ? _self._ownPredictions : ownPredictions // ignore: cast_nullable_to_non_nullable
as Map<String, HubOwnPrediction>,selectedCompetitionId: freezed == selectedCompetitionId ? _self.selectedCompetitionId : selectedCompetitionId // ignore: cast_nullable_to_non_nullable
as String?,isShowingSavedToast: null == isShowingSavedToast ? _self.isShowingSavedToast : isShowingSavedToast // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
