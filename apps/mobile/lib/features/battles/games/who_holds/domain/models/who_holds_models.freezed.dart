// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'who_holds_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WhoHoldsCondition {

 String get id; String get kind; String get label;
/// Create a copy of WhoHoldsCondition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<WhoHoldsCondition> get copyWith => _$WhoHoldsConditionCopyWithImpl<WhoHoldsCondition>(this as WhoHoldsCondition, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsCondition&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode => Object.hash(runtimeType,id,kind,label);

@override
String toString() {
  return 'WhoHoldsCondition(id: $id, kind: $kind, label: $label)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsConditionCopyWith<$Res>  {
  factory $WhoHoldsConditionCopyWith(WhoHoldsCondition value, $Res Function(WhoHoldsCondition) _then) = _$WhoHoldsConditionCopyWithImpl;
@useResult
$Res call({
 String id, String kind, String label
});




}
/// @nodoc
class _$WhoHoldsConditionCopyWithImpl<$Res>
    implements $WhoHoldsConditionCopyWith<$Res> {
  _$WhoHoldsConditionCopyWithImpl(this._self, this._then);

  final WhoHoldsCondition _self;
  final $Res Function(WhoHoldsCondition) _then;

/// Create a copy of WhoHoldsCondition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? label = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WhoHoldsCondition].
extension WhoHoldsConditionPatterns on WhoHoldsCondition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsCondition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsCondition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsCondition value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsCondition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsCondition value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsCondition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String kind,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsCondition() when $default != null:
return $default(_that.id,_that.kind,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String kind,  String label)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsCondition():
return $default(_that.id,_that.kind,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String kind,  String label)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsCondition() when $default != null:
return $default(_that.id,_that.kind,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsCondition implements WhoHoldsCondition {
  const _WhoHoldsCondition({required this.id, required this.kind, required this.label});
  

@override final  String id;
@override final  String kind;
@override final  String label;

/// Create a copy of WhoHoldsCondition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsConditionCopyWith<_WhoHoldsCondition> get copyWith => __$WhoHoldsConditionCopyWithImpl<_WhoHoldsCondition>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsCondition&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode => Object.hash(runtimeType,id,kind,label);

@override
String toString() {
  return 'WhoHoldsCondition(id: $id, kind: $kind, label: $label)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsConditionCopyWith<$Res> implements $WhoHoldsConditionCopyWith<$Res> {
  factory _$WhoHoldsConditionCopyWith(_WhoHoldsCondition value, $Res Function(_WhoHoldsCondition) _then) = __$WhoHoldsConditionCopyWithImpl;
@override @useResult
$Res call({
 String id, String kind, String label
});




}
/// @nodoc
class __$WhoHoldsConditionCopyWithImpl<$Res>
    implements _$WhoHoldsConditionCopyWith<$Res> {
  __$WhoHoldsConditionCopyWithImpl(this._self, this._then);

  final _WhoHoldsCondition _self;
  final $Res Function(_WhoHoldsCondition) _then;

/// Create a copy of WhoHoldsCondition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? label = null,}) {
  return _then(_WhoHoldsCondition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$WhoHoldsTileValue {

 String? get label; int? get number;
/// Create a copy of WhoHoldsTileValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsTileValueCopyWith<WhoHoldsTileValue> get copyWith => _$WhoHoldsTileValueCopyWithImpl<WhoHoldsTileValue>(this as WhoHoldsTileValue, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsTileValue&&(identical(other.label, label) || other.label == label)&&(identical(other.number, number) || other.number == number));
}


@override
int get hashCode => Object.hash(runtimeType,label,number);

@override
String toString() {
  return 'WhoHoldsTileValue(label: $label, number: $number)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsTileValueCopyWith<$Res>  {
  factory $WhoHoldsTileValueCopyWith(WhoHoldsTileValue value, $Res Function(WhoHoldsTileValue) _then) = _$WhoHoldsTileValueCopyWithImpl;
@useResult
$Res call({
 String? label, int? number
});




}
/// @nodoc
class _$WhoHoldsTileValueCopyWithImpl<$Res>
    implements $WhoHoldsTileValueCopyWith<$Res> {
  _$WhoHoldsTileValueCopyWithImpl(this._self, this._then);

  final WhoHoldsTileValue _self;
  final $Res Function(WhoHoldsTileValue) _then;

/// Create a copy of WhoHoldsTileValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = freezed,Object? number = freezed,}) {
  return _then(_self.copyWith(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WhoHoldsTileValue].
extension WhoHoldsTileValuePatterns on WhoHoldsTileValue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsTileValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsTileValue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsTileValue value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsTileValue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsTileValue value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsTileValue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? label,  int? number)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsTileValue() when $default != null:
return $default(_that.label,_that.number);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? label,  int? number)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsTileValue():
return $default(_that.label,_that.number);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? label,  int? number)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsTileValue() when $default != null:
return $default(_that.label,_that.number);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsTileValue extends WhoHoldsTileValue {
  const _WhoHoldsTileValue({this.label, this.number}): super._();
  

@override final  String? label;
@override final  int? number;

/// Create a copy of WhoHoldsTileValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsTileValueCopyWith<_WhoHoldsTileValue> get copyWith => __$WhoHoldsTileValueCopyWithImpl<_WhoHoldsTileValue>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsTileValue&&(identical(other.label, label) || other.label == label)&&(identical(other.number, number) || other.number == number));
}


@override
int get hashCode => Object.hash(runtimeType,label,number);

@override
String toString() {
  return 'WhoHoldsTileValue(label: $label, number: $number)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsTileValueCopyWith<$Res> implements $WhoHoldsTileValueCopyWith<$Res> {
  factory _$WhoHoldsTileValueCopyWith(_WhoHoldsTileValue value, $Res Function(_WhoHoldsTileValue) _then) = __$WhoHoldsTileValueCopyWithImpl;
@override @useResult
$Res call({
 String? label, int? number
});




}
/// @nodoc
class __$WhoHoldsTileValueCopyWithImpl<$Res>
    implements _$WhoHoldsTileValueCopyWith<$Res> {
  __$WhoHoldsTileValueCopyWithImpl(this._self, this._then);

  final _WhoHoldsTileValue _self;
  final $Res Function(_WhoHoldsTileValue) _then;

/// Create a copy of WhoHoldsTileValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = freezed,Object? number = freezed,}) {
  return _then(_WhoHoldsTileValue(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$WhoHoldsTile {

 WhoHoldsTileAxis get axis; bool get isOpen; WhoHoldsTileValue? get value;
/// Create a copy of WhoHoldsTile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsTileCopyWith<WhoHoldsTile> get copyWith => _$WhoHoldsTileCopyWithImpl<WhoHoldsTile>(this as WhoHoldsTile, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsTile&&(identical(other.axis, axis) || other.axis == axis)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,axis,isOpen,value);

@override
String toString() {
  return 'WhoHoldsTile(axis: $axis, isOpen: $isOpen, value: $value)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsTileCopyWith<$Res>  {
  factory $WhoHoldsTileCopyWith(WhoHoldsTile value, $Res Function(WhoHoldsTile) _then) = _$WhoHoldsTileCopyWithImpl;
@useResult
$Res call({
 WhoHoldsTileAxis axis, bool isOpen, WhoHoldsTileValue? value
});


$WhoHoldsTileValueCopyWith<$Res>? get value;

}
/// @nodoc
class _$WhoHoldsTileCopyWithImpl<$Res>
    implements $WhoHoldsTileCopyWith<$Res> {
  _$WhoHoldsTileCopyWithImpl(this._self, this._then);

  final WhoHoldsTile _self;
  final $Res Function(WhoHoldsTile) _then;

/// Create a copy of WhoHoldsTile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? axis = null,Object? isOpen = null,Object? value = freezed,}) {
  return _then(_self.copyWith(
axis: null == axis ? _self.axis : axis // ignore: cast_nullable_to_non_nullable
as WhoHoldsTileAxis,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as WhoHoldsTileValue?,
  ));
}
/// Create a copy of WhoHoldsTile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsTileValueCopyWith<$Res>? get value {
    if (_self.value == null) {
    return null;
  }

  return $WhoHoldsTileValueCopyWith<$Res>(_self.value!, (value) {
    return _then(_self.copyWith(value: value));
  });
}
}


/// Adds pattern-matching-related methods to [WhoHoldsTile].
extension WhoHoldsTilePatterns on WhoHoldsTile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsTile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsTile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsTile value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsTile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsTile value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsTile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WhoHoldsTileAxis axis,  bool isOpen,  WhoHoldsTileValue? value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsTile() when $default != null:
return $default(_that.axis,_that.isOpen,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WhoHoldsTileAxis axis,  bool isOpen,  WhoHoldsTileValue? value)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsTile():
return $default(_that.axis,_that.isOpen,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WhoHoldsTileAxis axis,  bool isOpen,  WhoHoldsTileValue? value)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsTile() when $default != null:
return $default(_that.axis,_that.isOpen,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsTile implements WhoHoldsTile {
  const _WhoHoldsTile({required this.axis, required this.isOpen, this.value});
  

@override final  WhoHoldsTileAxis axis;
@override final  bool isOpen;
@override final  WhoHoldsTileValue? value;

/// Create a copy of WhoHoldsTile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsTileCopyWith<_WhoHoldsTile> get copyWith => __$WhoHoldsTileCopyWithImpl<_WhoHoldsTile>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsTile&&(identical(other.axis, axis) || other.axis == axis)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode => Object.hash(runtimeType,axis,isOpen,value);

@override
String toString() {
  return 'WhoHoldsTile(axis: $axis, isOpen: $isOpen, value: $value)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsTileCopyWith<$Res> implements $WhoHoldsTileCopyWith<$Res> {
  factory _$WhoHoldsTileCopyWith(_WhoHoldsTile value, $Res Function(_WhoHoldsTile) _then) = __$WhoHoldsTileCopyWithImpl;
@override @useResult
$Res call({
 WhoHoldsTileAxis axis, bool isOpen, WhoHoldsTileValue? value
});


@override $WhoHoldsTileValueCopyWith<$Res>? get value;

}
/// @nodoc
class __$WhoHoldsTileCopyWithImpl<$Res>
    implements _$WhoHoldsTileCopyWith<$Res> {
  __$WhoHoldsTileCopyWithImpl(this._self, this._then);

  final _WhoHoldsTile _self;
  final $Res Function(_WhoHoldsTile) _then;

/// Create a copy of WhoHoldsTile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? axis = null,Object? isOpen = null,Object? value = freezed,}) {
  return _then(_WhoHoldsTile(
axis: null == axis ? _self.axis : axis // ignore: cast_nullable_to_non_nullable
as WhoHoldsTileAxis,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as WhoHoldsTileValue?,
  ));
}

/// Create a copy of WhoHoldsTile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsTileValueCopyWith<$Res>? get value {
    if (_self.value == null) {
    return null;
  }

  return $WhoHoldsTileValueCopyWith<$Res>(_self.value!, (value) {
    return _then(_self.copyWith(value: value));
  });
}
}

/// @nodoc
mixin _$WhoHoldsCard {

 String get participantId; int get cardNo; WhoHoldsCondition get shown; List<WhoHoldsTile> get tiles; bool get isAuto; String? get entityName; WhoHoldsCondition? get hidden;
/// Create a copy of WhoHoldsCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsCardCopyWith<WhoHoldsCard> get copyWith => _$WhoHoldsCardCopyWithImpl<WhoHoldsCard>(this as WhoHoldsCard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsCard&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.shown, shown) || other.shown == shown)&&const DeepCollectionEquality().equals(other.tiles, tiles)&&(identical(other.isAuto, isAuto) || other.isAuto == isAuto)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,cardNo,shown,const DeepCollectionEquality().hash(tiles),isAuto,entityName,hidden);

@override
String toString() {
  return 'WhoHoldsCard(participantId: $participantId, cardNo: $cardNo, shown: $shown, tiles: $tiles, isAuto: $isAuto, entityName: $entityName, hidden: $hidden)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsCardCopyWith<$Res>  {
  factory $WhoHoldsCardCopyWith(WhoHoldsCard value, $Res Function(WhoHoldsCard) _then) = _$WhoHoldsCardCopyWithImpl;
@useResult
$Res call({
 String participantId, int cardNo, WhoHoldsCondition shown, List<WhoHoldsTile> tiles, bool isAuto, String? entityName, WhoHoldsCondition? hidden
});


$WhoHoldsConditionCopyWith<$Res> get shown;$WhoHoldsConditionCopyWith<$Res>? get hidden;

}
/// @nodoc
class _$WhoHoldsCardCopyWithImpl<$Res>
    implements $WhoHoldsCardCopyWith<$Res> {
  _$WhoHoldsCardCopyWithImpl(this._self, this._then);

  final WhoHoldsCard _self;
  final $Res Function(WhoHoldsCard) _then;

/// Create a copy of WhoHoldsCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? participantId = null,Object? cardNo = null,Object? shown = null,Object? tiles = null,Object? isAuto = null,Object? entityName = freezed,Object? hidden = freezed,}) {
  return _then(_self.copyWith(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,cardNo: null == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as int,shown: null == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition,tiles: null == tiles ? _self.tiles : tiles // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsTile>,isAuto: null == isAuto ? _self.isAuto : isAuto // ignore: cast_nullable_to_non_nullable
as bool,entityName: freezed == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition?,
  ));
}
/// Create a copy of WhoHoldsCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res> get shown {
  
  return $WhoHoldsConditionCopyWith<$Res>(_self.shown, (value) {
    return _then(_self.copyWith(shown: value));
  });
}/// Create a copy of WhoHoldsCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res>? get hidden {
    if (_self.hidden == null) {
    return null;
  }

  return $WhoHoldsConditionCopyWith<$Res>(_self.hidden!, (value) {
    return _then(_self.copyWith(hidden: value));
  });
}
}


/// Adds pattern-matching-related methods to [WhoHoldsCard].
extension WhoHoldsCardPatterns on WhoHoldsCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsCard value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsCard value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String participantId,  int cardNo,  WhoHoldsCondition shown,  List<WhoHoldsTile> tiles,  bool isAuto,  String? entityName,  WhoHoldsCondition? hidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsCard() when $default != null:
return $default(_that.participantId,_that.cardNo,_that.shown,_that.tiles,_that.isAuto,_that.entityName,_that.hidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String participantId,  int cardNo,  WhoHoldsCondition shown,  List<WhoHoldsTile> tiles,  bool isAuto,  String? entityName,  WhoHoldsCondition? hidden)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsCard():
return $default(_that.participantId,_that.cardNo,_that.shown,_that.tiles,_that.isAuto,_that.entityName,_that.hidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String participantId,  int cardNo,  WhoHoldsCondition shown,  List<WhoHoldsTile> tiles,  bool isAuto,  String? entityName,  WhoHoldsCondition? hidden)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsCard() when $default != null:
return $default(_that.participantId,_that.cardNo,_that.shown,_that.tiles,_that.isAuto,_that.entityName,_that.hidden);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsCard extends WhoHoldsCard {
  const _WhoHoldsCard({required this.participantId, required this.cardNo, required this.shown, required final  List<WhoHoldsTile> tiles, this.isAuto = false, this.entityName, this.hidden}): _tiles = tiles,super._();
  

@override final  String participantId;
@override final  int cardNo;
@override final  WhoHoldsCondition shown;
 final  List<WhoHoldsTile> _tiles;
@override List<WhoHoldsTile> get tiles {
  if (_tiles is EqualUnmodifiableListView) return _tiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tiles);
}

@override@JsonKey() final  bool isAuto;
@override final  String? entityName;
@override final  WhoHoldsCondition? hidden;

/// Create a copy of WhoHoldsCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsCardCopyWith<_WhoHoldsCard> get copyWith => __$WhoHoldsCardCopyWithImpl<_WhoHoldsCard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsCard&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.shown, shown) || other.shown == shown)&&const DeepCollectionEquality().equals(other._tiles, _tiles)&&(identical(other.isAuto, isAuto) || other.isAuto == isAuto)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,cardNo,shown,const DeepCollectionEquality().hash(_tiles),isAuto,entityName,hidden);

@override
String toString() {
  return 'WhoHoldsCard(participantId: $participantId, cardNo: $cardNo, shown: $shown, tiles: $tiles, isAuto: $isAuto, entityName: $entityName, hidden: $hidden)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsCardCopyWith<$Res> implements $WhoHoldsCardCopyWith<$Res> {
  factory _$WhoHoldsCardCopyWith(_WhoHoldsCard value, $Res Function(_WhoHoldsCard) _then) = __$WhoHoldsCardCopyWithImpl;
@override @useResult
$Res call({
 String participantId, int cardNo, WhoHoldsCondition shown, List<WhoHoldsTile> tiles, bool isAuto, String? entityName, WhoHoldsCondition? hidden
});


@override $WhoHoldsConditionCopyWith<$Res> get shown;@override $WhoHoldsConditionCopyWith<$Res>? get hidden;

}
/// @nodoc
class __$WhoHoldsCardCopyWithImpl<$Res>
    implements _$WhoHoldsCardCopyWith<$Res> {
  __$WhoHoldsCardCopyWithImpl(this._self, this._then);

  final _WhoHoldsCard _self;
  final $Res Function(_WhoHoldsCard) _then;

/// Create a copy of WhoHoldsCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? participantId = null,Object? cardNo = null,Object? shown = null,Object? tiles = null,Object? isAuto = null,Object? entityName = freezed,Object? hidden = freezed,}) {
  return _then(_WhoHoldsCard(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,cardNo: null == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as int,shown: null == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition,tiles: null == tiles ? _self._tiles : tiles // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsTile>,isAuto: null == isAuto ? _self.isAuto : isAuto // ignore: cast_nullable_to_non_nullable
as bool,entityName: freezed == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition?,
  ));
}

/// Create a copy of WhoHoldsCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res> get shown {
  
  return $WhoHoldsConditionCopyWith<$Res>(_self.shown, (value) {
    return _then(_self.copyWith(shown: value));
  });
}/// Create a copy of WhoHoldsCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res>? get hidden {
    if (_self.hidden == null) {
    return null;
  }

  return $WhoHoldsConditionCopyWith<$Res>(_self.hidden!, (value) {
    return _then(_self.copyWith(hidden: value));
  });
}
}

/// @nodoc
mixin _$WhoHoldsMyCard {

 int? get cardNo; String get entityName; List<WhoHoldsTile> get facts; List<WhoHoldsCondition> get conditions; WhoHoldsCondition? get shown; WhoHoldsCondition? get hidden; List<WhoHoldsTile> get tiles; bool get isAuto;
/// Create a copy of WhoHoldsMyCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsMyCardCopyWith<WhoHoldsMyCard> get copyWith => _$WhoHoldsMyCardCopyWithImpl<WhoHoldsMyCard>(this as WhoHoldsMyCard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsMyCard&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&const DeepCollectionEquality().equals(other.facts, facts)&&const DeepCollectionEquality().equals(other.conditions, conditions)&&(identical(other.shown, shown) || other.shown == shown)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&const DeepCollectionEquality().equals(other.tiles, tiles)&&(identical(other.isAuto, isAuto) || other.isAuto == isAuto));
}


@override
int get hashCode => Object.hash(runtimeType,cardNo,entityName,const DeepCollectionEquality().hash(facts),const DeepCollectionEquality().hash(conditions),shown,hidden,const DeepCollectionEquality().hash(tiles),isAuto);

@override
String toString() {
  return 'WhoHoldsMyCard(cardNo: $cardNo, entityName: $entityName, facts: $facts, conditions: $conditions, shown: $shown, hidden: $hidden, tiles: $tiles, isAuto: $isAuto)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsMyCardCopyWith<$Res>  {
  factory $WhoHoldsMyCardCopyWith(WhoHoldsMyCard value, $Res Function(WhoHoldsMyCard) _then) = _$WhoHoldsMyCardCopyWithImpl;
@useResult
$Res call({
 int? cardNo, String entityName, List<WhoHoldsTile> facts, List<WhoHoldsCondition> conditions, WhoHoldsCondition? shown, WhoHoldsCondition? hidden, List<WhoHoldsTile> tiles, bool isAuto
});


$WhoHoldsConditionCopyWith<$Res>? get shown;$WhoHoldsConditionCopyWith<$Res>? get hidden;

}
/// @nodoc
class _$WhoHoldsMyCardCopyWithImpl<$Res>
    implements $WhoHoldsMyCardCopyWith<$Res> {
  _$WhoHoldsMyCardCopyWithImpl(this._self, this._then);

  final WhoHoldsMyCard _self;
  final $Res Function(WhoHoldsMyCard) _then;

/// Create a copy of WhoHoldsMyCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cardNo = freezed,Object? entityName = null,Object? facts = null,Object? conditions = null,Object? shown = freezed,Object? hidden = freezed,Object? tiles = null,Object? isAuto = null,}) {
  return _then(_self.copyWith(
cardNo: freezed == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as int?,entityName: null == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String,facts: null == facts ? _self.facts : facts // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsTile>,conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsCondition>,shown: freezed == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition?,tiles: null == tiles ? _self.tiles : tiles // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsTile>,isAuto: null == isAuto ? _self.isAuto : isAuto // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of WhoHoldsMyCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res>? get shown {
    if (_self.shown == null) {
    return null;
  }

  return $WhoHoldsConditionCopyWith<$Res>(_self.shown!, (value) {
    return _then(_self.copyWith(shown: value));
  });
}/// Create a copy of WhoHoldsMyCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res>? get hidden {
    if (_self.hidden == null) {
    return null;
  }

  return $WhoHoldsConditionCopyWith<$Res>(_self.hidden!, (value) {
    return _then(_self.copyWith(hidden: value));
  });
}
}


/// Adds pattern-matching-related methods to [WhoHoldsMyCard].
extension WhoHoldsMyCardPatterns on WhoHoldsMyCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsMyCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsMyCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsMyCard value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsMyCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsMyCard value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsMyCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? cardNo,  String entityName,  List<WhoHoldsTile> facts,  List<WhoHoldsCondition> conditions,  WhoHoldsCondition? shown,  WhoHoldsCondition? hidden,  List<WhoHoldsTile> tiles,  bool isAuto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsMyCard() when $default != null:
return $default(_that.cardNo,_that.entityName,_that.facts,_that.conditions,_that.shown,_that.hidden,_that.tiles,_that.isAuto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? cardNo,  String entityName,  List<WhoHoldsTile> facts,  List<WhoHoldsCondition> conditions,  WhoHoldsCondition? shown,  WhoHoldsCondition? hidden,  List<WhoHoldsTile> tiles,  bool isAuto)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsMyCard():
return $default(_that.cardNo,_that.entityName,_that.facts,_that.conditions,_that.shown,_that.hidden,_that.tiles,_that.isAuto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? cardNo,  String entityName,  List<WhoHoldsTile> facts,  List<WhoHoldsCondition> conditions,  WhoHoldsCondition? shown,  WhoHoldsCondition? hidden,  List<WhoHoldsTile> tiles,  bool isAuto)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsMyCard() when $default != null:
return $default(_that.cardNo,_that.entityName,_that.facts,_that.conditions,_that.shown,_that.hidden,_that.tiles,_that.isAuto);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsMyCard extends WhoHoldsMyCard {
  const _WhoHoldsMyCard({this.cardNo, required this.entityName, final  List<WhoHoldsTile> facts = const <WhoHoldsTile>[], final  List<WhoHoldsCondition> conditions = const <WhoHoldsCondition>[], this.shown, this.hidden, final  List<WhoHoldsTile> tiles = const <WhoHoldsTile>[], this.isAuto = false}): _facts = facts,_conditions = conditions,_tiles = tiles,super._();
  

@override final  int? cardNo;
@override final  String entityName;
 final  List<WhoHoldsTile> _facts;
@override@JsonKey() List<WhoHoldsTile> get facts {
  if (_facts is EqualUnmodifiableListView) return _facts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_facts);
}

 final  List<WhoHoldsCondition> _conditions;
@override@JsonKey() List<WhoHoldsCondition> get conditions {
  if (_conditions is EqualUnmodifiableListView) return _conditions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conditions);
}

