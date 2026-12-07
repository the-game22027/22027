// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hub_week_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HubWeekDay {

 DateTime get date; List<HubMatch> get matches;
/// Create a copy of HubWeekDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubWeekDayCopyWith<HubWeekDay> get copyWith => _$HubWeekDayCopyWithImpl<HubWeekDay>(this as HubWeekDay, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubWeekDay&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.matches, matches));
}


@override
int get hashCode => Object.hash(runtimeType,date,const DeepCollectionEquality().hash(matches));

@override
String toString() {
  return 'HubWeekDay(date: $date, matches: $matches)';
}


}

/// @nodoc
abstract mixin class $HubWeekDayCopyWith<$Res>  {
  factory $HubWeekDayCopyWith(HubWeekDay value, $Res Function(HubWeekDay) _then) = _$HubWeekDayCopyWithImpl;
@useResult
$Res call({
 DateTime date, List<HubMatch> matches
});




}
/// @nodoc
class _$HubWeekDayCopyWithImpl<$Res>
    implements $HubWeekDayCopyWith<$Res> {
  _$HubWeekDayCopyWithImpl(this._self, this._then);

  final HubWeekDay _self;
  final $Res Function(HubWeekDay) _then;

/// Create a copy of HubWeekDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? matches = null,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,matches: null == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<HubMatch>,
  ));
}

}


/// Adds pattern-matching-related methods to [HubWeekDay].
extension HubWeekDayPatterns on HubWeekDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubWeekDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubWeekDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubWeekDay value)  $default,){
final _that = this;
switch (_that) {
case _HubWeekDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubWeekDay value)?  $default,){
final _that = this;
switch (_that) {
case _HubWeekDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  List<HubMatch> matches)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubWeekDay() when $default != null:
return $default(_that.date,_that.matches);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  List<HubMatch> matches)  $default,) {final _that = this;
switch (_that) {
case _HubWeekDay():
return $default(_that.date,_that.matches);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  List<HubMatch> matches)?  $default,) {final _that = this;
switch (_that) {
case _HubWeekDay() when $default != null:
return $default(_that.date,_that.matches);case _:
  return null;

}
}

}

/// @nodoc


class _HubWeekDay implements HubWeekDay {
  const _HubWeekDay({required this.date, required final  List<HubMatch> matches}): _matches = matches;
  

@override final  DateTime date;
 final  List<HubMatch> _matches;
@override List<HubMatch> get matches {
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matches);
}


/// Create a copy of HubWeekDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubWeekDayCopyWith<_HubWeekDay> get copyWith => __$HubWeekDayCopyWithImpl<_HubWeekDay>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubWeekDay&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other._matches, _matches));
}


@override
int get hashCode => Object.hash(runtimeType,date,const DeepCollectionEquality().hash(_matches));

@override
String toString() {
  return 'HubWeekDay(date: $date, matches: $matches)';
}


}

/// @nodoc
abstract mixin class _$HubWeekDayCopyWith<$Res> implements $HubWeekDayCopyWith<$Res> {
  factory _$HubWeekDayCopyWith(_HubWeekDay value, $Res Function(_HubWeekDay) _then) = __$HubWeekDayCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, List<HubMatch> matches
});




}
/// @nodoc
class __$HubWeekDayCopyWithImpl<$Res>
    implements _$HubWeekDayCopyWith<$Res> {
  __$HubWeekDayCopyWithImpl(this._self, this._then);

  final _HubWeekDay _self;
  final $Res Function(_HubWeekDay) _then;

/// Create a copy of HubWeekDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? matches = null,}) {
  return _then(_HubWeekDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,matches: null == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<HubMatch>,
  ));
}


}

/// @nodoc
mixin _$HubPredictionWeek {

/// Today in the week's time zone, as a UTC midnight.
 DateTime get today; List<HubWeekDay> get days; Map<String, HubOwnPrediction> get ownPredictions; DateTime get serverTime; String? get doubleMatchId;
/// Create a copy of HubPredictionWeek
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubPredictionWeekCopyWith<HubPredictionWeek> get copyWith => _$HubPredictionWeekCopyWithImpl<HubPredictionWeek>(this as HubPredictionWeek, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubPredictionWeek&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other.days, days)&&const DeepCollectionEquality().equals(other.ownPredictions, ownPredictions)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.doubleMatchId, doubleMatchId) || other.doubleMatchId == doubleMatchId));
}


@override
int get hashCode => Object.hash(runtimeType,today,const DeepCollectionEquality().hash(days),const DeepCollectionEquality().hash(ownPredictions),serverTime,doubleMatchId);

@override
String toString() {
  return 'HubPredictionWeek(today: $today, days: $days, ownPredictions: $ownPredictions, serverTime: $serverTime, doubleMatchId: $doubleMatchId)';
}


}

