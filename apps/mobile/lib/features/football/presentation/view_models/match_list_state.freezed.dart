// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchListFilter {

 DateTime? get kickoffFrom; DateTime? get kickoffTo; String? get competitionId; MatchStatus? get status; int get pageSize;
/// Create a copy of MatchListFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchListFilterCopyWith<MatchListFilter> get copyWith => _$MatchListFilterCopyWithImpl<MatchListFilter>(this as MatchListFilter, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchListFilter&&(identical(other.kickoffFrom, kickoffFrom) || other.kickoffFrom == kickoffFrom)&&(identical(other.kickoffTo, kickoffTo) || other.kickoffTo == kickoffTo)&&(identical(other.competitionId, competitionId) || other.competitionId == competitionId)&&(identical(other.status, status) || other.status == status)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize));
}


@override
int get hashCode => Object.hash(runtimeType,kickoffFrom,kickoffTo,competitionId,status,pageSize);

@override
String toString() {
  return 'MatchListFilter(kickoffFrom: $kickoffFrom, kickoffTo: $kickoffTo, competitionId: $competitionId, status: $status, pageSize: $pageSize)';
}


}

/// @nodoc
abstract mixin class $MatchListFilterCopyWith<$Res>  {
  factory $MatchListFilterCopyWith(MatchListFilter value, $Res Function(MatchListFilter) _then) = _$MatchListFilterCopyWithImpl;
@useResult
$Res call({
 DateTime? kickoffFrom, DateTime? kickoffTo, String? competitionId, MatchStatus? status, int pageSize
});




}
/// @nodoc
class _$MatchListFilterCopyWithImpl<$Res>
    implements $MatchListFilterCopyWith<$Res> {
  _$MatchListFilterCopyWithImpl(this._self, this._then);

  final MatchListFilter _self;
  final $Res Function(MatchListFilter) _then;

/// Create a copy of MatchListFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kickoffFrom = freezed,Object? kickoffTo = freezed,Object? competitionId = freezed,Object? status = freezed,Object? pageSize = null,}) {
  return _then(_self.copyWith(
kickoffFrom: freezed == kickoffFrom ? _self.kickoffFrom : kickoffFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,kickoffTo: freezed == kickoffTo ? _self.kickoffTo : kickoffTo // ignore: cast_nullable_to_non_nullable
as DateTime?,competitionId: freezed == competitionId ? _self.competitionId : competitionId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus?,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchListFilter].
extension MatchListFilterPatterns on MatchListFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchListFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchListFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchListFilter value)  $default,){
final _that = this;
switch (_that) {
case _MatchListFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchListFilter value)?  $default,){
final _that = this;
switch (_that) {
case _MatchListFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime? kickoffFrom,  DateTime? kickoffTo,  String? competitionId,  MatchStatus? status,  int pageSize)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchListFilter() when $default != null:
return $default(_that.kickoffFrom,_that.kickoffTo,_that.competitionId,_that.status,_that.pageSize);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime? kickoffFrom,  DateTime? kickoffTo,  String? competitionId,  MatchStatus? status,  int pageSize)  $default,) {final _that = this;
switch (_that) {
case _MatchListFilter():
return $default(_that.kickoffFrom,_that.kickoffTo,_that.competitionId,_that.status,_that.pageSize);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime? kickoffFrom,  DateTime? kickoffTo,  String? competitionId,  MatchStatus? status,  int pageSize)?  $default,) {final _that = this;
switch (_that) {
case _MatchListFilter() when $default != null:
return $default(_that.kickoffFrom,_that.kickoffTo,_that.competitionId,_that.status,_that.pageSize);case _:
  return null;

}
}

}

/// @nodoc


class _MatchListFilter implements MatchListFilter {
  const _MatchListFilter({this.kickoffFrom, this.kickoffTo, this.competitionId, this.status, this.pageSize = 20});
  

@override final  DateTime? kickoffFrom;
@override final  DateTime? kickoffTo;
@override final  String? competitionId;
@override final  MatchStatus? status;
@override@JsonKey() final  int pageSize;

/// Create a copy of MatchListFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchListFilterCopyWith<_MatchListFilter> get copyWith => __$MatchListFilterCopyWithImpl<_MatchListFilter>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchListFilter&&(identical(other.kickoffFrom, kickoffFrom) || other.kickoffFrom == kickoffFrom)&&(identical(other.kickoffTo, kickoffTo) || other.kickoffTo == kickoffTo)&&(identical(other.competitionId, competitionId) || other.competitionId == competitionId)&&(identical(other.status, status) || other.status == status)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize));
}


