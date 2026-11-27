// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_rank.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MyRank {

/// `null`: the player has no points in this period yet.
 int? get rank; int get points;/// The player's row with two neighbours on each side.
 List<LeaderboardRow> get around;
/// Create a copy of MyRank
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyRankCopyWith<MyRank> get copyWith => _$MyRankCopyWithImpl<MyRank>(this as MyRank, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyRank&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.points, points) || other.points == points)&&const DeepCollectionEquality().equals(other.around, around));
}


@override
int get hashCode => Object.hash(runtimeType,rank,points,const DeepCollectionEquality().hash(around));

@override
String toString() {
  return 'MyRank(rank: $rank, points: $points, around: $around)';
}


}

/// @nodoc
abstract mixin class $MyRankCopyWith<$Res>  {
  factory $MyRankCopyWith(MyRank value, $Res Function(MyRank) _then) = _$MyRankCopyWithImpl;
@useResult
$Res call({
 int? rank, int points, List<LeaderboardRow> around
});




}
/// @nodoc
class _$MyRankCopyWithImpl<$Res>
    implements $MyRankCopyWith<$Res> {
  _$MyRankCopyWithImpl(this._self, this._then);

  final MyRank _self;
  final $Res Function(MyRank) _then;

/// Create a copy of MyRank
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rank = freezed,Object? points = null,Object? around = null,}) {
  return _then(_self.copyWith(
rank: freezed == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int?,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,around: null == around ? _self.around : around // ignore: cast_nullable_to_non_nullable
as List<LeaderboardRow>,
  ));
}

}


/// Adds pattern-matching-related methods to [MyRank].
extension MyRankPatterns on MyRank {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyRank value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyRank() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyRank value)  $default,){
final _that = this;
switch (_that) {
case _MyRank():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyRank value)?  $default,){
final _that = this;
switch (_that) {
case _MyRank() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? rank,  int points,  List<LeaderboardRow> around)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyRank() when $default != null:
return $default(_that.rank,_that.points,_that.around);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? rank,  int points,  List<LeaderboardRow> around)  $default,) {final _that = this;
switch (_that) {
case _MyRank():
return $default(_that.rank,_that.points,_that.around);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? rank,  int points,  List<LeaderboardRow> around)?  $default,) {final _that = this;
switch (_that) {
case _MyRank() when $default != null:
return $default(_that.rank,_that.points,_that.around);case _:
  return null;

}
}

}

/// @nodoc


class _MyRank implements MyRank {
  const _MyRank({required this.rank, required this.points, required final  List<LeaderboardRow> around}): _around = around;
  

/// `null`: the player has no points in this period yet.
@override final  int? rank;
@override final  int points;
/// The player's row with two neighbours on each side.
 final  List<LeaderboardRow> _around;
/// The player's row with two neighbours on each side.
@override List<LeaderboardRow> get around {
  if (_around is EqualUnmodifiableListView) return _around;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_around);
}


/// Create a copy of MyRank
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyRankCopyWith<_MyRank> get copyWith => __$MyRankCopyWithImpl<_MyRank>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyRank&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.points, points) || other.points == points)&&const DeepCollectionEquality().equals(other._around, _around));
}


@override
int get hashCode => Object.hash(runtimeType,rank,points,const DeepCollectionEquality().hash(_around));

@override
String toString() {
  return 'MyRank(rank: $rank, points: $points, around: $around)';
}


}

/// @nodoc
abstract mixin class _$MyRankCopyWith<$Res> implements $MyRankCopyWith<$Res> {
  factory _$MyRankCopyWith(_MyRank value, $Res Function(_MyRank) _then) = __$MyRankCopyWithImpl;
@override @useResult
$Res call({
 int? rank, int points, List<LeaderboardRow> around
});




}
/// @nodoc
class __$MyRankCopyWithImpl<$Res>
    implements _$MyRankCopyWith<$Res> {
  __$MyRankCopyWithImpl(this._self, this._then);

  final _MyRank _self;
  final $Res Function(_MyRank) _then;

/// Create a copy of MyRank
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rank = freezed,Object? points = null,Object? around = null,}) {
  return _then(_MyRank(
rank: freezed == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int?,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,around: null == around ? _self._around : around // ignore: cast_nullable_to_non_nullable
as List<LeaderboardRow>,
  ));
}


}

// dart format on
