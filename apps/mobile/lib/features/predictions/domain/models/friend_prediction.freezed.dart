// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'friend_prediction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FriendPrediction {

 PublicUser get user; List<PredictionPick> get picks; PredictionStatus get status;/// `null` until the match is scored.
 int? get points;
/// Create a copy of FriendPrediction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FriendPredictionCopyWith<FriendPrediction> get copyWith => _$FriendPredictionCopyWithImpl<FriendPrediction>(this as FriendPrediction, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FriendPrediction&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other.picks, picks)&&(identical(other.status, status) || other.status == status)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode => Object.hash(runtimeType,user,const DeepCollectionEquality().hash(picks),status,points);

@override
String toString() {
  return 'FriendPrediction(user: $user, picks: $picks, status: $status, points: $points)';
}


}

/// @nodoc
abstract mixin class $FriendPredictionCopyWith<$Res>  {
  factory $FriendPredictionCopyWith(FriendPrediction value, $Res Function(FriendPrediction) _then) = _$FriendPredictionCopyWithImpl;
@useResult
$Res call({
 PublicUser user, List<PredictionPick> picks, PredictionStatus status, int? points
});




}
/// @nodoc
class _$FriendPredictionCopyWithImpl<$Res>
    implements $FriendPredictionCopyWith<$Res> {
  _$FriendPredictionCopyWithImpl(this._self, this._then);

  final FriendPrediction _self;
  final $Res Function(FriendPrediction) _then;

/// Create a copy of FriendPrediction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? picks = null,Object? status = null,Object? points = freezed,}) {
  return _then(_self.copyWith(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,picks: null == picks ? _self.picks : picks // ignore: cast_nullable_to_non_nullable
as List<PredictionPick>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PredictionStatus,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [FriendPrediction].
extension FriendPredictionPatterns on FriendPrediction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FriendPrediction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FriendPrediction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FriendPrediction value)  $default,){
final _that = this;
switch (_that) {
case _FriendPrediction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FriendPrediction value)?  $default,){
final _that = this;
switch (_that) {
case _FriendPrediction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PublicUser user,  List<PredictionPick> picks,  PredictionStatus status,  int? points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FriendPrediction() when $default != null:
return $default(_that.user,_that.picks,_that.status,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PublicUser user,  List<PredictionPick> picks,  PredictionStatus status,  int? points)  $default,) {final _that = this;
switch (_that) {
case _FriendPrediction():
return $default(_that.user,_that.picks,_that.status,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PublicUser user,  List<PredictionPick> picks,  PredictionStatus status,  int? points)?  $default,) {final _that = this;
switch (_that) {
case _FriendPrediction() when $default != null:
return $default(_that.user,_that.picks,_that.status,_that.points);case _:
  return null;

}
}

}

/// @nodoc


class _FriendPrediction extends FriendPrediction {
  const _FriendPrediction({required this.user, required final  List<PredictionPick> picks, required this.status, this.points}): _picks = picks,super._();
  

@override final  PublicUser user;
 final  List<PredictionPick> _picks;
@override List<PredictionPick> get picks {
  if (_picks is EqualUnmodifiableListView) return _picks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_picks);
}

@override final  PredictionStatus status;
/// `null` until the match is scored.
@override final  int? points;

/// Create a copy of FriendPrediction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FriendPredictionCopyWith<_FriendPrediction> get copyWith => __$FriendPredictionCopyWithImpl<_FriendPrediction>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FriendPrediction&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other._picks, _picks)&&(identical(other.status, status) || other.status == status)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode => Object.hash(runtimeType,user,const DeepCollectionEquality().hash(_picks),status,points);

@override
String toString() {
  return 'FriendPrediction(user: $user, picks: $picks, status: $status, points: $points)';
}


}

/// @nodoc
abstract mixin class _$FriendPredictionCopyWith<$Res> implements $FriendPredictionCopyWith<$Res> {
  factory _$FriendPredictionCopyWith(_FriendPrediction value, $Res Function(_FriendPrediction) _then) = __$FriendPredictionCopyWithImpl;
@override @useResult
$Res call({
 PublicUser user, List<PredictionPick> picks, PredictionStatus status, int? points
});




}
/// @nodoc
class __$FriendPredictionCopyWithImpl<$Res>
    implements _$FriendPredictionCopyWith<$Res> {
  __$FriendPredictionCopyWithImpl(this._self, this._then);

  final _FriendPrediction _self;
  final $Res Function(_FriendPrediction) _then;

/// Create a copy of FriendPrediction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? picks = null,Object? status = null,Object? points = freezed,}) {
  return _then(_FriendPrediction(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as PublicUser,picks: null == picks ? _self._picks : picks // ignore: cast_nullable_to_non_nullable
as List<PredictionPick>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PredictionStatus,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$FriendPredictionPage {

 List<FriendPrediction> get items; String? get nextCursor;
/// Create a copy of FriendPredictionPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FriendPredictionPageCopyWith<FriendPredictionPage> get copyWith => _$FriendPredictionPageCopyWithImpl<FriendPredictionPage>(this as FriendPredictionPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FriendPredictionPage&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),nextCursor);

@override
String toString() {
  return 'FriendPredictionPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class $FriendPredictionPageCopyWith<$Res>  {
  factory $FriendPredictionPageCopyWith(FriendPredictionPage value, $Res Function(FriendPredictionPage) _then) = _$FriendPredictionPageCopyWithImpl;
@useResult
$Res call({
 List<FriendPrediction> items, String? nextCursor
});




}
/// @nodoc
class _$FriendPredictionPageCopyWithImpl<$Res>
    implements $FriendPredictionPageCopyWith<$Res> {
  _$FriendPredictionPageCopyWithImpl(this._self, this._then);

  final FriendPredictionPage _self;
  final $Res Function(FriendPredictionPage) _then;

/// Create a copy of FriendPredictionPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<FriendPrediction>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FriendPredictionPage].
extension FriendPredictionPagePatterns on FriendPredictionPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FriendPredictionPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FriendPredictionPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FriendPredictionPage value)  $default,){
final _that = this;
switch (_that) {
case _FriendPredictionPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FriendPredictionPage value)?  $default,){
final _that = this;
switch (_that) {
case _FriendPredictionPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FriendPrediction> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FriendPredictionPage() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FriendPrediction> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _FriendPredictionPage():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FriendPrediction> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _FriendPredictionPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _FriendPredictionPage extends FriendPredictionPage {
  const _FriendPredictionPage({required final  List<FriendPrediction> items, required this.nextCursor}): _items = items,super._();
  

 final  List<FriendPrediction> _items;
@override List<FriendPrediction> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextCursor;

/// Create a copy of FriendPredictionPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FriendPredictionPageCopyWith<_FriendPredictionPage> get copyWith => __$FriendPredictionPageCopyWithImpl<_FriendPredictionPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FriendPredictionPage&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);

@override
String toString() {
  return 'FriendPredictionPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$FriendPredictionPageCopyWith<$Res> implements $FriendPredictionPageCopyWith<$Res> {
  factory _$FriendPredictionPageCopyWith(_FriendPredictionPage value, $Res Function(_FriendPredictionPage) _then) = __$FriendPredictionPageCopyWithImpl;
@override @useResult
$Res call({
 List<FriendPrediction> items, String? nextCursor
});




}
/// @nodoc
class __$FriendPredictionPageCopyWithImpl<$Res>
    implements _$FriendPredictionPageCopyWith<$Res> {
  __$FriendPredictionPageCopyWithImpl(this._self, this._then);

  final _FriendPredictionPage _self;
  final $Res Function(_FriendPredictionPage) _then;

/// Create a copy of FriendPredictionPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_FriendPredictionPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<FriendPrediction>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
