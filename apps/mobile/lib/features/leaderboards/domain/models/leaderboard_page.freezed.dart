// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LeaderboardPage {

 LeaderboardPeriod get period; LeaderboardCategory? get category; List<LeaderboardRow> get rows; String? get nextCursor;
/// Create a copy of LeaderboardPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeaderboardPageCopyWith<LeaderboardPage> get copyWith => _$LeaderboardPageCopyWithImpl<LeaderboardPage>(this as LeaderboardPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeaderboardPage&&(identical(other.period, period) || other.period == period)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.rows, rows)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,period,category,const DeepCollectionEquality().hash(rows),nextCursor);

@override
String toString() {
  return 'LeaderboardPage(period: $period, category: $category, rows: $rows, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $LeaderboardPageCopyWith<$Res>  {
  factory $LeaderboardPageCopyWith(LeaderboardPage value, $Res Function(LeaderboardPage) _then) = _$LeaderboardPageCopyWithImpl;
@useResult
$Res call({
 LeaderboardPeriod period, LeaderboardCategory? category, List<LeaderboardRow> rows, String? nextCursor
});


$LeaderboardPeriodCopyWith<$Res> get period;

}
/// @nodoc
class _$LeaderboardPageCopyWithImpl<$Res>
    implements $LeaderboardPageCopyWith<$Res> {
  _$LeaderboardPageCopyWithImpl(this._self, this._then);

  final LeaderboardPage _self;
  final $Res Function(LeaderboardPage) _then;

/// Create a copy of LeaderboardPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? period = null,Object? category = freezed,Object? rows = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as LeaderboardPeriod,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as LeaderboardCategory?,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<LeaderboardRow>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of LeaderboardPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LeaderboardPeriodCopyWith<$Res> get period {
  
  return $LeaderboardPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}


/// Adds pattern-matching-related methods to [LeaderboardPage].
extension LeaderboardPagePatterns on LeaderboardPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeaderboardPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeaderboardPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeaderboardPage value)  $default,){
final _that = this;
switch (_that) {
case _LeaderboardPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeaderboardPage value)?  $default,){
final _that = this;
switch (_that) {
case _LeaderboardPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LeaderboardPeriod period,  LeaderboardCategory? category,  List<LeaderboardRow> rows,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeaderboardPage() when $default != null:
return $default(_that.period,_that.category,_that.rows,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LeaderboardPeriod period,  LeaderboardCategory? category,  List<LeaderboardRow> rows,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _LeaderboardPage():
return $default(_that.period,_that.category,_that.rows,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LeaderboardPeriod period,  LeaderboardCategory? category,  List<LeaderboardRow> rows,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _LeaderboardPage() when $default != null:
return $default(_that.period,_that.category,_that.rows,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _LeaderboardPage extends LeaderboardPage {
  const _LeaderboardPage({required this.period, required this.category, required final  List<LeaderboardRow> rows, required this.nextCursor}): _rows = rows,super._();
  

@override final  LeaderboardPeriod period;
@override final  LeaderboardCategory? category;
 final  List<LeaderboardRow> _rows;
@override List<LeaderboardRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

@override final  String? nextCursor;

/// Create a copy of LeaderboardPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeaderboardPageCopyWith<_LeaderboardPage> get copyWith => __$LeaderboardPageCopyWithImpl<_LeaderboardPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeaderboardPage&&(identical(other.period, period) || other.period == period)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other._rows, _rows)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,period,category,const DeepCollectionEquality().hash(_rows),nextCursor);

@override
String toString() {
  return 'LeaderboardPage(period: $period, category: $category, rows: $rows, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$LeaderboardPageCopyWith<$Res> implements $LeaderboardPageCopyWith<$Res> {
  factory _$LeaderboardPageCopyWith(_LeaderboardPage value, $Res Function(_LeaderboardPage) _then) = __$LeaderboardPageCopyWithImpl;
@override @useResult
$Res call({
 LeaderboardPeriod period, LeaderboardCategory? category, List<LeaderboardRow> rows, String? nextCursor
});


@override $LeaderboardPeriodCopyWith<$Res> get period;

}
/// @nodoc
class __$LeaderboardPageCopyWithImpl<$Res>
    implements _$LeaderboardPageCopyWith<$Res> {
  __$LeaderboardPageCopyWithImpl(this._self, this._then);

  final _LeaderboardPage _self;
  final $Res Function(_LeaderboardPage) _then;

/// Create a copy of LeaderboardPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? period = null,Object? category = freezed,Object? rows = null,Object? nextCursor = freezed,}) {
  return _then(_LeaderboardPage(
period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as LeaderboardPeriod,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as LeaderboardCategory?,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<LeaderboardRow>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of LeaderboardPage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LeaderboardPeriodCopyWith<$Res> get period {
  
  return $LeaderboardPeriodCopyWith<$Res>(_self.period, (value) {
    return _then(_self.copyWith(period: value));
  });
}
}

// dart format on
