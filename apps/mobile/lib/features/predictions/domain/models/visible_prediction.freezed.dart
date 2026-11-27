// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'visible_prediction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VisiblePrediction {

 String get matchId; List<PredictionPick> get picks; PredictionStatus get status; DateTime get updatedAt; int? get points;
/// Create a copy of VisiblePrediction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VisiblePredictionCopyWith<VisiblePrediction> get copyWith => _$VisiblePredictionCopyWithImpl<VisiblePrediction>(this as VisiblePrediction, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VisiblePrediction&&(identical(other.matchId, matchId) || other.matchId == matchId)&&const DeepCollectionEquality().equals(other.picks, picks)&&(identical(other.status, status) || other.status == status)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode => Object.hash(runtimeType,matchId,const DeepCollectionEquality().hash(picks),status,updatedAt,points);

@override
String toString() {
  return 'VisiblePrediction(matchId: $matchId, picks: $picks, status: $status, updatedAt: $updatedAt, points: $points)';
}


}

/// @nodoc
abstract mixin class $VisiblePredictionCopyWith<$Res>  {
  factory $VisiblePredictionCopyWith(VisiblePrediction value, $Res Function(VisiblePrediction) _then) = _$VisiblePredictionCopyWithImpl;
@useResult
$Res call({
 String matchId, List<PredictionPick> picks, PredictionStatus status, DateTime updatedAt, int? points
});




}
/// @nodoc
class _$VisiblePredictionCopyWithImpl<$Res>
    implements $VisiblePredictionCopyWith<$Res> {
  _$VisiblePredictionCopyWithImpl(this._self, this._then);

  final VisiblePrediction _self;
  final $Res Function(VisiblePrediction) _then;

/// Create a copy of VisiblePrediction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? matchId = null,Object? picks = null,Object? status = null,Object? updatedAt = null,Object? points = freezed,}) {
  return _then(_self.copyWith(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,picks: null == picks ? _self.picks : picks // ignore: cast_nullable_to_non_nullable
as List<PredictionPick>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PredictionStatus,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [VisiblePrediction].
extension VisiblePredictionPatterns on VisiblePrediction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VisiblePrediction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VisiblePrediction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VisiblePrediction value)  $default,){
final _that = this;
switch (_that) {
case _VisiblePrediction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VisiblePrediction value)?  $default,){
final _that = this;
switch (_that) {
case _VisiblePrediction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String matchId,  List<PredictionPick> picks,  PredictionStatus status,  DateTime updatedAt,  int? points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VisiblePrediction() when $default != null:
return $default(_that.matchId,_that.picks,_that.status,_that.updatedAt,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String matchId,  List<PredictionPick> picks,  PredictionStatus status,  DateTime updatedAt,  int? points)  $default,) {final _that = this;
switch (_that) {
case _VisiblePrediction():
return $default(_that.matchId,_that.picks,_that.status,_that.updatedAt,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String matchId,  List<PredictionPick> picks,  PredictionStatus status,  DateTime updatedAt,  int? points)?  $default,) {final _that = this;
switch (_that) {
case _VisiblePrediction() when $default != null:
return $default(_that.matchId,_that.picks,_that.status,_that.updatedAt,_that.points);case _:
  return null;

}
}

}

/// @nodoc


class _VisiblePrediction extends VisiblePrediction {
  const _VisiblePrediction({required this.matchId, required final  List<PredictionPick> picks, required this.status, required this.updatedAt, this.points}): _picks = picks,super._();
  

@override final  String matchId;
 final  List<PredictionPick> _picks;
@override List<PredictionPick> get picks {
  if (_picks is EqualUnmodifiableListView) return _picks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_picks);
}

@override final  PredictionStatus status;
@override final  DateTime updatedAt;
@override final  int? points;

/// Create a copy of VisiblePrediction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VisiblePredictionCopyWith<_VisiblePrediction> get copyWith => __$VisiblePredictionCopyWithImpl<_VisiblePrediction>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VisiblePrediction&&(identical(other.matchId, matchId) || other.matchId == matchId)&&const DeepCollectionEquality().equals(other._picks, _picks)&&(identical(other.status, status) || other.status == status)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode => Object.hash(runtimeType,matchId,const DeepCollectionEquality().hash(_picks),status,updatedAt,points);

@override
String toString() {
  return 'VisiblePrediction(matchId: $matchId, picks: $picks, status: $status, updatedAt: $updatedAt, points: $points)';
}


}

/// @nodoc
abstract mixin class _$VisiblePredictionCopyWith<$Res> implements $VisiblePredictionCopyWith<$Res> {
  factory _$VisiblePredictionCopyWith(_VisiblePrediction value, $Res Function(_VisiblePrediction) _then) = __$VisiblePredictionCopyWithImpl;
@override @useResult
$Res call({
 String matchId, List<PredictionPick> picks, PredictionStatus status, DateTime updatedAt, int? points
});




}
/// @nodoc
class __$VisiblePredictionCopyWithImpl<$Res>
    implements _$VisiblePredictionCopyWith<$Res> {
  __$VisiblePredictionCopyWithImpl(this._self, this._then);

  final _VisiblePrediction _self;
  final $Res Function(_VisiblePrediction) _then;

/// Create a copy of VisiblePrediction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchId = null,Object? picks = null,Object? status = null,Object? updatedAt = null,Object? points = freezed,}) {
  return _then(_VisiblePrediction(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,picks: null == picks ? _self._picks : picks // ignore: cast_nullable_to_non_nullable
as List<PredictionPick>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PredictionStatus,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$VisiblePredictionPage {

 List<VisiblePrediction> get items; String? get nextCursor;
/// Create a copy of VisiblePredictionPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VisiblePredictionPageCopyWith<VisiblePredictionPage> get copyWith => _$VisiblePredictionPageCopyWithImpl<VisiblePredictionPage>(this as VisiblePredictionPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VisiblePredictionPage&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),nextCursor);

@override
String toString() {
  return 'VisiblePredictionPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $VisiblePredictionPageCopyWith<$Res>  {
  factory $VisiblePredictionPageCopyWith(VisiblePredictionPage value, $Res Function(VisiblePredictionPage) _then) = _$VisiblePredictionPageCopyWithImpl;
@useResult
$Res call({
 List<VisiblePrediction> items, String? nextCursor
});




}
/// @nodoc
class _$VisiblePredictionPageCopyWithImpl<$Res>
    implements $VisiblePredictionPageCopyWith<$Res> {
  _$VisiblePredictionPageCopyWithImpl(this._self, this._then);

  final VisiblePredictionPage _self;
  final $Res Function(VisiblePredictionPage) _then;

/// Create a copy of VisiblePredictionPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<VisiblePrediction>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [VisiblePredictionPage].
extension VisiblePredictionPagePatterns on VisiblePredictionPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VisiblePredictionPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VisiblePredictionPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VisiblePredictionPage value)  $default,){
final _that = this;
switch (_that) {
case _VisiblePredictionPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VisiblePredictionPage value)?  $default,){
final _that = this;
switch (_that) {
case _VisiblePredictionPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<VisiblePrediction> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VisiblePredictionPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<VisiblePrediction> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _VisiblePredictionPage():
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<VisiblePrediction> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _VisiblePredictionPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _VisiblePredictionPage extends VisiblePredictionPage {
  const _VisiblePredictionPage({required final  List<VisiblePrediction> items, required this.nextCursor}): _items = items,super._();
  

 final  List<VisiblePrediction> _items;
@override List<VisiblePrediction> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextCursor;

/// Create a copy of VisiblePredictionPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VisiblePredictionPageCopyWith<_VisiblePredictionPage> get copyWith => __$VisiblePredictionPageCopyWithImpl<_VisiblePredictionPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VisiblePredictionPage&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);

@override
String toString() {
  return 'VisiblePredictionPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$VisiblePredictionPageCopyWith<$Res> implements $VisiblePredictionPageCopyWith<$Res> {
  factory _$VisiblePredictionPageCopyWith(_VisiblePredictionPage value, $Res Function(_VisiblePredictionPage) _then) = __$VisiblePredictionPageCopyWithImpl;
@override @useResult
$Res call({
 List<VisiblePrediction> items, String? nextCursor
});




}
/// @nodoc
class __$VisiblePredictionPageCopyWithImpl<$Res>
    implements _$VisiblePredictionPageCopyWith<$Res> {
  __$VisiblePredictionPageCopyWithImpl(this._self, this._then);

  final _VisiblePredictionPage _self;
  final $Res Function(_VisiblePredictionPage) _then;

/// Create a copy of VisiblePredictionPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_VisiblePredictionPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<VisiblePrediction>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
