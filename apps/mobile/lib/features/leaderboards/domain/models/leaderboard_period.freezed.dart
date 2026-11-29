// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_period.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LeaderboardPeriod {

 LeaderboardKind? get kind; String get key; DateTime get startsAt;/// `null` for the all-time board.
 DateTime? get endsAt; LeaderboardPeriodStatus get status;
/// Create a copy of LeaderboardPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeaderboardPeriodCopyWith<LeaderboardPeriod> get copyWith => _$LeaderboardPeriodCopyWithImpl<LeaderboardPeriod>(this as LeaderboardPeriod, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeaderboardPeriod&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.key, key) || other.key == key)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,kind,key,startsAt,endsAt,status);

@override
String toString() {
  return 'LeaderboardPeriod(kind: $kind, key: $key, startsAt: $startsAt, endsAt: $endsAt, status: $status)';
}


}

/// @nodoc
abstract mixin class $LeaderboardPeriodCopyWith<$Res>  {
  factory $LeaderboardPeriodCopyWith(LeaderboardPeriod value, $Res Function(LeaderboardPeriod) _then) = _$LeaderboardPeriodCopyWithImpl;
@useResult
$Res call({
 LeaderboardKind? kind, String key, DateTime startsAt, DateTime? endsAt, LeaderboardPeriodStatus status
});




}
/// @nodoc
class _$LeaderboardPeriodCopyWithImpl<$Res>
    implements $LeaderboardPeriodCopyWith<$Res> {
  _$LeaderboardPeriodCopyWithImpl(this._self, this._then);

  final LeaderboardPeriod _self;
  final $Res Function(LeaderboardPeriod) _then;

/// Create a copy of LeaderboardPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = freezed,Object? key = null,Object? startsAt = null,Object? endsAt = freezed,Object? status = null,}) {
  return _then(_self.copyWith(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as LeaderboardKind?,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LeaderboardPeriodStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [LeaderboardPeriod].
extension LeaderboardPeriodPatterns on LeaderboardPeriod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeaderboardPeriod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeaderboardPeriod() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeaderboardPeriod value)  $default,){
final _that = this;
switch (_that) {
case _LeaderboardPeriod():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeaderboardPeriod value)?  $default,){
final _that = this;
switch (_that) {
case _LeaderboardPeriod() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LeaderboardKind? kind,  String key,  DateTime startsAt,  DateTime? endsAt,  LeaderboardPeriodStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeaderboardPeriod() when $default != null:
return $default(_that.kind,_that.key,_that.startsAt,_that.endsAt,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LeaderboardKind? kind,  String key,  DateTime startsAt,  DateTime? endsAt,  LeaderboardPeriodStatus status)  $default,) {final _that = this;
switch (_that) {
case _LeaderboardPeriod():
return $default(_that.kind,_that.key,_that.startsAt,_that.endsAt,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LeaderboardKind? kind,  String key,  DateTime startsAt,  DateTime? endsAt,  LeaderboardPeriodStatus status)?  $default,) {final _that = this;
switch (_that) {
case _LeaderboardPeriod() when $default != null:
return $default(_that.kind,_that.key,_that.startsAt,_that.endsAt,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _LeaderboardPeriod implements LeaderboardPeriod {
  const _LeaderboardPeriod({required this.kind, required this.key, required this.startsAt, required this.endsAt, required this.status});
  

@override final  LeaderboardKind? kind;
@override final  String key;
@override final  DateTime startsAt;
/// `null` for the all-time board.
@override final  DateTime? endsAt;
@override final  LeaderboardPeriodStatus status;

/// Create a copy of LeaderboardPeriod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeaderboardPeriodCopyWith<_LeaderboardPeriod> get copyWith => __$LeaderboardPeriodCopyWithImpl<_LeaderboardPeriod>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeaderboardPeriod&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.key, key) || other.key == key)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,kind,key,startsAt,endsAt,status);

@override
String toString() {
  return 'LeaderboardPeriod(kind: $kind, key: $key, startsAt: $startsAt, endsAt: $endsAt, status: $status)';
}


}

/// @nodoc
abstract mixin class _$LeaderboardPeriodCopyWith<$Res> implements $LeaderboardPeriodCopyWith<$Res> {
  factory _$LeaderboardPeriodCopyWith(_LeaderboardPeriod value, $Res Function(_LeaderboardPeriod) _then) = __$LeaderboardPeriodCopyWithImpl;
@override @useResult
$Res call({
 LeaderboardKind? kind, String key, DateTime startsAt, DateTime? endsAt, LeaderboardPeriodStatus status
});




}
/// @nodoc
class __$LeaderboardPeriodCopyWithImpl<$Res>
    implements _$LeaderboardPeriodCopyWith<$Res> {
  __$LeaderboardPeriodCopyWithImpl(this._self, this._then);

  final _LeaderboardPeriod _self;
  final $Res Function(_LeaderboardPeriod) _then;

/// Create a copy of LeaderboardPeriod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = freezed,Object? key = null,Object? startsAt = null,Object? endsAt = freezed,Object? status = null,}) {
  return _then(_LeaderboardPeriod(
kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as LeaderboardKind?,key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LeaderboardPeriodStatus,
  ));
}


}

// dart format on