/// @nodoc
abstract mixin class $HubPredictionWeekCopyWith<$Res>  {
  factory $HubPredictionWeekCopyWith(HubPredictionWeek value, $Res Function(HubPredictionWeek) _then) = _$HubPredictionWeekCopyWithImpl;
@useResult
$Res call({
 DateTime today, List<HubWeekDay> days, Map<String, HubOwnPrediction> ownPredictions, DateTime serverTime, String? doubleMatchId
});




}
/// @nodoc
class _$HubPredictionWeekCopyWithImpl<$Res>
    implements $HubPredictionWeekCopyWith<$Res> {
  _$HubPredictionWeekCopyWithImpl(this._self, this._then);

  final HubPredictionWeek _self;
  final $Res Function(HubPredictionWeek) _then;

/// Create a copy of HubPredictionWeek
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = null,Object? days = null,Object? ownPredictions = null,Object? serverTime = null,Object? doubleMatchId = freezed,}) {
  return _then(_self.copyWith(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<HubWeekDay>,ownPredictions: null == ownPredictions ? _self.ownPredictions : ownPredictions // ignore: cast_nullable_to_non_nullable
as Map<String, HubOwnPrediction>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,doubleMatchId: freezed == doubleMatchId ? _self.doubleMatchId : doubleMatchId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HubPredictionWeek].
extension HubPredictionWeekPatterns on HubPredictionWeek {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubPredictionWeek value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubPredictionWeek() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubPredictionWeek value)  $default,){
final _that = this;
switch (_that) {
case _HubPredictionWeek():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubPredictionWeek value)?  $default,){
final _that = this;
switch (_that) {
case _HubPredictionWeek() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime today,  List<HubWeekDay> days,  Map<String, HubOwnPrediction> ownPredictions,  DateTime serverTime,  String? doubleMatchId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubPredictionWeek() when $default != null:
return $default(_that.today,_that.days,_that.ownPredictions,_that.serverTime,_that.doubleMatchId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime today,  List<HubWeekDay> days,  Map<String, HubOwnPrediction> ownPredictions,  DateTime serverTime,  String? doubleMatchId)  $default,) {final _that = this;
switch (_that) {
case _HubPredictionWeek():
return $default(_that.today,_that.days,_that.ownPredictions,_that.serverTime,_that.doubleMatchId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime today,  List<HubWeekDay> days,  Map<String, HubOwnPrediction> ownPredictions,  DateTime serverTime,  String? doubleMatchId)?  $default,) {final _that = this;
switch (_that) {
case _HubPredictionWeek() when $default != null:
return $default(_that.today,_that.days,_that.ownPredictions,_that.serverTime,_that.doubleMatchId);case _:
  return null;

}
}

}

/// @nodoc


class _HubPredictionWeek extends HubPredictionWeek {
  const _HubPredictionWeek({required this.today, required final  List<HubWeekDay> days, required final  Map<String, HubOwnPrediction> ownPredictions, required this.serverTime, this.doubleMatchId}): _days = days,_ownPredictions = ownPredictions,super._();
  

/// Today in the week's time zone, as a UTC midnight.
@override final  DateTime today;
 final  List<HubWeekDay> _days;
@override List<HubWeekDay> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

 final  Map<String, HubOwnPrediction> _ownPredictions;
@override Map<String, HubOwnPrediction> get ownPredictions {
  if (_ownPredictions is EqualUnmodifiableMapView) return _ownPredictions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ownPredictions);
}

@override final  DateTime serverTime;
@override final  String? doubleMatchId;

/// Create a copy of HubPredictionWeek
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubPredictionWeekCopyWith<_HubPredictionWeek> get copyWith => __$HubPredictionWeekCopyWithImpl<_HubPredictionWeek>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubPredictionWeek&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other._days, _days)&&const DeepCollectionEquality().equals(other._ownPredictions, _ownPredictions)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.doubleMatchId, doubleMatchId) || other.doubleMatchId == doubleMatchId));
}


@override
int get hashCode => Object.hash(runtimeType,today,const DeepCollectionEquality().hash(_days),const DeepCollectionEquality().hash(_ownPredictions),serverTime,doubleMatchId);

@override
String toString() {
  return 'HubPredictionWeek(today: $today, days: $days, ownPredictions: $ownPredictions, serverTime: $serverTime, doubleMatchId: $doubleMatchId)';
}


}

/// @nodoc
abstract mixin class _$HubPredictionWeekCopyWith<$Res> implements $HubPredictionWeekCopyWith<$Res> {
  factory _$HubPredictionWeekCopyWith(_HubPredictionWeek value, $Res Function(_HubPredictionWeek) _then) = __$HubPredictionWeekCopyWithImpl;
@override @useResult
$Res call({
 DateTime today, List<HubWeekDay> days, Map<String, HubOwnPrediction> ownPredictions, DateTime serverTime, String? doubleMatchId
});




}
/// @nodoc
class __$HubPredictionWeekCopyWithImpl<$Res>
    implements _$HubPredictionWeekCopyWith<$Res> {
  __$HubPredictionWeekCopyWithImpl(this._self, this._then);

  final _HubPredictionWeek _self;
  final $Res Function(_HubPredictionWeek) _then;

/// Create a copy of HubPredictionWeek
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = null,Object? days = null,Object? ownPredictions = null,Object? serverTime = null,Object? doubleMatchId = freezed,}) {
  return _then(_HubPredictionWeek(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<HubWeekDay>,ownPredictions: null == ownPredictions ? _self._ownPredictions : ownPredictions // ignore: cast_nullable_to_non_nullable
as Map<String, HubOwnPrediction>,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,doubleMatchId: freezed == doubleMatchId ? _self.doubleMatchId : doubleMatchId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
