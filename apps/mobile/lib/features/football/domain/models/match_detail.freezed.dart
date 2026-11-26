// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchDetail {

 MatchSummary get match;/// The server clock when the response was built: countdowns use it, not the device clock.
 DateTime get serverTime; DateTime? get endedAt;
/// Create a copy of MatchDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchDetailCopyWith<MatchDetail> get copyWith => _$MatchDetailCopyWithImpl<MatchDetail>(this as MatchDetail, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchDetail&&(identical(other.match, match) || other.match == match)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt));
}


@override
int get hashCode => Object.hash(runtimeType,match,serverTime,endedAt);

@override
String toString() {
  return 'MatchDetail(match: $match, serverTime: $serverTime, endedAt: $endedAt)';
}


}

/// @nodoc
abstract mixin class $MatchDetailCopyWith<$Res>  {
  factory $MatchDetailCopyWith(MatchDetail value, $Res Function(MatchDetail) _then) = _$MatchDetailCopyWithImpl;
@useResult
$Res call({
 MatchSummary match, DateTime serverTime, DateTime? endedAt
});


$MatchSummaryCopyWith<$Res> get match;

}
/// @nodoc
class _$MatchDetailCopyWithImpl<$Res>
    implements $MatchDetailCopyWith<$Res> {
  _$MatchDetailCopyWithImpl(this._self, this._then);

  final MatchDetail _self;
  final $Res Function(MatchDetail) _then;

/// Create a copy of MatchDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? match = null,Object? serverTime = null,Object? endedAt = freezed,}) {
  return _then(_self.copyWith(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as MatchSummary,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of MatchDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchSummaryCopyWith<$Res> get match {
  
  return $MatchSummaryCopyWith<$Res>(_self.match, (value) {
    return _then(_self.copyWith(match: value));
  });
}
}


/// Adds pattern-matching-related methods to [MatchDetail].
extension MatchDetailPatterns on MatchDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchDetail value)  $default,){
final _that = this;
switch (_that) {
case _MatchDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchDetail value)?  $default,){
final _that = this;
switch (_that) {
case _MatchDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MatchSummary match,  DateTime serverTime,  DateTime? endedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchDetail() when $default != null:
return $default(_that.match,_that.serverTime,_that.endedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MatchSummary match,  DateTime serverTime,  DateTime? endedAt)  $default,) {final _that = this;
switch (_that) {
case _MatchDetail():
return $default(_that.match,_that.serverTime,_that.endedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MatchSummary match,  DateTime serverTime,  DateTime? endedAt)?  $default,) {final _that = this;
switch (_that) {
case _MatchDetail() when $default != null:
return $default(_that.match,_that.serverTime,_that.endedAt);case _:
  return null;

}
}

}

/// @nodoc


class _MatchDetail implements MatchDetail {
  const _MatchDetail({required this.match, required this.serverTime, this.endedAt});
  

@override final  MatchSummary match;
/// The server clock when the response was built: countdowns use it, not the device clock.
@override final  DateTime serverTime;
@override final  DateTime? endedAt;

/// Create a copy of MatchDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchDetailCopyWith<_MatchDetail> get copyWith => __$MatchDetailCopyWithImpl<_MatchDetail>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchDetail&&(identical(other.match, match) || other.match == match)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt));
}


@override
int get hashCode => Object.hash(runtimeType,match,serverTime,endedAt);

@override
String toString() {
  return 'MatchDetail(match: $match, serverTime: $serverTime, endedAt: $endedAt)';
}


}

/// @nodoc
abstract mixin class _$MatchDetailCopyWith<$Res> implements $MatchDetailCopyWith<$Res> {
  factory _$MatchDetailCopyWith(_MatchDetail value, $Res Function(_MatchDetail) _then) = __$MatchDetailCopyWithImpl;
@override @useResult
$Res call({
 MatchSummary match, DateTime serverTime, DateTime? endedAt
});


@override $MatchSummaryCopyWith<$Res> get match;

}
/// @nodoc
class __$MatchDetailCopyWithImpl<$Res>
    implements _$MatchDetailCopyWith<$Res> {
  __$MatchDetailCopyWithImpl(this._self, this._then);

  final _MatchDetail _self;
  final $Res Function(_MatchDetail) _then;

/// Create a copy of MatchDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? match = null,Object? serverTime = null,Object? endedAt = freezed,}) {
  return _then(_MatchDetail(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as MatchSummary,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of MatchDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchSummaryCopyWith<$Res> get match {
  
  return $MatchSummaryCopyWith<$Res>(_self.match, (value) {
    return _then(_self.copyWith(match: value));
  });
}
}

// dart format on
