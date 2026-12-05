// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'siege_cell.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SiegeCoord {

 int get row; int get col;
/// Create a copy of SiegeCoord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiegeCoordCopyWith<SiegeCoord> get copyWith => _$SiegeCoordCopyWithImpl<SiegeCoord>(this as SiegeCoord, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiegeCoord&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col));
}


@override
int get hashCode => Object.hash(runtimeType,row,col);

@override
String toString() {
  return 'SiegeCoord(row: $row, col: $col)';
}


}

/// @nodoc
abstract mixin class $SiegeCoordCopyWith<$Res>  {
  factory $SiegeCoordCopyWith(SiegeCoord value, $Res Function(SiegeCoord) _then) = _$SiegeCoordCopyWithImpl;
@useResult
$Res call({
 int row, int col
});




}
/// @nodoc
class _$SiegeCoordCopyWithImpl<$Res>
    implements $SiegeCoordCopyWith<$Res> {
  _$SiegeCoordCopyWithImpl(this._self, this._then);

  final SiegeCoord _self;
  final $Res Function(SiegeCoord) _then;

/// Create a copy of SiegeCoord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? row = null,Object? col = null,}) {
  return _then(_self.copyWith(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SiegeCoord].
extension SiegeCoordPatterns on SiegeCoord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiegeCoord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiegeCoord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiegeCoord value)  $default,){
final _that = this;
switch (_that) {
case _SiegeCoord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiegeCoord value)?  $default,){
final _that = this;
switch (_that) {
case _SiegeCoord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int row,  int col)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiegeCoord() when $default != null:
return $default(_that.row,_that.col);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int row,  int col)  $default,) {final _that = this;
switch (_that) {
case _SiegeCoord():
return $default(_that.row,_that.col);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int row,  int col)?  $default,) {final _that = this;
switch (_that) {
case _SiegeCoord() when $default != null:
return $default(_that.row,_that.col);case _:
  return null;

}
}

}

/// @nodoc


class _SiegeCoord extends SiegeCoord {
  const _SiegeCoord({required this.row, required this.col}): super._();
  

@override final  int row;
@override final  int col;

/// Create a copy of SiegeCoord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiegeCoordCopyWith<_SiegeCoord> get copyWith => __$SiegeCoordCopyWithImpl<_SiegeCoord>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiegeCoord&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col));
}


@override
int get hashCode => Object.hash(runtimeType,row,col);

@override
String toString() {
  return 'SiegeCoord(row: $row, col: $col)';
}


}