@override final  WhoHoldsCondition? shown;
@override final  WhoHoldsCondition? hidden;
 final  List<WhoHoldsTile> _tiles;
@override@JsonKey() List<WhoHoldsTile> get tiles {
  if (_tiles is EqualUnmodifiableListView) return _tiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tiles);
}

@override@JsonKey() final  bool isAuto;

/// Create a copy of WhoHoldsMyCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsMyCardCopyWith<_WhoHoldsMyCard> get copyWith => __$WhoHoldsMyCardCopyWithImpl<_WhoHoldsMyCard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsMyCard&&(identical(other.cardNo, cardNo) || other.cardNo == cardNo)&&(identical(other.entityName, entityName) || other.entityName == entityName)&&const DeepCollectionEquality().equals(other._facts, _facts)&&const DeepCollectionEquality().equals(other._conditions, _conditions)&&(identical(other.shown, shown) || other.shown == shown)&&(identical(other.hidden, hidden) || other.hidden == hidden)&&const DeepCollectionEquality().equals(other._tiles, _tiles)&&(identical(other.isAuto, isAuto) || other.isAuto == isAuto));
}


@override
int get hashCode => Object.hash(runtimeType,cardNo,entityName,const DeepCollectionEquality().hash(_facts),const DeepCollectionEquality().hash(_conditions),shown,hidden,const DeepCollectionEquality().hash(_tiles),isAuto);

