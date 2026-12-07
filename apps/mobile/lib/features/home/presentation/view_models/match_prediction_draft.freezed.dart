// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_prediction_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchPredictionDraft {

 int get homeGoals; int get awayGoals; String? get motmPlayerId;/// This prediction should hold the week's double (DEC-104).
 bool get isDouble;/// The draft equals what the server last confirmed.
 bool get isSaved; bool get isSaving;
/// Create a copy of MatchPredictionDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchPredictionDraftCopyWith<MatchPredictionDraft> get copyWith => _$MatchPredictionDraftCopyWithImpl<MatchPredictionDraft>(this as MatchPredictionDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchPredictionDraft&&(identical(other.homeGoals, homeGoals) || other.homeGoals == homeGoals)&&(identical(other.awayGoals, awayGoals) || other.awayGoals == awayGoals)&&(identical(other.motmPlayerId, motmPlayerId) || other.motmPlayerId == motmPlayerId)&&(identical(other.isDouble, isDouble) || other.isDouble == isDouble)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving));
}


@override
int get hashCode => Object.hash(runtimeType,homeGoals,awayGoals,motmPlayerId,isDouble,isSaved,isSaving);

@override
String toString() {
  return 'MatchPredictionDraft(homeGoals: $homeGoals, awayGoals: $awayGoals, motmPlayerId: $motmPlayerId, isDouble: $isDouble, isSaved: $isSaved, isSaving: $isSaving)';
}


}

/// @nodoc
abstract mixin class $MatchPredictionDraftCopyWith<$Res>  {
  factory $MatchPredictionDraftCopyWith(MatchPredictionDraft value, $Res Function(MatchPredictionDraft) _then) = _$MatchPredictionDraftCopyWithImpl;
@useResult
$Res call({
 int homeGoals, int awayGoals, String? motmPlayerId, bool isDouble, bool isSaved, bool isSaving
});




}
/// @nodoc
class _$MatchPredictionDraftCopyWithImpl<$Res>
    implements $MatchPredictionDraftCopyWith<$Res> {
  _$MatchPredictionDraftCopyWithImpl(this._self, this._then);

  final MatchPredictionDraft _self;
  final $Res Function(MatchPredictionDraft) _then;

/// Create a copy of MatchPredictionDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? homeGoals = null,Object? awayGoals = null,Object? motmPlayerId = freezed,Object? isDouble = null,Object? isSaved = null,Object? isSaving = null,}) {
  return _then(_self.copyWith(
homeGoals: null == homeGoals ? _self.homeGoals : homeGoals // ignore: cast_nullable_to_non_nullable
as int,awayGoals: null == awayGoals ? _self.awayGoals : awayGoals // ignore: cast_nullable_to_non_nullable
as int,motmPlayerId: freezed == motmPlayerId ? _self.motmPlayerId : motmPlayerId // ignore: cast_nullable_to_non_nullable
as String?,isDouble: null == isDouble ? _self.isDouble : isDouble // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchPredictionDraft].
extension MatchPredictionDraftPatterns on MatchPredictionDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchPredictionDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchPredictionDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchPredictionDraft value)  $default,){
final _that = this;
switch (_that) {
case _MatchPredictionDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchPredictionDraft value)?  $default,){
final _that = this;
switch (_that) {
case _MatchPredictionDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int homeGoals,  int awayGoals,  String? motmPlayerId,  bool isDouble,  bool isSaved,  bool isSaving)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchPredictionDraft() when $default != null:
return $default(_that.homeGoals,_that.awayGoals,_that.motmPlayerId,_that.isDouble,_that.isSaved,_that.isSaving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int homeGoals,  int awayGoals,  String? motmPlayerId,  bool isDouble,  bool isSaved,  bool isSaving)  $default,) {final _that = this;
switch (_that) {
case _MatchPredictionDraft():
return $default(_that.homeGoals,_that.awayGoals,_that.motmPlayerId,_that.isDouble,_that.isSaved,_that.isSaving);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int homeGoals,  int awayGoals,  String? motmPlayerId,  bool isDouble,  bool isSaved,  bool isSaving)?  $default,) {final _that = this;
switch (_that) {
case _MatchPredictionDraft() when $default != null:
return $default(_that.homeGoals,_that.awayGoals,_that.motmPlayerId,_that.isDouble,_that.isSaved,_that.isSaving);case _:
  return null;

}
}

}

/// @nodoc


class _MatchPredictionDraft extends MatchPredictionDraft {
  const _MatchPredictionDraft({required this.homeGoals, required this.awayGoals, this.motmPlayerId, this.isDouble = false, this.isSaved = false, this.isSaving = false}): super._();
  

@override final  int homeGoals;
@override final  int awayGoals;
@override final  String? motmPlayerId;
/// This prediction should hold the week's double (DEC-104).
@override@JsonKey() final  bool isDouble;
/// The draft equals what the server last confirmed.
@override@JsonKey() final  bool isSaved;
@override@JsonKey() final  bool isSaving;

/// Create a copy of MatchPredictionDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchPredictionDraftCopyWith<_MatchPredictionDraft> get copyWith => __$MatchPredictionDraftCopyWithImpl<_MatchPredictionDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchPredictionDraft&&(identical(other.homeGoals, homeGoals) || other.homeGoals == homeGoals)&&(identical(other.awayGoals, awayGoals) || other.awayGoals == awayGoals)&&(identical(other.motmPlayerId, motmPlayerId) || other.motmPlayerId == motmPlayerId)&&(identical(other.isDouble, isDouble) || other.isDouble == isDouble)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving));
}


@override
int get hashCode => Object.hash(runtimeType,homeGoals,awayGoals,motmPlayerId,isDouble,isSaved,isSaving);

@override
String toString() {
  return 'MatchPredictionDraft(homeGoals: $homeGoals, awayGoals: $awayGoals, motmPlayerId: $motmPlayerId, isDouble: $isDouble, isSaved: $isSaved, isSaving: $isSaving)';
}


}

/// @nodoc
abstract mixin class _$MatchPredictionDraftCopyWith<$Res> implements $MatchPredictionDraftCopyWith<$Res> {
  factory _$MatchPredictionDraftCopyWith(_MatchPredictionDraft value, $Res Function(_MatchPredictionDraft) _then) = __$MatchPredictionDraftCopyWithImpl;
@override @useResult
$Res call({
 int homeGoals, int awayGoals, String? motmPlayerId, bool isDouble, bool isSaved, bool isSaving
});




}
/// @nodoc
class __$MatchPredictionDraftCopyWithImpl<$Res>
    implements _$MatchPredictionDraftCopyWith<$Res> {
  __$MatchPredictionDraftCopyWithImpl(this._self, this._then);

  final _MatchPredictionDraft _self;
  final $Res Function(_MatchPredictionDraft) _then;

/// Create a copy of MatchPredictionDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? homeGoals = null,Object? awayGoals = null,Object? motmPlayerId = freezed,Object? isDouble = null,Object? isSaved = null,Object? isSaving = null,}) {
  return _then(_MatchPredictionDraft(
homeGoals: null == homeGoals ? _self.homeGoals : homeGoals // ignore: cast_nullable_to_non_nullable
as int,awayGoals: null == awayGoals ? _self.awayGoals : awayGoals // ignore: cast_nullable_to_non_nullable
as int,motmPlayerId: freezed == motmPlayerId ? _self.motmPlayerId : motmPlayerId // ignore: cast_nullable_to_non_nullable
as String?,isDouble: null == isDouble ? _self.isDouble : isDouble // ignore: cast_nullable_to_non_nullable
as bool,isSaved: null == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
