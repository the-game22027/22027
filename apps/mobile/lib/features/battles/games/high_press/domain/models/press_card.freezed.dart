// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'press_card.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PressCard {

 String get cardId; PressCardGroup get group; String get label;
/// Create a copy of PressCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PressCardCopyWith<PressCard> get copyWith => _$PressCardCopyWithImpl<PressCard>(this as PressCard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PressCard&&(identical(other.cardId, cardId) || other.cardId == cardId)&&(identical(other.group, group) || other.group == group)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode => Object.hash(runtimeType,cardId,group,label);

@override
String toString() {
  return 'PressCard(cardId: $cardId, group: $group, label: $label)';
}


}

/// @nodoc
abstract mixin class $PressCardCopyWith<$Res>  {
  factory $PressCardCopyWith(PressCard value, $Res Function(PressCard) _then) = _$PressCardCopyWithImpl;
@useResult
$Res call({
 String cardId, PressCardGroup group, String label
});




}
/// @nodoc
class _$PressCardCopyWithImpl<$Res>
    implements $PressCardCopyWith<$Res> {
  _$PressCardCopyWithImpl(this._self, this._then);

  final PressCard _self;
  final $Res Function(PressCard) _then;

/// Create a copy of PressCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cardId = null,Object? group = null,Object? label = null,}) {
  return _then(_self.copyWith(
cardId: null == cardId ? _self.cardId : cardId // ignore: cast_nullable_to_non_nullable
as String,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as PressCardGroup,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PressCard].
extension PressCardPatterns on PressCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PressCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PressCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PressCard value)  $default,){
final _that = this;
switch (_that) {
case _PressCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PressCard value)?  $default,){
final _that = this;
switch (_that) {
case _PressCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String cardId,  PressCardGroup group,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PressCard() when $default != null:
return $default(_that.cardId,_that.group,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String cardId,  PressCardGroup group,  String label)  $default,) {final _that = this;
switch (_that) {
case _PressCard():
return $default(_that.cardId,_that.group,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String cardId,  PressCardGroup group,  String label)?  $default,) {final _that = this;
switch (_that) {
case _PressCard() when $default != null:
return $default(_that.cardId,_that.group,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _PressCard implements PressCard {
  const _PressCard({required this.cardId, required this.group, required this.label});
  

@override final  String cardId;
@override final  PressCardGroup group;
@override final  String label;

/// Create a copy of PressCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PressCardCopyWith<_PressCard> get copyWith => __$PressCardCopyWithImpl<_PressCard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PressCard&&(identical(other.cardId, cardId) || other.cardId == cardId)&&(identical(other.group, group) || other.group == group)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode => Object.hash(runtimeType,cardId,group,label);

@override
String toString() {
  return 'PressCard(cardId: $cardId, group: $group, label: $label)';
}


}

/// @nodoc
abstract mixin class _$PressCardCopyWith<$Res> implements $PressCardCopyWith<$Res> {
  factory _$PressCardCopyWith(_PressCard value, $Res Function(_PressCard) _then) = __$PressCardCopyWithImpl;
@override @useResult
$Res call({
 String cardId, PressCardGroup group, String label
});




}
/// @nodoc
class __$PressCardCopyWithImpl<$Res>
    implements _$PressCardCopyWith<$Res> {
  __$PressCardCopyWithImpl(this._self, this._then);

  final _PressCard _self;
  final $Res Function(_PressCard) _then;

/// Create a copy of PressCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cardId = null,Object? group = null,Object? label = null,}) {
  return _then(_PressCard(
cardId: null == cardId ? _self.cardId : cardId // ignore: cast_nullable_to_non_nullable
as String,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as PressCardGroup,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$StackedPressCard {

 PressCard get card; String? get addedBy;
/// Create a copy of StackedPressCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StackedPressCardCopyWith<StackedPressCard> get copyWith => _$StackedPressCardCopyWithImpl<StackedPressCard>(this as StackedPressCard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StackedPressCard&&(identical(other.card, card) || other.card == card)&&(identical(other.addedBy, addedBy) || other.addedBy == addedBy));
}


@override
int get hashCode => Object.hash(runtimeType,card,addedBy);

@override
String toString() {
  return 'StackedPressCard(card: $card, addedBy: $addedBy)';
}


}

/// @nodoc
abstract mixin class $StackedPressCardCopyWith<$Res>  {
  factory $StackedPressCardCopyWith(StackedPressCard value, $Res Function(StackedPressCard) _then) = _$StackedPressCardCopyWithImpl;
@useResult
$Res call({
 PressCard card, String? addedBy
});


$PressCardCopyWith<$Res> get card;

}
/// @nodoc
class _$StackedPressCardCopyWithImpl<$Res>
    implements $StackedPressCardCopyWith<$Res> {
  _$StackedPressCardCopyWithImpl(this._self, this._then);

  final StackedPressCard _self;
  final $Res Function(StackedPressCard) _then;

/// Create a copy of StackedPressCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? addedBy = freezed,}) {
  return _then(_self.copyWith(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as PressCard,addedBy: freezed == addedBy ? _self.addedBy : addedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of StackedPressCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PressCardCopyWith<$Res> get card {
  
  return $PressCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [StackedPressCard].
extension StackedPressCardPatterns on StackedPressCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StackedPressCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StackedPressCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StackedPressCard value)  $default,){
final _that = this;
switch (_that) {
case _StackedPressCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StackedPressCard value)?  $default,){
final _that = this;
switch (_that) {
case _StackedPressCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PressCard card,  String? addedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StackedPressCard() when $default != null:
return $default(_that.card,_that.addedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PressCard card,  String? addedBy)  $default,) {final _that = this;
switch (_that) {
case _StackedPressCard():
return $default(_that.card,_that.addedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PressCard card,  String? addedBy)?  $default,) {final _that = this;
switch (_that) {
case _StackedPressCard() when $default != null:
return $default(_that.card,_that.addedBy);case _:
  return null;

}
}

}

/// @nodoc


class _StackedPressCard implements StackedPressCard {
  const _StackedPressCard({required this.card, this.addedBy});
  

@override final  PressCard card;
@override final  String? addedBy;

/// Create a copy of StackedPressCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StackedPressCardCopyWith<_StackedPressCard> get copyWith => __$StackedPressCardCopyWithImpl<_StackedPressCard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StackedPressCard&&(identical(other.card, card) || other.card == card)&&(identical(other.addedBy, addedBy) || other.addedBy == addedBy));
}


@override
int get hashCode => Object.hash(runtimeType,card,addedBy);

@override
String toString() {
  return 'StackedPressCard(card: $card, addedBy: $addedBy)';
}


}

/// @nodoc
abstract mixin class _$StackedPressCardCopyWith<$Res> implements $StackedPressCardCopyWith<$Res> {
  factory _$StackedPressCardCopyWith(_StackedPressCard value, $Res Function(_StackedPressCard) _then) = __$StackedPressCardCopyWithImpl;
@override @useResult
$Res call({
 PressCard card, String? addedBy
});


@override $PressCardCopyWith<$Res> get card;

}
/// @nodoc
class __$StackedPressCardCopyWithImpl<$Res>
    implements _$StackedPressCardCopyWith<$Res> {
  __$StackedPressCardCopyWithImpl(this._self, this._then);

  final _StackedPressCard _self;
  final $Res Function(_StackedPressCard) _then;

/// Create a copy of StackedPressCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? addedBy = freezed,}) {
  return _then(_StackedPressCard(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as PressCard,addedBy: freezed == addedBy ? _self.addedBy : addedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of StackedPressCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PressCardCopyWith<$Res> get card {
  
  return $PressCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}

// dart format on
