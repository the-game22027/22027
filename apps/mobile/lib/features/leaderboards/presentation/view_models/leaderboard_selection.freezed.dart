// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_selection.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LeaderboardSelection {

 LeaderboardKind get kind; LeaderboardCategory get category; String get periodKey;
/// Create a copy of LeaderboardSelection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeaderboardSelectionCopyWith<LeaderboardSelection> get copyWith => _$LeaderboardSelectionCopyWithImpl<LeaderboardSelection>(this as LeaderboardSelection, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeaderboardSelection&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.category, category) || other.category == category)&&(identical(other.periodKey, periodKey) || other.periodKey == periodKey));
}


@override
int get hashCode => Object.hash(runtimeType,kind,category,periodKey);

@override
String toString() {
  return 'LeaderboardSelection(kind: $kind, category: $category, periodKey: $periodKey)';
}


}

/// @nodoc
abstract mixin class $LeaderboardSelectionCopyWith<$Res>  {
  factory $LeaderboardSelectionCopyWith(LeaderboardSelection value, $Res Function(LeaderboardSelection) _then) = _$LeaderboardSelectionCopyWithImpl;
@useResult
$Res call({
 LeaderboardKind kind, LeaderboardCategory category, String periodKey
});




}
/// @nodoc
class _$LeaderboardSelectionCopyWithImpl<$Res>
    implements $LeaderboardSelectionCopyWith<$Res> {
  _$LeaderboardSelectionCopyWithImpl(this._self, this._then);

  final LeaderboardSelection _self;
  final $Res Function(LeaderboardSelection) _then;

/// Create a copy of LeaderboardSelection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? category = null,Object? periodKey = null,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as LeaderboardKind,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as LeaderboardCategory,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LeaderboardSelection].
extension LeaderboardSelectionPatterns on LeaderboardSelection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeaderboardSelection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeaderboardSelection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeaderboardSelection value)  $default,){
final _that = this;
switch (_that) {
case _LeaderboardSelection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeaderboardSelection value)?  $default,){
final _that = this;
switch (_that) {
case _LeaderboardSelection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LeaderboardKind kind,  LeaderboardCategory category,  String periodKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeaderboardSelection() when $default != null:
return $default(_that.kind,_that.category,_that.periodKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LeaderboardKind kind,  LeaderboardCategory category,  String periodKey)  $default,) {final _that = this;
switch (_that) {
case _LeaderboardSelection():
return $default(_that.kind,_that.category,_that.periodKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LeaderboardKind kind,  LeaderboardCategory category,  String periodKey)?  $default,) {final _that = this;
switch (_that) {
case _LeaderboardSelection() when $default != null:
return $default(_that.kind,_that.category,_that.periodKey);case _:
  return null;

}
}

}

/// @nodoc


class _LeaderboardSelection implements LeaderboardSelection {
  const _LeaderboardSelection({required this.kind, required this.category, this.periodKey = currentLeaderboardPeriodKey});
  

@override final  LeaderboardKind kind;
@override final  LeaderboardCategory category;
@override@JsonKey() final  String periodKey;

/// Create a copy of LeaderboardSelection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeaderboardSelectionCopyWith<_LeaderboardSelection> get copyWith => __$LeaderboardSelectionCopyWithImpl<_LeaderboardSelection>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeaderboardSelection&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.category, category) || other.category == category)&&(identical(other.periodKey, periodKey) || other.periodKey == periodKey));
}


@override
int get hashCode => Object.hash(runtimeType,kind,category,periodKey);

@override
String toString() {
  return 'LeaderboardSelection(kind: $kind, category: $category, periodKey: $periodKey)';
}


}

/// @nodoc
abstract mixin class _$LeaderboardSelectionCopyWith<$Res> implements $LeaderboardSelectionCopyWith<$Res> {
  factory _$LeaderboardSelectionCopyWith(_LeaderboardSelection value, $Res Function(_LeaderboardSelection) _then) = __$LeaderboardSelectionCopyWithImpl;
@override @useResult
$Res call({
 LeaderboardKind kind, LeaderboardCategory category, String periodKey
});




}
/// @nodoc
class __$LeaderboardSelectionCopyWithImpl<$Res>
    implements _$LeaderboardSelectionCopyWith<$Res> {
  __$LeaderboardSelectionCopyWithImpl(this._self, this._then);

  final _LeaderboardSelection _self;
  final $Res Function(_LeaderboardSelection) _then;

/// Create a copy of LeaderboardSelection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? category = null,Object? periodKey = null,}) {
  return _then(_LeaderboardSelection(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as LeaderboardKind,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as LeaderboardCategory,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