@override
String toString() {
  return 'WhoHoldsMyCard(cardNo: $cardNo, entityName: $entityName, facts: $facts, conditions: $conditions, shown: $shown, hidden: $hidden, tiles: $tiles, isAuto: $isAuto)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsMyCardCopyWith<$Res> implements $WhoHoldsMyCardCopyWith<$Res> {
  factory _$WhoHoldsMyCardCopyWith(_WhoHoldsMyCard value, $Res Function(_WhoHoldsMyCard) _then) = __$WhoHoldsMyCardCopyWithImpl;
@override @useResult
$Res call({
 int? cardNo, String entityName, List<WhoHoldsTile> facts, List<WhoHoldsCondition> conditions, WhoHoldsCondition? shown, WhoHoldsCondition? hidden, List<WhoHoldsTile> tiles, bool isAuto
});


@override $WhoHoldsConditionCopyWith<$Res>? get shown;@override $WhoHoldsConditionCopyWith<$Res>? get hidden;

}
/// @nodoc
class __$WhoHoldsMyCardCopyWithImpl<$Res>
    implements _$WhoHoldsMyCardCopyWith<$Res> {
  __$WhoHoldsMyCardCopyWithImpl(this._self, this._then);

  final _WhoHoldsMyCard _self;
  final $Res Function(_WhoHoldsMyCard) _then;

/// Create a copy of WhoHoldsMyCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cardNo = freezed,Object? entityName = null,Object? facts = null,Object? conditions = null,Object? shown = freezed,Object? hidden = freezed,Object? tiles = null,Object? isAuto = null,}) {
  return _then(_WhoHoldsMyCard(
cardNo: freezed == cardNo ? _self.cardNo : cardNo // ignore: cast_nullable_to_non_nullable
as int?,entityName: null == entityName ? _self.entityName : entityName // ignore: cast_nullable_to_non_nullable
as String,facts: null == facts ? _self._facts : facts // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsTile>,conditions: null == conditions ? _self._conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsCondition>,shown: freezed == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition?,hidden: freezed == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as WhoHoldsCondition?,tiles: null == tiles ? _self._tiles : tiles // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsTile>,isAuto: null == isAuto ? _self.isAuto : isAuto // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of WhoHoldsMyCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res>? get shown {
    if (_self.shown == null) {
    return null;
  }

  return $WhoHoldsConditionCopyWith<$Res>(_self.shown!, (value) {
    return _then(_self.copyWith(shown: value));
  });
}/// Create a copy of WhoHoldsMyCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhoHoldsConditionCopyWith<$Res>? get hidden {
    if (_self.hidden == null) {
    return null;
  }

  return $WhoHoldsConditionCopyWith<$Res>(_self.hidden!, (value) {
    return _then(_self.copyWith(hidden: value));
  });
}
}