/// @nodoc
abstract mixin class _$SiegeCoordCopyWith<$Res> implements $SiegeCoordCopyWith<$Res> {
  factory _$SiegeCoordCopyWith(_SiegeCoord value, $Res Function(_SiegeCoord) _then) = __$SiegeCoordCopyWithImpl;
@override @useResult
$Res call({
 int row, int col
});




}
/// @nodoc
class __$SiegeCoordCopyWithImpl<$Res>
    implements _$SiegeCoordCopyWith<$Res> {
  __$SiegeCoordCopyWithImpl(this._self, this._then);

  final _SiegeCoord _self;
  final $Res Function(_SiegeCoord) _then;

/// Create a copy of SiegeCoord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? row = null,Object? col = null,}) {
  return _then(_SiegeCoord(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$SiegeClub {

 String get id; String get name;
/// Create a copy of SiegeClub
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiegeClubCopyWith<SiegeClub> get copyWith => _$SiegeClubCopyWithImpl<SiegeClub>(this as SiegeClub, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiegeClub&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,id,name);

@override
String toString() {
  return 'SiegeClub(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class $SiegeClubCopyWith<$Res>  {
  factory $SiegeClubCopyWith(SiegeClub value, $Res Function(SiegeClub) _then) = _$SiegeClubCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$SiegeClubCopyWithImpl<$Res>
    implements $SiegeClubCopyWith<$Res> {
  _$SiegeClubCopyWithImpl(this._self, this._then);

  final SiegeClub _self;
  final $Res Function(SiegeClub) _then;

/// Create a copy of SiegeClub
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SiegeClub].
extension SiegeClubPatterns on SiegeClub {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiegeClub value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiegeClub() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiegeClub value)  $default,){
final _that = this;
switch (_that) {
case _SiegeClub():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiegeClub value)?  $default,){
final _that = this;
switch (_that) {
case _SiegeClub() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiegeClub() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _SiegeClub():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _SiegeClub() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _SiegeClub implements SiegeClub {
  const _SiegeClub({required this.id, required this.name});
  

@override final  String id;
@override final  String name;

/// Create a copy of SiegeClub
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiegeClubCopyWith<_SiegeClub> get copyWith => __$SiegeClubCopyWithImpl<_SiegeClub>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiegeClub&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,id,name);

@override
String toString() {
  return 'SiegeClub(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$SiegeClubCopyWith<$Res> implements $SiegeClubCopyWith<$Res> {
  factory _$SiegeClubCopyWith(_SiegeClub value, $Res Function(_SiegeClub) _then) = __$SiegeClubCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$SiegeClubCopyWithImpl<$Res>
    implements _$SiegeClubCopyWith<$Res> {
  __$SiegeClubCopyWithImpl(this._self, this._then);

  final _SiegeClub _self;
  final $Res Function(_SiegeClub) _then;

/// Create a copy of SiegeClub
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_SiegeClub(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SiegeCell {

 SiegeClub get club; SiegeCellKind get kind; String get title; int? get threshold;
/// Create a copy of SiegeCell
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiegeCellCopyWith<SiegeCell> get copyWith => _$SiegeCellCopyWithImpl<SiegeCell>(this as SiegeCell, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiegeCell&&(identical(other.club, club) || other.club == club)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.threshold, threshold) || other.threshold == threshold));
}


@override
int get hashCode => Object.hash(runtimeType,club,kind,title,threshold);

@override
String toString() {
  return 'SiegeCell(club: $club, kind: $kind, title: $title, threshold: $threshold)';
}


}

/// @nodoc
abstract mixin class $SiegeCellCopyWith<$Res>  {
  factory $SiegeCellCopyWith(SiegeCell value, $Res Function(SiegeCell) _then) = _$SiegeCellCopyWithImpl;
@useResult
$Res call({
 SiegeClub club, SiegeCellKind kind, String title, int? threshold
});


$SiegeClubCopyWith<$Res> get club;

}
/// @nodoc
class _$SiegeCellCopyWithImpl<$Res>
    implements $SiegeCellCopyWith<$Res> {
  _$SiegeCellCopyWithImpl(this._self, this._then);

  final SiegeCell _self;
  final $Res Function(SiegeCell) _then;

/// Create a copy of SiegeCell
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? club = null,Object? kind = null,Object? title = null,Object? threshold = freezed,}) {
  return _then(_self.copyWith(
club: null == club ? _self.club : club // ignore: cast_nullable_to_non_nullable
as SiegeClub,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SiegeCellKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,threshold: freezed == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of SiegeCell
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeClubCopyWith<$Res> get club {
  
  return $SiegeClubCopyWith<$Res>(_self.club, (value) {
    return _then(_self.copyWith(club: value));
  });
}
}


/// Adds pattern-matching-related methods to [SiegeCell].
extension SiegeCellPatterns on SiegeCell {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiegeCell value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiegeCell() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiegeCell value)  $default,){
final _that = this;
switch (_that) {
case _SiegeCell():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiegeCell value)?  $default,){
final _that = this;
switch (_that) {
case _SiegeCell() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SiegeClub club,  SiegeCellKind kind,  String title,  int? threshold)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiegeCell() when $default != null:
return $default(_that.club,_that.kind,_that.title,_that.threshold);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SiegeClub club,  SiegeCellKind kind,  String title,  int? threshold)  $default,) {final _that = this;
switch (_that) {
case _SiegeCell():
return $default(_that.club,_that.kind,_that.title,_that.threshold);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SiegeClub club,  SiegeCellKind kind,  String title,  int? threshold)?  $default,) {final _that = this;
switch (_that) {
case _SiegeCell() when $default != null:
return $default(_that.club,_that.kind,_that.title,_that.threshold);case _:
  return null;

}
}

}

/// @nodoc


class _SiegeCell implements SiegeCell {
  const _SiegeCell({required this.club, required this.kind, required this.title, this.threshold});
  

@override final  SiegeClub club;
@override final  SiegeCellKind kind;
@override final  String title;
@override final  int? threshold;

/// Create a copy of SiegeCell
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiegeCellCopyWith<_SiegeCell> get copyWith => __$SiegeCellCopyWithImpl<_SiegeCell>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiegeCell&&(identical(other.club, club) || other.club == club)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.threshold, threshold) || other.threshold == threshold));
}


@override
int get hashCode => Object.hash(runtimeType,club,kind,title,threshold);

@override
String toString() {
  return 'SiegeCell(club: $club, kind: $kind, title: $title, threshold: $threshold)';
}


}