@override
int get hashCode => Object.hash(runtimeType,kickoffFrom,kickoffTo,competitionId,status,pageSize);

@override
String toString() {
  return 'MatchListFilter(kickoffFrom: $kickoffFrom, kickoffTo: $kickoffTo, competitionId: $competitionId, status: $status, pageSize: $pageSize)';
}


}

/// @nodoc
abstract mixin class _$MatchListFilterCopyWith<$Res> implements $MatchListFilterCopyWith<$Res> {
  factory _$MatchListFilterCopyWith(_MatchListFilter value, $Res Function(_MatchListFilter) _then) = __$MatchListFilterCopyWithImpl;
@override @useResult
$Res call({
 DateTime? kickoffFrom, DateTime? kickoffTo, String? competitionId, MatchStatus? status, int pageSize
});




}
/// @nodoc
class __$MatchListFilterCopyWithImpl<$Res>
    implements _$MatchListFilterCopyWith<$Res> {
  __$MatchListFilterCopyWithImpl(this._self, this._then);

  final _MatchListFilter _self;
  final $Res Function(_MatchListFilter) _then;

/// Create a copy of MatchListFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kickoffFrom = freezed,Object? kickoffTo = freezed,Object? competitionId = freezed,Object? status = freezed,Object? pageSize = null,}) {
  return _then(_MatchListFilter(
kickoffFrom: freezed == kickoffFrom ? _self.kickoffFrom : kickoffFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,kickoffTo: freezed == kickoffTo ? _self.kickoffTo : kickoffTo // ignore: cast_nullable_to_non_nullable
as DateTime?,competitionId: freezed == competitionId ? _self.competitionId : competitionId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus?,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$MatchList {

 List<MatchSummary> get matches; String? get nextCursor;
/// Create a copy of MatchList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchListCopyWith<MatchList> get copyWith => _$MatchListCopyWithImpl<MatchList>(this as MatchList, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchList&&const DeepCollectionEquality().equals(other.matches, matches)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(matches),nextCursor);

@override
String toString() {
  return 'MatchList(matches: $matches, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $MatchListCopyWith<$Res>  {
  factory $MatchListCopyWith(MatchList value, $Res Function(MatchList) _then) = _$MatchListCopyWithImpl;
@useResult
$Res call({
 List<MatchSummary> matches, String? nextCursor
});




}
/// @nodoc
class _$MatchListCopyWithImpl<$Res>
    implements $MatchListCopyWith<$Res> {
  _$MatchListCopyWithImpl(this._self, this._then);

  final MatchList _self;
  final $Res Function(MatchList) _then;

/// Create a copy of MatchList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? matches = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
matches: null == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<MatchSummary>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchList].
extension MatchListPatterns on MatchList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchList value)  $default,){
final _that = this;
switch (_that) {
case _MatchList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchList value)?  $default,){
final _that = this;
switch (_that) {
case _MatchList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MatchSummary> matches,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchList() when $default != null:
return $default(_that.matches,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MatchSummary> matches,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _MatchList():
return $default(_that.matches,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MatchSummary> matches,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _MatchList() when $default != null:
return $default(_that.matches,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _MatchList extends MatchList {
  const _MatchList({required final  List<MatchSummary> matches, required this.nextCursor}): _matches = matches,super._();
  

 final  List<MatchSummary> _matches;
@override List<MatchSummary> get matches {
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matches);
}

@override final  String? nextCursor;

/// Create a copy of MatchList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchListCopyWith<_MatchList> get copyWith => __$MatchListCopyWithImpl<_MatchList>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchList&&const DeepCollectionEquality().equals(other._matches, _matches)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_matches),nextCursor);

@override
String toString() {
  return 'MatchList(matches: $matches, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$MatchListCopyWith<$Res> implements $MatchListCopyWith<$Res> {
  factory _$MatchListCopyWith(_MatchList value, $Res Function(_MatchList) _then) = __$MatchListCopyWithImpl;
@override @useResult
$Res call({
 List<MatchSummary> matches, String? nextCursor
});




}
/// @nodoc
class __$MatchListCopyWithImpl<$Res>
    implements _$MatchListCopyWith<$Res> {
  __$MatchListCopyWithImpl(this._self, this._then);

  final _MatchList _self;
  final $Res Function(_MatchList) _then;

/// Create a copy of MatchList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matches = null,Object? nextCursor = freezed,}) {
  return _then(_MatchList(
matches: null == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<MatchSummary>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