/// @nodoc
mixin _$WhoHoldsPendingConditions {

 List<WhoHoldsCondition> get conditions; int get broader; DateTime get deadlineAt; bool get isRepick;
/// Create a copy of WhoHoldsPendingConditions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsPendingConditionsCopyWith<WhoHoldsPendingConditions> get copyWith => _$WhoHoldsPendingConditionsCopyWithImpl<WhoHoldsPendingConditions>(this as WhoHoldsPendingConditions, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsPendingConditions&&const DeepCollectionEquality().equals(other.conditions, conditions)&&(identical(other.broader, broader) || other.broader == broader)&&(identical(other.deadlineAt, deadlineAt) || other.deadlineAt == deadlineAt)&&(identical(other.isRepick, isRepick) || other.isRepick == isRepick));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(conditions),broader,deadlineAt,isRepick);

@override
String toString() {
  return 'WhoHoldsPendingConditions(conditions: $conditions, broader: $broader, deadlineAt: $deadlineAt, isRepick: $isRepick)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsPendingConditionsCopyWith<$Res>  {
  factory $WhoHoldsPendingConditionsCopyWith(WhoHoldsPendingConditions value, $Res Function(WhoHoldsPendingConditions) _then) = _$WhoHoldsPendingConditionsCopyWithImpl;
@useResult
$Res call({
 List<WhoHoldsCondition> conditions, int broader, DateTime deadlineAt, bool isRepick
});




}
/// @nodoc
class _$WhoHoldsPendingConditionsCopyWithImpl<$Res>
    implements $WhoHoldsPendingConditionsCopyWith<$Res> {
  _$WhoHoldsPendingConditionsCopyWithImpl(this._self, this._then);

  final WhoHoldsPendingConditions _self;
  final $Res Function(WhoHoldsPendingConditions) _then;

/// Create a copy of WhoHoldsPendingConditions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conditions = null,Object? broader = null,Object? deadlineAt = null,Object? isRepick = null,}) {
  return _then(_self.copyWith(
conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsCondition>,broader: null == broader ? _self.broader : broader // ignore: cast_nullable_to_non_nullable
as int,deadlineAt: null == deadlineAt ? _self.deadlineAt : deadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime,isRepick: null == isRepick ? _self.isRepick : isRepick // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WhoHoldsPendingConditions].
extension WhoHoldsPendingConditionsPatterns on WhoHoldsPendingConditions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsPendingConditions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsPendingConditions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsPendingConditions value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsPendingConditions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsPendingConditions value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsPendingConditions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WhoHoldsCondition> conditions,  int broader,  DateTime deadlineAt,  bool isRepick)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsPendingConditions() when $default != null:
return $default(_that.conditions,_that.broader,_that.deadlineAt,_that.isRepick);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WhoHoldsCondition> conditions,  int broader,  DateTime deadlineAt,  bool isRepick)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsPendingConditions():
return $default(_that.conditions,_that.broader,_that.deadlineAt,_that.isRepick);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WhoHoldsCondition> conditions,  int broader,  DateTime deadlineAt,  bool isRepick)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsPendingConditions() when $default != null:
return $default(_that.conditions,_that.broader,_that.deadlineAt,_that.isRepick);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsPendingConditions implements WhoHoldsPendingConditions {
  const _WhoHoldsPendingConditions({required final  List<WhoHoldsCondition> conditions, required this.broader, required this.deadlineAt, this.isRepick = false}): _conditions = conditions;
  

 final  List<WhoHoldsCondition> _conditions;
@override List<WhoHoldsCondition> get conditions {
  if (_conditions is EqualUnmodifiableListView) return _conditions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conditions);
}

@override final  int broader;
@override final  DateTime deadlineAt;
@override@JsonKey() final  bool isRepick;

/// Create a copy of WhoHoldsPendingConditions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsPendingConditionsCopyWith<_WhoHoldsPendingConditions> get copyWith => __$WhoHoldsPendingConditionsCopyWithImpl<_WhoHoldsPendingConditions>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsPendingConditions&&const DeepCollectionEquality().equals(other._conditions, _conditions)&&(identical(other.broader, broader) || other.broader == broader)&&(identical(other.deadlineAt, deadlineAt) || other.deadlineAt == deadlineAt)&&(identical(other.isRepick, isRepick) || other.isRepick == isRepick));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_conditions),broader,deadlineAt,isRepick);

@override
String toString() {
  return 'WhoHoldsPendingConditions(conditions: $conditions, broader: $broader, deadlineAt: $deadlineAt, isRepick: $isRepick)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsPendingConditionsCopyWith<$Res> implements $WhoHoldsPendingConditionsCopyWith<$Res> {
  factory _$WhoHoldsPendingConditionsCopyWith(_WhoHoldsPendingConditions value, $Res Function(_WhoHoldsPendingConditions) _then) = __$WhoHoldsPendingConditionsCopyWithImpl;
@override @useResult
$Res call({
 List<WhoHoldsCondition> conditions, int broader, DateTime deadlineAt, bool isRepick
});




}
/// @nodoc
class __$WhoHoldsPendingConditionsCopyWithImpl<$Res>
    implements _$WhoHoldsPendingConditionsCopyWith<$Res> {
  __$WhoHoldsPendingConditionsCopyWithImpl(this._self, this._then);

  final _WhoHoldsPendingConditions _self;
  final $Res Function(_WhoHoldsPendingConditions) _then;

/// Create a copy of WhoHoldsPendingConditions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conditions = null,Object? broader = null,Object? deadlineAt = null,Object? isRepick = null,}) {
  return _then(_WhoHoldsPendingConditions(
conditions: null == conditions ? _self._conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<WhoHoldsCondition>,broader: null == broader ? _self.broader : broader // ignore: cast_nullable_to_non_nullable
as int,deadlineAt: null == deadlineAt ? _self.deadlineAt : deadlineAt // ignore: cast_nullable_to_non_nullable
as DateTime,isRepick: null == isRepick ? _self.isRepick : isRepick // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$WhoHoldsSeat {

 String get participantId; WhoHoldsSeatState get state; int get stars; int get count;
/// Create a copy of WhoHoldsSeat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhoHoldsSeatCopyWith<WhoHoldsSeat> get copyWith => _$WhoHoldsSeatCopyWithImpl<WhoHoldsSeat>(this as WhoHoldsSeat, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhoHoldsSeat&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.state, state) || other.state == state)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,state,stars,count);

@override
String toString() {
  return 'WhoHoldsSeat(participantId: $participantId, state: $state, stars: $stars, count: $count)';
}


}

/// @nodoc
abstract mixin class $WhoHoldsSeatCopyWith<$Res>  {
  factory $WhoHoldsSeatCopyWith(WhoHoldsSeat value, $Res Function(WhoHoldsSeat) _then) = _$WhoHoldsSeatCopyWithImpl;
@useResult
$Res call({
 String participantId, WhoHoldsSeatState state, int stars, int count
});




}
/// @nodoc
class _$WhoHoldsSeatCopyWithImpl<$Res>
    implements $WhoHoldsSeatCopyWith<$Res> {
  _$WhoHoldsSeatCopyWithImpl(this._self, this._then);

  final WhoHoldsSeat _self;
  final $Res Function(WhoHoldsSeat) _then;

/// Create a copy of WhoHoldsSeat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? participantId = null,Object? state = null,Object? stars = null,Object? count = null,}) {
  return _then(_self.copyWith(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as WhoHoldsSeatState,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WhoHoldsSeat].
extension WhoHoldsSeatPatterns on WhoHoldsSeat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhoHoldsSeat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhoHoldsSeat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhoHoldsSeat value)  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsSeat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhoHoldsSeat value)?  $default,){
final _that = this;
switch (_that) {
case _WhoHoldsSeat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String participantId,  WhoHoldsSeatState state,  int stars,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhoHoldsSeat() when $default != null:
return $default(_that.participantId,_that.state,_that.stars,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String participantId,  WhoHoldsSeatState state,  int stars,  int count)  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsSeat():
return $default(_that.participantId,_that.state,_that.stars,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String participantId,  WhoHoldsSeatState state,  int stars,  int count)?  $default,) {final _that = this;
switch (_that) {
case _WhoHoldsSeat() when $default != null:
return $default(_that.participantId,_that.state,_that.stars,_that.count);case _:
  return null;

}
}

}

/// @nodoc


class _WhoHoldsSeat implements WhoHoldsSeat {
  const _WhoHoldsSeat({required this.participantId, this.state = WhoHoldsSeatState.picking, this.stars = 0, this.count = 0});
  

@override final  String participantId;
@override@JsonKey() final  WhoHoldsSeatState state;
@override@JsonKey() final  int stars;
@override@JsonKey() final  int count;

/// Create a copy of WhoHoldsSeat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhoHoldsSeatCopyWith<_WhoHoldsSeat> get copyWith => __$WhoHoldsSeatCopyWithImpl<_WhoHoldsSeat>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhoHoldsSeat&&(identical(other.participantId, participantId) || other.participantId == participantId)&&(identical(other.state, state) || other.state == state)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode => Object.hash(runtimeType,participantId,state,stars,count);

@override
String toString() {
  return 'WhoHoldsSeat(participantId: $participantId, state: $state, stars: $stars, count: $count)';
}


}

/// @nodoc
abstract mixin class _$WhoHoldsSeatCopyWith<$Res> implements $WhoHoldsSeatCopyWith<$Res> {
  factory _$WhoHoldsSeatCopyWith(_WhoHoldsSeat value, $Res Function(_WhoHoldsSeat) _then) = __$WhoHoldsSeatCopyWithImpl;
@override @useResult
$Res call({
 String participantId, WhoHoldsSeatState state, int stars, int count
});




}
/// @nodoc
class __$WhoHoldsSeatCopyWithImpl<$Res>
    implements _$WhoHoldsSeatCopyWith<$Res> {
  __$WhoHoldsSeatCopyWithImpl(this._self, this._then);

  final _WhoHoldsSeat _self;
  final $Res Function(_WhoHoldsSeat) _then;

/// Create a copy of WhoHoldsSeat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? participantId = null,Object? state = null,Object? stars = null,Object? count = null,}) {
  return _then(_WhoHoldsSeat(
participantId: null == participantId ? _self.participantId : participantId // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as WhoHoldsSeatState,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