/// @nodoc
abstract mixin class _$SiegeCellCopyWith<$Res> implements $SiegeCellCopyWith<$Res> {
  factory _$SiegeCellCopyWith(_SiegeCell value, $Res Function(_SiegeCell) _then) = __$SiegeCellCopyWithImpl;
@override @useResult
$Res call({
 SiegeClub club, SiegeCellKind kind, String title, int? threshold
});


@override $SiegeClubCopyWith<$Res> get club;

}
/// @nodoc
class __$SiegeCellCopyWithImpl<$Res>
    implements _$SiegeCellCopyWith<$Res> {
  __$SiegeCellCopyWithImpl(this._self, this._then);

  final _SiegeCell _self;
  final $Res Function(_SiegeCell) _then;

/// Create a copy of SiegeCell
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? club = null,Object? kind = null,Object? title = null,Object? threshold = freezed,}) {
  return _then(_SiegeCell(
club: null == club ? _self.club : club // ignore: cast_nullable_to_non_nullable
as SiegeClub,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SiegeCellKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,threshold: freezed == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of SiegeCell
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiegeClubCopyWith<$Res> get club {
  
  return $SiegeClubCopyWith<$Res>(_self.club, (value) {
    return _then(_self.copyWith(club: value));
  });
}
}

/// @nodoc
mixin _$SiegeBoard {

 int get size; List<SiegeCell> get cells;
/// Create a copy of SiegeBoard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiegeBoardCopyWith<SiegeBoard> get copyWith => _$SiegeBoardCopyWithImpl<SiegeBoard>(this as SiegeBoard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiegeBoard&&(identical(other.size, size) || other.size == size)&&const DeepCollectionEquality().equals(other.cells, cells));
}


@override
int get hashCode => Object.hash(runtimeType,size,const DeepCollectionEquality().hash(cells));

@override
String toString() {
  return 'SiegeBoard(size: $size, cells: $cells)';
}


}

/// @nodoc
abstract mixin class $SiegeBoardCopyWith<$Res>  {
  factory $SiegeBoardCopyWith(SiegeBoard value, $Res Function(SiegeBoard) _then) = _$SiegeBoardCopyWithImpl;
@useResult
$Res call({
 int size, List<SiegeCell> cells
});




}
/// @nodoc
class _$SiegeBoardCopyWithImpl<$Res>
    implements $SiegeBoardCopyWith<$Res> {
  _$SiegeBoardCopyWithImpl(this._self, this._then);

  final SiegeBoard _self;
  final $Res Function(SiegeBoard) _then;

/// Create a copy of SiegeBoard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? size = null,Object? cells = null,}) {
  return _then(_self.copyWith(
size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,cells: null == cells ? _self.cells : cells // ignore: cast_nullable_to_non_nullable
as List<SiegeCell>,
  ));
}

}


/// Adds pattern-matching-related methods to [SiegeBoard].
extension SiegeBoardPatterns on SiegeBoard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiegeBoard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiegeBoard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiegeBoard value)  $default,){
final _that = this;
switch (_that) {
case _SiegeBoard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiegeBoard value)?  $default,){
final _that = this;
switch (_that) {
case _SiegeBoard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int size,  List<SiegeCell> cells)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiegeBoard() when $default != null:
return $default(_that.size,_that.cells);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int size,  List<SiegeCell> cells)  $default,) {final _that = this;
switch (_that) {
case _SiegeBoard():
return $default(_that.size,_that.cells);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int size,  List<SiegeCell> cells)?  $default,) {final _that = this;
switch (_that) {
case _SiegeBoard() when $default != null:
return $default(_that.size,_that.cells);case _:
  return null;

}
}

}

/// @nodoc


class _SiegeBoard extends SiegeBoard {
  const _SiegeBoard({required this.size, required final  List<SiegeCell> cells}): _cells = cells,super._();
  

@override final  int size;
 final  List<SiegeCell> _cells;
@override List<SiegeCell> get cells {
  if (_cells is EqualUnmodifiableListView) return _cells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cells);
}


/// Create a copy of SiegeBoard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiegeBoardCopyWith<_SiegeBoard> get copyWith => __$SiegeBoardCopyWithImpl<_SiegeBoard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiegeBoard&&(identical(other.size, size) || other.size == size)&&const DeepCollectionEquality().equals(other._cells, _cells));
}


@override
int get hashCode => Object.hash(runtimeType,size,const DeepCollectionEquality().hash(_cells));

@override
String toString() {
  return 'SiegeBoard(size: $size, cells: $cells)';
}


}

/// @nodoc
abstract mixin class _$SiegeBoardCopyWith<$Res> implements $SiegeBoardCopyWith<$Res> {
  factory _$SiegeBoardCopyWith(_SiegeBoard value, $Res Function(_SiegeBoard) _then) = __$SiegeBoardCopyWithImpl;
@override @useResult
$Res call({
 int size, List<SiegeCell> cells
});




}
/// @nodoc
class __$SiegeBoardCopyWithImpl<$Res>
    implements _$SiegeBoardCopyWith<$Res> {
  __$SiegeBoardCopyWithImpl(this._self, this._then);

  final _SiegeBoard _self;
  final $Res Function(_SiegeBoard) _then;

/// Create a copy of SiegeBoard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? size = null,Object? cells = null,}) {
  return _then(_SiegeBoard(
size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,cells: null == cells ? _self._cells : cells // ignore: cast_nullable_to_non_nullable
as List<SiegeCell>,
  ));
}


}

// dart format on
