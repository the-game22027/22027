// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'who_holds_end_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WhoHoldsRevealedCard {

 String get participantId; int get cardNo; String get entityName; WhoHoldsCondition get shown; WhoHoldsCondition get hidden;
/// Create a copy of WhoHoldsRevealedCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsRevealedCardCopyWith<WhoHoldsRevealedCard> get copyWith => _$WhoHoldsRevealedCardCopyWithImpl<WhoHoldsRevealedCard>(this as WhoHoldsRevealedCard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsRevealedCard&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.shown, shown) || other.shown == shown)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,cardNo,entityName,shown,hidden);

@override
String toString() {
  return 'WhoHoldsRevealedCard(participantId: $participantId, cardNo: $cardNo, entityName: $entityName, shown: $shown, hidden: $hidden)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsRevealedCardCopyWith<$Res>  {
  factory $WhoHoldsRevealedCardCopyWith(WhoHoldsRevealedCard value, $Res Function(WhoHoldsRevealedCard) _then) = _$WhoHoldsRevealedCardCopyWithImpl;
@useResult
$Res call({
 String participantId, int cardNo, String entityName, WhoHoldsCondition shown, WhoHoldsCondition hidden
});


$WhoHoldsConditionCopyWith<$Res> get shown;$WhoHoldsConditionCopyWith<$Res> get hidden;

}
/// @nodoc
class _$WhoHoldsRevealedCardCopyWithImpl<$Res>
    implements $WhoHoldsRevealedCardCopyWith<$Res> {
  _$WhoHoldsRevealedCardCopyWithImpl(this._self, this._then);

  final WhoHoldsRevealedCard _self;
  final $Res Function(WhoHoldsRevealedCard) _then;

/// Create a copy of WhoHoldsRevealedCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? participantId = null,Object? cardNo = null,Object? entityName = null,Object? shown = null,Object? hidden = null,}) {
  return _then(_self.copyWith(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,cardNo: null == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as int,entityName: null == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String,shown: null == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition,
  ));
}
/// Create a copy of WhoHoldsRevealedCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res> get shown {
  
  return $WhoHoldsConditionCopyWith<$Res>(_self.shown, (value) {
    return _then(_self.copyWith(shown: value));
  });
}/// Create a copy of WhoHoldsRevealedCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res> get hidden {
  
  return $WhoHoldsConditionCopyWith<$Res>(_self.hidden, (value) {
    return _then(_self.copyWith(hidden: value));
  });
}
}


/// Adds pattern-matching-related methods to [WhoHoldsRevealedCard].
extension WhoHoldsRevealedCardPatterns on WhoHoldsRevealedCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsRevealedCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsRevealedCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsRevealedCard value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsRevealedCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsRevealedCard value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsRevealedCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String participantId,  int cardNo,  String entityName,  WhoHoldsCondition shown,  WhoHoldsCondition hidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsRevealedCard() when $default != null:
return $default(_that.participantId,_that.cardNo,_that.entityName,_that.shown,_that.hidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String participantId,  int cardNo,  String entityName,  WhoHoldsCondition shown,  WhoHoldsCondition hidden)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsRevealedCard():
return $default(_that.participantId,_that.cardNo,_that.entityName,_that.shown,_that.hidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String participantId,  int cardNo,  String entityName,  WhoHoldsCondition shown,  WhoHoldsCondition hidden)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsRevealedCard() when $default != null:
return $default(_that.participantId,_that.cardNo,_that.entityName,_that.shown,_that.hidden);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsRevealedCard implements WhoHoldsRevealedCard {
  const _WhoHoldsRevealedCard({required this.participantId, required this.cardNo, required this.entityName, required this.shown, required this.hidden});
  

@override final  String participantId;
@override final  int cardNo;
@override final  String entityName;
@override final  WhoHoldsCondition shown;
@override final  WhoHoldsCondition hidden;

/// Create a copy of WhoHoldsRevealedCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsRevealedCardCopyWith<_WhoHoldsRevealedCard> get copyWith => __$WhoHoldsRevealedCardCopyWithImpl<_WhoHoldsRevealedCard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsRevealedCard&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.shown, shown) || other.shown == shown)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,cardNo,entityName,shown,hidden);

@override
String toString() {
  return 'WhoHoldsRevealedCard(participantId: $participantId, cardNo: $cardNo, entityName: $entityName, shown: $shown, hidden: $hidden)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsRevealedCardCopyWith<$Res> implements $WhoHoldsRevealedCardCopyWith<$Res> {
  factory _$WhoHoldsRevealedCardCopyWith(_WhoHoldsRevealedCard value, $Res Function(_WhoHoldsRevealedCard) _then) = __$WhoHoldsRevealedCardCopyWithImpl;
@override @useResult
$Res call({
 String participantId, int cardNo, String entityName, WhoHoldsCondition shown, WhoHoldsCondition hidden
});


@override $WhoHoldsConditionCopyWith<$Res> get shown;@override $WhoHoldsConditionCopyWith<$Res> get hidden;

}
/// @nodoc
class __$WhoHoldsRevealedCardCopyWithImpl<$Res>
    implements _$WhoHoldsRevealedCardCopyWith<$Res> {
  __$WhoHoldsRevealedCardCopyWithImpl(this._self, this._then);

  final _WhoHoldsRevealedCard _self;
  final $Res Function(_WhoHoldsRevealedCard) _then;

/// Create a copy of WhoHoldsRevealedCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? participantId = null,Object? cardNo = null,Object? entityName = null,Object? shown = null,Object? hidden = null,}) {
  return _then(_WhoHoldsRevealedCard(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,cardNo: null == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as int,entityName: null == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String,shown: null == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition,
  ));
}

/// Create a copy of WhoHoldsRevealedCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res> get shown {
  
  return $WhoHoldsConditionCopyWith<$Res>(_self.shown, (value) {
    return _then(_self.copyWith(shown: value));
  });
}/// Create a copy of WhoHoldsRevealedCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res> get hidden {
  
  return $WhoHoldsConditionCopyWith<$Res>(_self.hidden, (value) {
    return _then(_self.copyWith(hidden: value));
  });
}
}

