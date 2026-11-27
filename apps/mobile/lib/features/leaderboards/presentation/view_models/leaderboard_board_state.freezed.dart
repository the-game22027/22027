// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_board_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LeaderboardBoardState {

 List<LeaderboardRow> get rows; MyRank get myRank; String? get nextCursor;
/// Create a copy of LeaderboardBoardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeaderboardBoardStateCopyWith<LeaderboardBoardState> get copyWith => _$LeaderboardBoardStateCopyWithImpl<LeaderboardBoardState>(this as LeaderboardBoardState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeaderboardBoardState&&const DeepCollectionEquality().equals(other.rows, rows)&&(identical(other.myRank, myRank) || other.myRank == myRank)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(rows),myRank,nextCursor);

@override
String toString() {
  return 'LeaderboardBoardState(rows: $rows, myRank: $myRank, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $LeaderboardBoardStateCopyWith<$Res>  {
  factory $LeaderboardBoardStateCopyWith(LeaderboardBoardState value, $Res Function(LeaderboardBoardState) _then) = _$LeaderboardBoardStateCopyWithImpl;
@useResult
$Res call({
 List<LeaderboardRow> rows, MyRank myRank, String? nextCursor
});


$MyRankCopyWith<$Res> get myRank;

}
/// @nodoc
class _$LeaderboardBoardStateCopyWithImpl<$Res>
    implements $LeaderboardBoardStateCopyWith<$Res> {
  _$LeaderboardBoardStateCopyWithImpl(this._self, this._then);

  final LeaderboardBoardState _self;
  final $Res Function(LeaderboardBoardState) _then;

/// Create a copy of LeaderboardBoardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rows = null,Object? myRank = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<LeaderboardRow>,myRank: null == myRank ? _self.myRank : myRank // ignore: cast_nullable_to_non_nullable
as MyRank,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of LeaderboardBoardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyRankCopyWith<$Res> get myRank {
  
  return $MyRankCopyWith<$Res>(_self.myRank, (value) {
    return _then(_self.copyWith(myRank: value));
  });
}
}


/// Adds pattern-matching-related methods to [LeaderboardBoardState].
extension LeaderboardBoardStatePatterns on LeaderboardBoardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeaderboardBoardState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeaderboardBoardState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeaderboardBoardState value)  $default,){
final _that = this;
switch (_that) {
case _LeaderboardBoardState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeaderboardBoardState value)?  $default,){
final _that = this;
switch (_that) {
case _LeaderboardBoardState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<LeaderboardRow> rows,  MyRank myRank,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeaderboardBoardState() when $default != null:
return $default(_that.rows,_that.myRank,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<LeaderboardRow> rows,  MyRank myRank,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _LeaderboardBoardState():
return $default(_that.rows,_that.myRank,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<LeaderboardRow> rows,  MyRank myRank,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _LeaderboardBoardState() when $default != null:
return $default(_that.rows,_that.myRank,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _LeaderboardBoardState extends LeaderboardBoardState {
  const _LeaderboardBoardState({required final  List<LeaderboardRow> rows, required this.myRank, required this.nextCursor}): _rows = rows,super._();
  

 final  List<LeaderboardRow> _rows;
@override List<LeaderboardRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

@override final  MyRank myRank;
@override final  String? nextCursor;

/// Create a copy of LeaderboardBoardState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeaderboardBoardStateCopyWith<_LeaderboardBoardState> get copyWith => __$LeaderboardBoardStateCopyWithImpl<_LeaderboardBoardState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeaderboardBoardState&&const DeepCollectionEquality().equals(other._rows, _rows)&&(identical(other.myRank, myRank) || other.myRank == myRank)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_rows),myRank,nextCursor);

@override
String toString() {
  return 'LeaderboardBoardState(rows: $rows, myRank: $myRank, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$LeaderboardBoardStateCopyWith<$Res> implements $LeaderboardBoardStateCopyWith<$Res> {
  factory _$LeaderboardBoardStateCopyWith(_LeaderboardBoardState value, $Res Function(_LeaderboardBoardState) _then) = __$LeaderboardBoardStateCopyWithImpl;
@override @useResult
$Res call({
 List<LeaderboardRow> rows, MyRank myRank, String? nextCursor
});


@override $MyRankCopyWith<$Res> get myRank;

}
/// @nodoc
class __$LeaderboardBoardStateCopyWithImpl<$Res>
    implements _$LeaderboardBoardStateCopyWith<$Res> {
  __$LeaderboardBoardStateCopyWithImpl(this._self, this._then);

  final _LeaderboardBoardState _self;
  final $Res Function(_LeaderboardBoardState) _then;

/// Create a copy of LeaderboardBoardState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rows = null,Object? myRank = null,Object? nextCursor = freezed,}) {
  return _then(_LeaderboardBoardState(
rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<LeaderboardRow>,myRank: null == myRank ? _self.myRank : myRank // ignore: cast_nullable_to_non_nullable
as MyRank,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of LeaderboardBoardState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyRankCopyWith<$Res> get myRank {
  
  return $MyRankCopyWith<$Res>(_self.myRank, (value) {
    return _then(_self.copyWith(myRank: value));
  });
}
}

// dart format on