/// @nodoc
mixin _$WhoHoldsPlayerSummary {

 String get participantId; int get stars; int get points; int get named; int get survived;
/// Create a copy of WhoHoldsPlayerSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsPlayerSummaryCopyWith<WhoHoldsPlayerSummary> get copyWith => _$WhoHoldsPlayerSummaryCopyWithImpl<WhoHoldsPlayerSummary>(this as WhoHoldsPlayerSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsPlayerSummary&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.points, points) || other.points == points)&&(identical(other.named, named) || other.named == named)&&(identical(other.survived, survived) || other.survived == survived));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,stars,points,named,survived);

@override
String toString() {
  return 'WhoHoldsPlayerSummary(participantId: $participantId, stars: $stars, points: $points, named: $named, survived: $survived)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsPlayerSummaryCopyWith<$Res>  {
  factory $WhoHoldsPlayerSummaryCopyWith(WhoHoldsPlayerSummary value, $Res Function(WhoHoldsPlayerSummary) _then) = _$WhoHoldsPlayerSummaryCopyWithImpl;
@useResult
$Res call({
 String participantId, int stars, int points, int named, int survived
});




}
/// @nodoc
class _$WhoHoldsPlayerSummaryCopyWithImpl<$Res>
    implements $WhoHoldsPlayerSummaryCopyWith<$Res> {
  _$WhoHoldsPlayerSummaryCopyWithImpl(this._self, this._then);

  final WhoHoldsPlayerSummary _self;
  final $Res Function(WhoHoldsPlayerSummary) _then;

/// Create a copy of WhoHoldsPlayerSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? participantId = null,Object? stars = null,Object? points = null,Object? named = null,Object? survived = null,}) {
  return _then(_self.copyWith(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,named: null == named ? _self.named : named // ignore: cast_nullable_to_non_nullable
as int,survived: null == survived ? _self.survived : survived // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WhoHoldsPlayerSummary].
extension WhoHoldsPlayerSummaryPatterns on WhoHoldsPlayerSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsPlayerSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsPlayerSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsPlayerSummary value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsPlayerSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsPlayerSummary value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsPlayerSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String participantId,  int stars,  int points,  int named,  int survived)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsPlayerSummary() when $default != null:
return $default(_that.participantId,_that.stars,_that.points,_that.named,_that.survived);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String participantId,  int stars,  int points,  int named,  int survived)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsPlayerSummary():
return $default(_that.participantId,_that.stars,_that.points,_that.named,_that.survived);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String participantId,  int stars,  int points,  int named,  int survived)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsPlayerSummary() when $default != null:
return $default(_that.participantId,_that.stars,_that.points,_that.named,_that.survived);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsPlayerSummary implements WhoHoldsPlayerSummary {
  const _WhoHoldsPlayerSummary({required this.participantId, required this.stars, required this.points, required this.named, required this.survived});
  

@override final  String participantId;
@override final  int stars;
@override final  int points;
@override final  int named;
@override final  int survived;

/// Create a copy of WhoHoldsPlayerSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsPlayerSummaryCopyWith<_WhoHoldsPlayerSummary> get copyWith => __$WhoHoldsPlayerSummaryCopyWithImpl<_WhoHoldsPlayerSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsPlayerSummary&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.points, points) || other.points == points)&&(identical(other.named, named) || other.named == named)&&(identical(other.survived, survived) || other.survived == survived));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,stars,points,named,survived);

@override
String toString() {
  return 'WhoHoldsPlayerSummary(participantId: $participantId, stars: $stars, points: $points, named: $named, survived: $survived)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsPlayerSummaryCopyWith<$Res> implements $WhoHoldsPlayerSummaryCopyWith<$Res> {
  factory _$WhoHoldsPlayerSummaryCopyWith(_WhoHoldsPlayerSummary value, $Res Function(_WhoHoldsPlayerSummary) _then) = __$WhoHoldsPlayerSummaryCopyWithImpl;
@override @useResult
$Res call({
 String participantId, int stars, int points, int named, int survived
});




}
/// @nodoc
class __$WhoHoldsPlayerSummaryCopyWithImpl<$Res>
    implements _$WhoHoldsPlayerSummaryCopyWith<$Res> {
  __$WhoHoldsPlayerSummaryCopyWithImpl(this._self, this._then);

  final _WhoHoldsPlayerSummary _self;
  final $Res Function(_WhoHoldsPlayerSummary) _then;

/// Create a copy of WhoHoldsPlayerSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? participantId = null,Object? stars = null,Object? points = null,Object? named = null,Object? survived = null,}) {
  return _then(_WhoHoldsPlayerSummary(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,named: null == named ? _self.named : named // ignore: cast_nullable_to_non_nullable
as int,survived: null == survived ? _self.survived : survived // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$WhoHoldsFastestCatch {

 String get guesserId; String get participantId; String get entityName; int get openTiles;
/// Create a copy of WhoHoldsFastestCatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsFastestCatchCopyWith<WhoHoldsFastestCatch> get copyWith => _$WhoHoldsFastestCatchCopyWithImpl<WhoHoldsFastestCatch>(this as WhoHoldsFastestCatch, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsFastestCatch&&(identical(other.guesserId, guesserId) || other.guesserId == guesserId)&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.openTiles, openTiles) || other.openTiles == openTiles));
}


@override
int get hashCode => Object.hash(runtimeType,guesserId,participantId,entityName,openTiles);

@override
String toString() {
  return 'WhoHoldsFastestCatch(guesserId: $guesserId, participantId: $participantId, entityName: $entityName, openTiles: $openTiles)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsFastestCatchCopyWith<$Res>  {
  factory $WhoHoldsFastestCatchCopyWith(WhoHoldsFastestCatch value, $Res Function(WhoHoldsFastestCatch) _then) = _$WhoHoldsFastestCatchCopyWithImpl;
@useResult
$Res call({
 String guesserId, String participantId, String entityName, int openTiles
});




}
/// @nodoc
class _$WhoHoldsFastestCatchCopyWithImpl<$Res>
    implements $WhoHoldsFastestCatchCopyWith<$Res> {
  _$WhoHoldsFastestCatchCopyWithImpl(this._self, this._then);

  final WhoHoldsFastestCatch _self;
  final $Res Function(WhoHoldsFastestCatch) _then;

/// Create a copy of WhoHoldsFastestCatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? guesserId = null,Object? participantId = null,Object? entityName = null,Object? openTiles = null,}) {
  return _then(_self.copyWith(
guesserId: null == guesserId ? _self.guesserId : guesserId // ignore: cast_nullable_to_non_nullable
as String,participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,entityName: null == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String,openTiles: null == openTiles ? _self.openTiles : openTiles // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WhoHoldsFastestCatch].
extension WhoHoldsFastestCatchPatterns on WhoHoldsFastestCatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsFastestCatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsFastestCatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsFastestCatch value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsFastestCatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsFastestCatch value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsFastestCatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String guesserId,  String participantId,  String entityName,  int openTiles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsFastestCatch() when $default != null:
return $default(_that.guesserId,_that.participantId,_that.entityName,_that.openTiles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String guesserId,  String participantId,  String entityName,  int openTiles)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsFastestCatch():
return $default(_that.guesserId,_that.participantId,_that.entityName,_that.openTiles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String guesserId,  String participantId,  String entityName,  int openTiles)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsFastestCatch() when $default != null:
return $default(_that.guesserId,_that.participantId,_that.entityName,_that.openTiles);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsFastestCatch implements WhoHoldsFastestCatch {
  const _WhoHoldsFastestCatch({required this.guesserId, required this.participantId, required this.entityName, required this.openTiles});
  

@override final  String guesserId;
@override final  String participantId;
@override final  String entityName;
@override final  int openTiles;

/// Create a copy of WhoHoldsFastestCatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsFastestCatchCopyWith<_WhoHoldsFastestCatch> get copyWith => __$WhoHoldsFastestCatchCopyWithImpl<_WhoHoldsFastestCatch>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsFastestCatch&&(identical(other.guesserId, guesserId) || other.guesserId == guesserId)&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.openTiles, openTiles) || other.openTiles == openTiles));
}


@override
int get hashCode => Object.hash(runtimeType,guesserId,participantId,entityName,openTiles);

@override
String toString() {
  return 'WhoHoldsFastestCatch(guesserId: $guesserId, participantId: $participantId, entityName: $entityName, openTiles: $openTiles)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsFastestCatchCopyWith<$Res> implements $WhoHoldsFastestCatchCopyWith<$Res> {
  factory _$WhoHoldsFastestCatchCopyWith(_WhoHoldsFastestCatch value, $Res Function(_WhoHoldsFastestCatch) _then) = __$WhoHoldsFastestCatchCopyWithImpl;
@override @useResult
$Res call({
 String guesserId, String participantId, String entityName, int openTiles
});




}
/// @nodoc
class __$WhoHoldsFastestCatchCopyWithImpl<$Res>
    implements _$WhoHoldsFastestCatchCopyWith<$Res> {
  __$WhoHoldsFastestCatchCopyWithImpl(this._self, this._then);

  final _WhoHoldsFastestCatch _self;
  final $Res Function(_WhoHoldsFastestCatch) _then;

/// Create a copy of WhoHoldsFastestCatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? guesserId = null,Object? participantId = null,Object? entityName = null,Object? openTiles = null,}) {
  return _then(_WhoHoldsFastestCatch(
guesserId: null == guesserId ? _self.guesserId : guesserId // ignore: cast_nullable_to_non_nullable
as String,participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,entityName: null == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String,openTiles: null == openTiles ? _self.openTiles : openTiles // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$WhoHoldsEndSummary {

 List<WhoHoldsRevealedCard> get cards; List<WhoHoldsPlayerSummary> get players; WhoHoldsFastestCatch? get fastestCatch; String? get endReason;
/// Create a copy of WhoHoldsEndSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsEndSummaryCopyWith<WhoHoldsEndSummary> get copyWith => _$WhoHoldsEndSummaryCopyWithImpl<WhoHoldsEndSummary>(this as WhoHoldsEndSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsEndSummary&&const DeepCollectionEquality().equals(other.cards, cards)&&const DeepCollectionEquality().equals(other.players, players)&&(identical(other.fastestCatch, fastestCatch) || other.fastestCatch == fastestCatch)&&(identical(other.endReason, endReason) || other.endReason == endReason));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(cards),const DeepCollectionEquality().hash(players),fastestCatch,endReason);

@override
String toString() {
  return 'WhoHoldsEndSummary(cards: $cards, players: $players, fastestCatch: $fastestCatch, endReason: $endReason)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsEndSummaryCopyWith<$Res>  {
  factory $WhoHoldsEndSummaryCopyWith(WhoHoldsEndSummary value, $Res Function(WhoHoldsEndSummary) _then) = _$WhoHoldsEndSummaryCopyWithImpl;
@useResult
$Res call({
 List<WhoHoldsRevealedCard> cards, List<WhoHoldsPlayerSummary> players, WhoHoldsFastestCatch? fastestCatch, String? endReason
});


$WhoHoldsFastestCatchCopyWith<$Res>? get fastestCatch;

}
/// @nodoc
class _$WhoHoldsEndSummaryCopyWithImpl<$Res>
    implements $WhoHoldsEndSummaryCopyWith<$Res> {
  _$WhoHoldsEndSummaryCopyWithImpl(this._self, this._then);

  final WhoHoldsEndSummary _self;
  final $Res Function(WhoHoldsEndSummary) _then;

/// Create a copy of WhoHoldsEndSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cards = null,Object? players = null,Object? fastestCatch = freezed,Object? endReason = freezed,}) {
  return _then(_self.copyWith(
cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsRevealedCard>,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsPlayerSummary>,fastestCatch: freezed == fastestCatch ? _self.fastestCatch : fastestCatch // ignore: cast_nullable_to_non_nullable
as WhoHoldsFastestCatch?,endReason: freezed == endReason ? _self.endReason : endReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of WhoHoldsEndSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsFastestCatchCopyWith<$Res>? get fastestCatch {
    if (_self.fastestCatch == null) {
    return null;
  }

  return $WhoHoldsFastestCatchCopyWith<$Res>(_self.fastestCatch!, (value) {
    return _then(_self.copyWith(fastestCatch: value));
  });
}
}


/// Adds pattern-matching-related methods to [WhoHoldsEndSummary].
extension WhoHoldsEndSummaryPatterns on WhoHoldsEndSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsEndSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsEndSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsEndSummary value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsEndSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsEndSummary value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsEndSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WhoHoldsRevealedCard> cards,  List<WhoHoldsPlayerSummary> players,  WhoHoldsFastestCatch? fastestCatch,  String? endReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsEndSummary() when $default != null:
return $default(_that.cards,_that.players,_that.fastestCatch,_that.endReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WhoHoldsRevealedCard> cards,  List<WhoHoldsPlayerSummary> players,  WhoHoldsFastestCatch? fastestCatch,  String? endReason)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsEndSummary():
return $default(_that.cards,_that.players,_that.fastestCatch,_that.endReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WhoHoldsRevealedCard> cards,  List<WhoHoldsPlayerSummary> players,  WhoHoldsFastestCatch? fastestCatch,  String? endReason)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsEndSummary() when $default != null:
return $default(_that.cards,_that.players,_that.fastestCatch,_that.endReason);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsEndSummary implements WhoHoldsEndSummary {
  const _WhoHoldsEndSummary({required final  List<WhoHoldsRevealedCard> cards, required final  List<WhoHoldsPlayerSummary> players, this.fastestCatch, this.endReason}): _cards = cards,_players = players;
  

 final  List<WhoHoldsRevealedCard> _cards;
@override List<WhoHoldsRevealedCard> get cards {
  if (_cards is EqualUnmodifiableListView) return _cards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cards);
}

 final  List<WhoHoldsPlayerSummary> _players;
@override List<WhoHoldsPlayerSummary> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}

@override final  WhoHoldsFastestCatch? fastestCatch;
@override final  String? endReason;

/// Create a copy of WhoHoldsEndSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsEndSummaryCopyWith<_WhoHoldsEndSummary> get copyWith => __$WhoHoldsEndSummaryCopyWithImpl<_WhoHoldsEndSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsEndSummary&&const DeepCollectionEquality().equals(other._cards, _cards)&&const DeepCollectionEquality().equals(other._players, _players)&&(identical(other.fastestCatch, fastestCatch) || other.fastestCatch == fastestCatch)&&(identical(other.endReason, endReason) || other.endReason == endReason));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_cards),const DeepCollectionEquality().hash(_players),fastestCatch,endReason);

@override
String toString() {
  return 'WhoHoldsEndSummary(cards: $cards, players: $players, fastestCatch: $fastestCatch, endReason: $endReason)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsEndSummaryCopyWith<$Res> implements $WhoHoldsEndSummaryCopyWith<$Res> {
  factory _$WhoHoldsEndSummaryCopyWith(_WhoHoldsEndSummary value, $Res Function(_WhoHoldsEndSummary) _then) = __$WhoHoldsEndSummaryCopyWithImpl;
@override @useResult
$Res call({
 List<WhoHoldsRevealedCard> cards, List<WhoHoldsPlayerSummary> players, WhoHoldsFastestCatch? fastestCatch, String? endReason
});


@override $WhoHoldsFastestCatchCopyWith<$Res>? get fastestCatch;

}
/// @nodoc
class __$WhoHoldsEndSummaryCopyWithImpl<$Res>
    implements _$WhoHoldsEndSummaryCopyWith<$Res> {
  __$WhoHoldsEndSummaryCopyWithImpl(this._self, this._then);

  final _WhoHoldsEndSummary _self;
  final $Res Function(_WhoHoldsEndSummary) _then;

/// Create a copy of WhoHoldsEndSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cards = null,Object? players = null,Object? fastestCatch = freezed,Object? endReason = freezed,}) {
  return _then(_WhoHoldsEndSummary(
cards: null == cards ? _self._cards : cards // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsRevealedCard>,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsPlayerSummary>,fastestCatch: freezed == fastestCatch ? _self.fastestCatch : fastestCatch // ignore: cast_nullable_to_non_nullable
as WhoHoldsFastestCatch?,endReason: freezed == endReason ? _self.endReason : endReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of WhoHoldsEndSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsFastestCatchCopyWith<$Res>? get fastestCatch {
    if (_self.fastestCatch == null) {
    return null;
  }

  return $WhoHoldsFastestCatchCopyWith<$Res>(_self.fastestCatch!, (value) {
    return _then(_self.copyWith(fastestCatch: value));
  });
}
}

/// @nodoc
mixin _$WhoHoldsNotice {

 WhoHoldsNoticeKind get kind; String? get guesserId; String? get participantId; String? get entityName; int? get cardNo; int? get openTiles; int? get points; int? get stars;
/// Create a copy of WhoHoldsNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsNoticeCopyWith<WhoHoldsNotice> get copyWith => _$WhoHoldsNoticeCopyWithImpl<WhoHoldsNotice>(this as WhoHoldsNotice, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsNotice&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.guesserId, guesserId) || other.guesserId == guesserId)&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.openTiles, openTiles) || other.openTiles == openTiles)&&(identical(other.points, points) || other.points == points)&&(identical(other.stars, stars) || other.stars == stars));
}


@override
int get hashCode => Object.hash(runtimeType,kind,guesserId,participantId,entityName,cardNo,openTiles,points,stars);

@override
String toString() {
  return 'WhoHoldsNotice(kind: $kind, guesserId: $guesserId, participantId: $participantId, entityName: $entityName, cardNo: $cardNo, openTiles: $openTiles, points: $points, stars: $stars)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsNoticeCopyWith<$Res>  {
  factory $WhoHoldsNoticeCopyWith(WhoHoldsNotice value, $Res Function(WhoHoldsNotice) _then) = _$WhoHoldsNoticeCopyWithImpl;
@useResult
$Res call({
 WhoHoldsNoticeKind kind, String? guesserId, String? participantId, String? entityName, int? cardNo, int? openTiles, int? points, int? stars
});




}
/// @nodoc
class _$WhoHoldsNoticeCopyWithImpl<$Res>
    implements $WhoHoldsNoticeCopyWith<$Res> {
  _$WhoHoldsNoticeCopyWithImpl(this._self, this._then);

  final WhoHoldsNotice _self;
  final $Res Function(WhoHoldsNotice) _then;

/// Create a copy of WhoHoldsNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? guesserId = freezed,Object? participantId = freezed,Object? entityName = freezed,Object? cardNo = freezed,Object? openTiles = freezed,Object? points = freezed,Object? stars = freezed,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as WhoHoldsNoticeKind,guesserId: freezed == guesserId ? _self.guesserId : guesserId // ignore: cast_nullable_to_non_nullable
as String?,participantId: freezed == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String?,entityName: freezed == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String?,cardNo: freezed == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as int?,openTiles: freezed == openTiles ? _self.openTiles : openTiles // ignore: cast_nullable_to_non_nullable
as int?,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,stars: freezed == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WhoHoldsNotice].
extension WhoHoldsNoticePatterns on WhoHoldsNotice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsNotice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsNotice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsNotice value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsNotice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsNotice value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsNotice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WhoHoldsNoticeKind kind,  String? guesserId,  String? participantId,  String? entityName,  int? cardNo,  int? openTiles,  int? points,  int? stars)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsNotice() when $default != null:
return $default(_that.kind,_that.guesserId,_that.participantId,_that.entityName,_that.cardNo,_that.openTiles,_that.points,_that.stars);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WhoHoldsNoticeKind kind,  String? guesserId,  String? participantId,  String? entityName,  int? cardNo,  int? openTiles,  int? points,  int? stars)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsNotice():
return $default(_that.kind,_that.guesserId,_that.participantId,_that.entityName,_that.cardNo,_that.openTiles,_that.points,_that.stars);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WhoHoldsNoticeKind kind,  String? guesserId,  String? participantId,  String? entityName,  int? cardNo,  int? openTiles,  int? points,  int? stars)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsNotice() when $default != null:
return $default(_that.kind,_that.guesserId,_that.participantId,_that.entityName,_that.cardNo,_that.openTiles,_that.points,_that.stars);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsNotice implements WhoHoldsNotice {
  const _WhoHoldsNotice({required this.kind, this.guesserId, this.participantId, this.entityName, this.cardNo, this.openTiles, this.points, this.stars});
  

@override final  WhoHoldsNoticeKind kind;
@override final  String? guesserId;
@override final  String? participantId;
@override final  String? entityName;
@override final  int? cardNo;
@override final  int? openTiles;
@override final  int? points;
@override final  int? stars;

/// Create a copy of WhoHoldsNotice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsNoticeCopyWith<_WhoHoldsNotice> get copyWith => __$WhoHoldsNoticeCopyWithImpl<_WhoHoldsNotice>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsNotice&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.guesserId, guesserId) || other.guesserId == guesserId)&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.openTiles, openTiles) || other.openTiles == openTiles)&&(identical(other.points, points) || other.points == points)&&(identical(other.stars, stars) || other.stars == stars));
}


@override
int get hashCode => Object.hash(runtimeType,kind,guesserId,participantId,entityName,cardNo,openTiles,points,stars);

@override
String toString() {
  return 'WhoHoldsNotice(kind: $kind, guesserId: $guesserId, participantId: $participantId, entityName: $entityName, cardNo: $cardNo, openTiles: $openTiles, points: $points, stars: $stars)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsNoticeCopyWith<$Res> implements $WhoHoldsNoticeCopyWith<$Res> {
  factory _$WhoHoldsNoticeCopyWith(_WhoHoldsNotice value, $Res Function(_WhoHoldsNotice) _then) = __$WhoHoldsNoticeCopyWithImpl;
@override @useResult
$Res call({
 WhoHoldsNoticeKind kind, String? guesserId, String? participantId, String? entityName, int? cardNo, int? openTiles, int? points, int? stars
});




}
/// @nodoc
class __$WhoHoldsNoticeCopyWithImpl<$Res>
    implements _$WhoHoldsNoticeCopyWith<$Res> {
  __$WhoHoldsNoticeCopyWithImpl(this._self, this._then);

  final _WhoHoldsNotice _self;
  final $Res Function(_WhoHoldsNotice) _then;

/// Create a copy of WhoHoldsNotice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? guesserId = freezed,Object? participantId = freezed,Object? entityName = freezed,Object? cardNo = freezed,Object? openTiles = freezed,Object? points = freezed,Object? stars = freezed,}) {
  return _then(_WhoHoldsNotice(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as WhoHoldsNoticeKind,guesserId: freezed == guesserId ? _self.guesserId : guesserId // ignore: cast_nullable_to_non_nullable
as String?,participantId: freezed == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String?,entityName: freezed == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String?,cardNo: freezed == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as int?,openTiles: freezed == openTiles ? _self.openTiles : openTiles // ignore: cast_nullable_to_non_nullable
as int?,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,stars: freezed == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$WhoHoldsCaughtCard {

 WhoHoldsCard get card; String get guesserId; String get entityName; int get points;
/// Create a copy of WhoHoldsCaughtCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsCaughtCardCopyWith<WhoHoldsCaughtCard> get copyWith => _$WhoHoldsCaughtCardCopyWithImpl<WhoHoldsCaughtCard>(this as WhoHoldsCaughtCard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsCaughtCard&&(identical(other.card, card) || other.card == card)&&(identical(other.guesserId, guesserId) || other.guesserId == guesserId)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode => Object.hash(runtimeType,card,guesserId,entityName,points);

@override
String toString() {
  return 'WhoHoldsCaughtCard(card: $card, guesserId: $guesserId, entityName: $entityName, points: $points)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsCaughtCardCopyWith<$Res>  {
  factory $WhoHoldsCaughtCardCopyWith(WhoHoldsCaughtCard value, $Res Function(WhoHoldsCaughtCard) _then) = _$WhoHoldsCaughtCardCopyWithImpl;
@useResult
$Res call({
 WhoHoldsCard card, String guesserId, String entityName, int points
});


$WhoHoldsCardCopyWith<$Res> get card;

}
/// @nodoc
class _$WhoHoldsCaughtCardCopyWithImpl<$Res>
    implements $WhoHoldsCaughtCardCopyWith<$Res> {
  _$WhoHoldsCaughtCardCopyWithImpl(this._self, this._then);

  final WhoHoldsCaughtCard _self;
  final $Res Function(WhoHoldsCaughtCard) _then;

/// Create a copy of WhoHoldsCaughtCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? guesserId = null,Object? entityName = null,Object? points = null,}) {
  return _then(_self.copyWith(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as WhoHoldsCard,guesserId: null == guesserId ? _self.guesserId : guesserId // ignore: cast_nullable_to_non_nullable
as String,entityName: null == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of WhoHoldsCaughtCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsCardCopyWith<$Res> get card {
  
  return $WhoHoldsCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [WhoHoldsCaughtCard].
extension WhoHoldsCaughtCardPatterns on WhoHoldsCaughtCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsCaughtCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsCaughtCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsCaughtCard value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsCaughtCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsCaughtCard value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsCaughtCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WhoHoldsCard card,  String guesserId,  String entityName,  int points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsCaughtCard() when $default != null:
return $default(_that.card,_that.guesserId,_that.entityName,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WhoHoldsCard card,  String guesserId,  String entityName,  int points)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsCaughtCard():
return $default(_that.card,_that.guesserId,_that.entityName,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WhoHoldsCard card,  String guesserId,  String entityName,  int points)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsCaughtCard() when $default != null:
return $default(_that.card,_that.guesserId,_that.entityName,_that.points);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsCaughtCard implements WhoHoldsCaughtCard {
  const _WhoHoldsCaughtCard({required this.card, required this.guesserId, required this.entityName, required this.points});
  

@override final  WhoHoldsCard card;
@override final  String guesserId;
@override final  String entityName;
@override final  int points;

/// Create a copy of WhoHoldsCaughtCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsCaughtCardCopyWith<_WhoHoldsCaughtCard> get copyWith => __$WhoHoldsCaughtCardCopyWithImpl<_WhoHoldsCaughtCard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsCaughtCard&&(identical(other.card, card) || other.card == card)&&(identical(other.guesserId, guesserId) || other.guesserId == guesserId)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode => Object.hash(runtimeType,card,guesserId,entityName,points);

@override
String toString() {
  return 'WhoHoldsCaughtCard(card: $card, guesserId: $guesserId, entityName: $entityName, points: $points)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsCaughtCardCopyWith<$Res> implements $WhoHoldsCaughtCardCopyWith<$Res> {
  factory _$WhoHoldsCaughtCardCopyWith(_WhoHoldsCaughtCard value, $Res Function(_WhoHoldsCaughtCard) _then) = __$WhoHoldsCaughtCardCopyWithImpl;
@override @useResult
$Res call({
 WhoHoldsCard card, String guesserId, String entityName, int points
});


@override $WhoHoldsCardCopyWith<$Res> get card;

}
/// @nodoc
class __$WhoHoldsCaughtCardCopyWithImpl<$Res>
    implements _$WhoHoldsCaughtCardCopyWith<$Res> {
  __$WhoHoldsCaughtCardCopyWithImpl(this._self, this._then);

  final _WhoHoldsCaughtCard _self;
  final $Res Function(_WhoHoldsCaughtCard) _then;

/// Create a copy of WhoHoldsCaughtCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? guesserId = null,Object? entityName = null,Object? points = null,}) {
  return _then(_WhoHoldsCaughtCard(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as WhoHoldsCard,guesserId: null == guesserId ? _self.guesserId : guesserId // ignore: cast_nullable_to_non_nullable
as String,entityName: null == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of WhoHoldsCaughtCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsCardCopyWith<$Res> get card {
  
  return $WhoHoldsCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}

/// @nodoc
mixin _$WhoHoldsStarMoment {

 String get participantId; int get stars; String? get lastEntityName; int? get lastOpenTiles;
/// Create a copy of WhoHoldsStarMoment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsStarMomentCopyWith<WhoHoldsStarMoment> get copyWith => _$WhoHoldsStarMomentCopyWithImpl<WhoHoldsStarMoment>(this as WhoHoldsStarMoment, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsStarMoment&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.lastEntityName, lastEntityName) || other.lastEntityName == lastEntityName)&&(identical(other.lastOpenTiles, lastOpenTiles) || other.lastOpenTiles == lastOpenTiles));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,stars,lastEntityName,lastOpenTiles);

@override
String toString() {
  return 'WhoHoldsStarMoment(participantId: $participantId, stars: $stars, lastEntityName: $lastEntityName, lastOpenTiles: $lastOpenTiles)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsStarMomentCopyWith<$Res>  {
  factory $WhoHoldsStarMomentCopyWith(WhoHoldsStarMoment value, $Res Function(WhoHoldsStarMoment) _then) = _$WhoHoldsStarMomentCopyWithImpl;
@useResult
$Res call({
 String participantId, int stars, String? lastEntityName, int? lastOpenTiles
});




}
/// @nodoc
class _$WhoHoldsStarMomentCopyWithImpl<$Res>
    implements $WhoHoldsStarMomentCopyWith<$Res> {
  _$WhoHoldsStarMomentCopyWithImpl(this._self, this._then);

  final WhoHoldsStarMoment _self;
  final $Res Function(WhoHoldsStarMoment) _then;

/// Create a copy of WhoHoldsStarMoment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? participantId = null,Object? stars = null,Object? lastEntityName = freezed,Object? lastOpenTiles = freezed,}) {
  return _then(_self.copyWith(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,lastEntityName: freezed == lastEntityName ? _self.lastEntityName : lastEntityName // ignore: cast_nullable_to_non_nullable
as String?,lastOpenTiles: freezed == lastOpenTiles ? _self.lastOpenTiles : lastOpenTiles // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WhoHoldsStarMoment].
extension WhoHoldsStarMomentPatterns on WhoHoldsStarMoment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsStarMoment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsStarMoment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsStarMoment value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsStarMoment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsStarMoment value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsStarMoment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String participantId,  int stars,  String? lastEntityName,  int? lastOpenTiles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsStarMoment() when $default != null:
return $default(_that.participantId,_that.stars,_that.lastEntityName,_that.lastOpenTiles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String participantId,  int stars,  String? lastEntityName,  int? lastOpenTiles)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsStarMoment():
return $default(_that.participantId,_that.stars,_that.lastEntityName,_that.lastOpenTiles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String participantId,  int stars,  String? lastEntityName,  int? lastOpenTiles)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsStarMoment() when $default != null:
return $default(_that.participantId,_that.stars,_that.lastEntityName,_that.lastOpenTiles);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsStarMoment implements WhoHoldsStarMoment {
  const _WhoHoldsStarMoment({required this.participantId, required this.stars, this.lastEntityName, this.lastOpenTiles});
  

@override final  String participantId;
@override final  int stars;
@override final  String? lastEntityName;
@override final  int? lastOpenTiles;

/// Create a copy of WhoHoldsStarMoment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsStarMomentCopyWith<_WhoHoldsStarMoment> get copyWith => __$WhoHoldsStarMomentCopyWithImpl<_WhoHoldsStarMoment>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsStarMoment&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.lastEntityName, lastEntityName) || other.lastEntityName == lastEntityName)&&(identical(other.lastOpenTiles, lastOpenTiles) || other.lastOpenTiles == lastOpenTiles));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,stars,lastEntityName,lastOpenTiles);

@override
String toString() {
  return 'WhoHoldsStarMoment(participantId: $participantId, stars: $stars, lastEntityName: $lastEntityName, lastOpenTiles: $lastOpenTiles)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsStarMomentCopyWith<$Res> implements $WhoHoldsStarMomentCopyWith<$Res> {
  factory _$WhoHoldsStarMomentCopyWith(_WhoHoldsStarMoment value, $Res Function(_WhoHoldsStarMoment) _then) = __$WhoHoldsStarMomentCopyWithImpl;
@override @useResult
$Res call({
 String participantId, int stars, String? lastEntityName, int? lastOpenTiles
});




}
/// @nodoc
class __$WhoHoldsStarMomentCopyWithImpl<$Res>
    implements _$WhoHoldsStarMomentCopyWith<$Res> {
  __$WhoHoldsStarMomentCopyWithImpl(this._self, this._then);

  final _WhoHoldsStarMoment _self;
  final $Res Function(_WhoHoldsStarMoment) _then;

/// Create a copy of WhoHoldsStarMoment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? participantId = null,Object? stars = null,Object? lastEntityName = freezed,Object? lastOpenTiles = freezed,}) {
  return _then(_WhoHoldsStarMoment(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,lastEntityName: freezed == lastEntityName ? _self.lastEntityName : lastEntityName // ignore: cast_nullable_to_non_nullable
as String?,lastOpenTiles: freezed == lastOpenTiles ? _self.lastOpenTiles : lastOpenTiles // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
