// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hub_match_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HubCompetition {

 String get id; String get name; String get code;/// The league logo URL from the server; null shows [code] on a disc.
 String? get emblemUrl;
/// Create a copy of HubCompetition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubCompetitionCopyWith<HubCompetition> get copyWith => _$HubCompetitionCopyWithImpl<HubCompetition>(this as HubCompetition, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubCompetition&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.emblemUrl, emblemUrl) || other.emblemUrl == emblemUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,code,emblemUrl);

@override
String toString() {
  return 'HubCompetition(id: $id, name: $name, code: $code, emblemUrl: $emblemUrl)';
}


}

/// @nodoc
abstract mixin class $HubCompetitionCopyWith<$Res>  {
  factory $HubCompetitionCopyWith(HubCompetition value, $Res Function(HubCompetition) _then) = _$HubCompetitionCopyWithImpl;
@useResult
$Res call({
 String id, String name, String code, String? emblemUrl
});




}
/// @nodoc
class _$HubCompetitionCopyWithImpl<$Res>
    implements $HubCompetitionCopyWith<$Res> {
  _$HubCompetitionCopyWithImpl(this._self, this._then);

  final HubCompetition _self;
  final $Res Function(HubCompetition) _then;

/// Create a copy of HubCompetition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = null,Object? emblemUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,emblemUrl: freezed == emblemUrl ? _self.emblemUrl : emblemUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HubCompetition].
extension HubCompetitionPatterns on HubCompetition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubCompetition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubCompetition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubCompetition value)  $default,){
final _that = this;
switch (_that) {
case _HubCompetition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubCompetition value)?  $default,){
final _that = this;
switch (_that) {
case _HubCompetition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String code,  String? emblemUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubCompetition() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.emblemUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String code,  String? emblemUrl)  $default,) {final _that = this;
switch (_that) {
case _HubCompetition():
return $default(_that.id,_that.name,_that.code,_that.emblemUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String code,  String? emblemUrl)?  $default,) {final _that = this;
switch (_that) {
case _HubCompetition() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.emblemUrl);case _:
  return null;

}
}

}

/// @nodoc


class _HubCompetition implements HubCompetition {
  const _HubCompetition({required this.id, required this.name, required this.code, this.emblemUrl});
  

@override final  String id;
@override final  String name;
@override final  String code;
/// The league logo URL from the server; null shows [code] on a disc.
@override final  String? emblemUrl;

/// Create a copy of HubCompetition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubCompetitionCopyWith<_HubCompetition> get copyWith => __$HubCompetitionCopyWithImpl<_HubCompetition>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubCompetition&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.emblemUrl, emblemUrl) || other.emblemUrl == emblemUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,code,emblemUrl);

@override
String toString() {
  return 'HubCompetition(id: $id, name: $name, code: $code, emblemUrl: $emblemUrl)';
}


}

/// @nodoc
abstract mixin class _$HubCompetitionCopyWith<$Res> implements $HubCompetitionCopyWith<$Res> {
  factory _$HubCompetitionCopyWith(_HubCompetition value, $Res Function(_HubCompetition) _then) = __$HubCompetitionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String code, String? emblemUrl
});




}
/// @nodoc
class __$HubCompetitionCopyWithImpl<$Res>
    implements _$HubCompetitionCopyWith<$Res> {
  __$HubCompetitionCopyWithImpl(this._self, this._then);

  final _HubCompetition _self;
  final $Res Function(_HubCompetition) _then;

/// Create a copy of HubCompetition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = null,Object? emblemUrl = freezed,}) {
  return _then(_HubCompetition(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,emblemUrl: freezed == emblemUrl ? _self.emblemUrl : emblemUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$HubTeam {

 String get id; String get name; String? get shortName;/// The club or national team crest URL from the server.
 String? get crestUrl;
/// Create a copy of HubTeam
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubTeamCopyWith<HubTeam> get copyWith => _$HubTeamCopyWithImpl<HubTeam>(this as HubTeam, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubTeam&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortName, shortName) || other.shortName == shortName)&&(identical(other.crestUrl, crestUrl) || other.crestUrl == crestUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,shortName,crestUrl);

@override
String toString() {
  return 'HubTeam(id: $id, name: $name, shortName: $shortName, crestUrl: $crestUrl)';
}


}

/// @nodoc
abstract mixin class $HubTeamCopyWith<$Res>  {
  factory $HubTeamCopyWith(HubTeam value, $Res Function(HubTeam) _then) = _$HubTeamCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? shortName, String? crestUrl
});




}
/// @nodoc
class _$HubTeamCopyWithImpl<$Res>
    implements $HubTeamCopyWith<$Res> {
  _$HubTeamCopyWithImpl(this._self, this._then);

  final HubTeam _self;
  final $Res Function(HubTeam) _then;

/// Create a copy of HubTeam
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? shortName = freezed,Object? crestUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortName: freezed == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String?,crestUrl: freezed == crestUrl ? _self.crestUrl : crestUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HubTeam].
extension HubTeamPatterns on HubTeam {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubTeam value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubTeam() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubTeam value)  $default,){
final _that = this;
switch (_that) {
case _HubTeam():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubTeam value)?  $default,){
final _that = this;
switch (_that) {
case _HubTeam() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? shortName,  String? crestUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubTeam() when $default != null:
return $default(_that.id,_that.name,_that.shortName,_that.crestUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? shortName,  String? crestUrl)  $default,) {final _that = this;
switch (_that) {
case _HubTeam():
return $default(_that.id,_that.name,_that.shortName,_that.crestUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? shortName,  String? crestUrl)?  $default,) {final _that = this;
switch (_that) {
case _HubTeam() when $default != null:
return $default(_that.id,_that.name,_that.shortName,_that.crestUrl);case _:
  return null;

}
}

}

/// @nodoc


class _HubTeam extends HubTeam {
  const _HubTeam({required this.id, required this.name, this.shortName, this.crestUrl}): super._();
  

@override final  String id;
@override final  String name;
@override final  String? shortName;
/// The club or national team crest URL from the server.
@override final  String? crestUrl;

/// Create a copy of HubTeam
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubTeamCopyWith<_HubTeam> get copyWith => __$HubTeamCopyWithImpl<_HubTeam>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubTeam&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortName, shortName) || other.shortName == shortName)&&(identical(other.crestUrl, crestUrl) || other.crestUrl == crestUrl));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,shortName,crestUrl);

@override
String toString() {
  return 'HubTeam(id: $id, name: $name, shortName: $shortName, crestUrl: $crestUrl)';
}


}

/// @nodoc
abstract mixin class _$HubTeamCopyWith<$Res> implements $HubTeamCopyWith<$Res> {
  factory _$HubTeamCopyWith(_HubTeam value, $Res Function(_HubTeam) _then) = __$HubTeamCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? shortName, String? crestUrl
});




}
/// @nodoc
class __$HubTeamCopyWithImpl<$Res>
    implements _$HubTeamCopyWith<$Res> {
  __$HubTeamCopyWithImpl(this._self, this._then);

  final _HubTeam _self;
  final $Res Function(_HubTeam) _then;

/// Create a copy of HubTeam
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? shortName = freezed,Object? crestUrl = freezed,}) {
  return _then(_HubTeam(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortName: freezed == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String?,crestUrl: freezed == crestUrl ? _self.crestUrl : crestUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$HubMatchScore {

 int get home; int get away;
/// Create a copy of HubMatchScore
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMatchScoreCopyWith<HubMatchScore> get copyWith => _$HubMatchScoreCopyWithImpl<HubMatchScore>(this as HubMatchScore, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMatchScore&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away));
}


@override
int get hashCode => Object.hash(runtimeType,home,away);

@override
String toString() {
  return 'HubMatchScore(home: $home, away: $away)';
}


}

/// @nodoc
abstract mixin class $HubMatchScoreCopyWith<$Res>  {
  factory $HubMatchScoreCopyWith(HubMatchScore value, $Res Function(HubMatchScore) _then) = _$HubMatchScoreCopyWithImpl;
@useResult
$Res call({
 int home, int away
});




}
/// @nodoc
class _$HubMatchScoreCopyWithImpl<$Res>
    implements $HubMatchScoreCopyWith<$Res> {
  _$HubMatchScoreCopyWithImpl(this._self, this._then);

  final HubMatchScore _self;
  final $Res Function(HubMatchScore) _then;

/// Create a copy of HubMatchScore
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? home = null,Object? away = null,}) {
  return _then(_self.copyWith(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as int,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HubMatchScore].
extension HubMatchScorePatterns on HubMatchScore {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubMatchScore value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubMatchScore() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubMatchScore value)  $default,){
final _that = this;
switch (_that) {
case _HubMatchScore():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubMatchScore value)?  $default,){
final _that = this;
switch (_that) {
case _HubMatchScore() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int home,  int away)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMatchScore() when $default != null:
return $default(_that.home,_that.away);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int home,  int away)  $default,) {final _that = this;
switch (_that) {
case _HubMatchScore():
return $default(_that.home,_that.away);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int home,  int away)?  $default,) {final _that = this;
switch (_that) {
case _HubMatchScore() when $default != null:
return $default(_that.home,_that.away);case _:
  return null;

}
}

}

/// @nodoc


class _HubMatchScore implements HubMatchScore {
  const _HubMatchScore({required this.home, required this.away});
  

@override final  int home;
@override final  int away;

/// Create a copy of HubMatchScore
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMatchScoreCopyWith<_HubMatchScore> get copyWith => __$HubMatchScoreCopyWithImpl<_HubMatchScore>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMatchScore&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away));
}


@override
int get hashCode => Object.hash(runtimeType,home,away);

@override
String toString() {
  return 'HubMatchScore(home: $home, away: $away)';
}


}

/// @nodoc
abstract mixin class _$HubMatchScoreCopyWith<$Res> implements $HubMatchScoreCopyWith<$Res> {
  factory _$HubMatchScoreCopyWith(_HubMatchScore value, $Res Function(_HubMatchScore) _then) = __$HubMatchScoreCopyWithImpl;
@override @useResult
$Res call({
 int home, int away
});




}
/// @nodoc
class __$HubMatchScoreCopyWithImpl<$Res>
    implements _$HubMatchScoreCopyWith<$Res> {
  __$HubMatchScoreCopyWithImpl(this._self, this._then);

  final _HubMatchScore _self;
  final $Res Function(_HubMatchScore) _then;

/// Create a copy of HubMatchScore
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? home = null,Object? away = null,}) {
  return _then(_HubMatchScore(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as int,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$HubMatch {

 String get id; String get competitionId; String get competitionName; String? get competitionEmblemUrl; HubTeam get homeTeam; HubTeam get awayTeam; DateTime get kickoffAt; HubMatchStatus get status; bool get isPredictable; String? get roundLabel; HubMatchScore? get score; int? get liveMinute; int? get friendsPredictedCount;
/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubMatchCopyWith<HubMatch> get copyWith => _$HubMatchCopyWithImpl<HubMatch>(this as HubMatch, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubMatch&&(identical(other.id, id) || other.id == id)&&(identical(other.competitionId, competitionId) || other.competitionId == competitionId)&&(identical(other.competitionName, competitionName) || other.competitionName == competitionName)&&(identical(other.competitionEmblemUrl, competitionEmblemUrl) || other.competitionEmblemUrl == competitionEmblemUrl)&&(identical(other.homeTeam, homeTeam) || other.homeTeam == homeTeam)&&(identical(other.awayTeam, awayTeam) || other.awayTeam == awayTeam)&&(identical(other.kickoffAt, kickoffAt) || other.kickoffAt == kickoffAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.isPredictable, isPredictable) || other.isPredictable == isPredictable)&&(identical(other.roundLabel, roundLabel) || other.roundLabel == roundLabel)&&(identical(other.score, score) || other.score == score)&&(identical(other.liveMinute, liveMinute) || other.liveMinute == liveMinute)&&(identical(other.friendsPredictedCount, friendsPredictedCount) || other.friendsPredictedCount == friendsPredictedCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,competitionId,competitionName,competitionEmblemUrl,homeTeam,awayTeam,kickoffAt,status,isPredictable,roundLabel,score,liveMinute,friendsPredictedCount);

@override
String toString() {
  return 'HubMatch(id: $id, competitionId: $competitionId, competitionName: $competitionName, competitionEmblemUrl: $competitionEmblemUrl, homeTeam: $homeTeam, awayTeam: $awayTeam, kickoffAt: $kickoffAt, status: $status, isPredictable: $isPredictable, roundLabel: $roundLabel, score: $score, liveMinute: $liveMinute, friendsPredictedCount: $friendsPredictedCount)';
}


}

/// @nodoc
abstract mixin class $HubMatchCopyWith<$Res>  {
  factory $HubMatchCopyWith(HubMatch value, $Res Function(HubMatch) _then) = _$HubMatchCopyWithImpl;
@useResult
$Res call({
 String id, String competitionId, String competitionName, String? competitionEmblemUrl, HubTeam homeTeam, HubTeam awayTeam, DateTime kickoffAt, HubMatchStatus status, bool isPredictable, String? roundLabel, HubMatchScore? score, int? liveMinute, int? friendsPredictedCount
});


$HubTeamCopyWith<$Res> get homeTeam;$HubTeamCopyWith<$Res> get awayTeam;$HubMatchScoreCopyWith<$Res>? get score;

}
/// @nodoc
class _$HubMatchCopyWithImpl<$Res>
    implements $HubMatchCopyWith<$Res> {
  _$HubMatchCopyWithImpl(this._self, this._then);

  final HubMatch _self;
  final $Res Function(HubMatch) _then;

/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? competitionId = null,Object? competitionName = null,Object? competitionEmblemUrl = freezed,Object? homeTeam = null,Object? awayTeam = null,Object? kickoffAt = null,Object? status = null,Object? isPredictable = null,Object? roundLabel = freezed,Object? score = freezed,Object? liveMinute = freezed,Object? friendsPredictedCount = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,competitionId: null == competitionId ? _self.competitionId : competitionId // ignore: cast_nullable_to_non_nullable
as String,competitionName: null == competitionName ? _self.competitionName : competitionName // ignore: cast_nullable_to_non_nullable
as String,competitionEmblemUrl: freezed == competitionEmblemUrl ? _self.competitionEmblemUrl : competitionEmblemUrl // ignore: cast_nullable_to_non_nullable
as String?,homeTeam: null == homeTeam ? _self.homeTeam : homeTeam // ignore: cast_nullable_to_non_nullable
as HubTeam,awayTeam: null == awayTeam ? _self.awayTeam : awayTeam // ignore: cast_nullable_to_non_nullable
as HubTeam,kickoffAt: null == kickoffAt ? _self.kickoffAt : kickoffAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HubMatchStatus,isPredictable: null == isPredictable ? _self.isPredictable : isPredictable // ignore: cast_nullable_to_non_nullable
as bool,roundLabel: freezed == roundLabel ? _self.roundLabel : roundLabel // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as HubMatchScore?,liveMinute: freezed == liveMinute ? _self.liveMinute : liveMinute // ignore: cast_nullable_to_non_nullable
as int?,friendsPredictedCount: freezed == friendsPredictedCount ? _self.friendsPredictedCount : friendsPredictedCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamCopyWith<$Res> get homeTeam {
  
  return $HubTeamCopyWith<$Res>(_self.homeTeam, (value) {
    return _then(_self.copyWith(homeTeam: value));
  });
}/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamCopyWith<$Res> get awayTeam {
  
  return $HubTeamCopyWith<$Res>(_self.awayTeam, (value) {
    return _then(_self.copyWith(awayTeam: value));
  });
}/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubMatchScoreCopyWith<$Res>? get score {
    if (_self.score == null) {
    return null;
  }

  return $HubMatchScoreCopyWith<$Res>(_self.score!, (value) {
    return _then(_self.copyWith(score: value));
  });
}
}


/// Adds pattern-matching-related methods to [HubMatch].
extension HubMatchPatterns on HubMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubMatch value)  $default,){
final _that = this;
switch (_that) {
case _HubMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubMatch value)?  $default,){
final _that = this;
switch (_that) {
case _HubMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String competitionId,  String competitionName,  String? competitionEmblemUrl,  HubTeam homeTeam,  HubTeam awayTeam,  DateTime kickoffAt,  HubMatchStatus status,  bool isPredictable,  String? roundLabel,  HubMatchScore? score,  int? liveMinute,  int? friendsPredictedCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubMatch() when $default != null:
return $default(_that.id,_that.competitionId,_that.competitionName,_that.competitionEmblemUrl,_that.homeTeam,_that.awayTeam,_that.kickoffAt,_that.status,_that.isPredictable,_that.roundLabel,_that.score,_that.liveMinute,_that.friendsPredictedCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String competitionId,  String competitionName,  String? competitionEmblemUrl,  HubTeam homeTeam,  HubTeam awayTeam,  DateTime kickoffAt,  HubMatchStatus status,  bool isPredictable,  String? roundLabel,  HubMatchScore? score,  int? liveMinute,  int? friendsPredictedCount)  $default,) {final _that = this;
switch (_that) {
case _HubMatch():
return $default(_that.id,_that.competitionId,_that.competitionName,_that.competitionEmblemUrl,_that.homeTeam,_that.awayTeam,_that.kickoffAt,_that.status,_that.isPredictable,_that.roundLabel,_that.score,_that.liveMinute,_that.friendsPredictedCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String competitionId,  String competitionName,  String? competitionEmblemUrl,  HubTeam homeTeam,  HubTeam awayTeam,  DateTime kickoffAt,  HubMatchStatus status,  bool isPredictable,  String? roundLabel,  HubMatchScore? score,  int? liveMinute,  int? friendsPredictedCount)?  $default,) {final _that = this;
switch (_that) {
case _HubMatch() when $default != null:
return $default(_that.id,_that.competitionId,_that.competitionName,_that.competitionEmblemUrl,_that.homeTeam,_that.awayTeam,_that.kickoffAt,_that.status,_that.isPredictable,_that.roundLabel,_that.score,_that.liveMinute,_that.friendsPredictedCount);case _:
  return null;

}
}

}

/// @nodoc


class _HubMatch implements HubMatch {
  const _HubMatch({required this.id, required this.competitionId, required this.competitionName, this.competitionEmblemUrl, required this.homeTeam, required this.awayTeam, required this.kickoffAt, required this.status, required this.isPredictable, this.roundLabel, this.score, this.liveMinute, this.friendsPredictedCount});
  

@override final  String id;
@override final  String competitionId;
@override final  String competitionName;
@override final  String? competitionEmblemUrl;
@override final  HubTeam homeTeam;
@override final  HubTeam awayTeam;
@override final  DateTime kickoffAt;
@override final  HubMatchStatus status;
@override final  bool isPredictable;
@override final  String? roundLabel;
@override final  HubMatchScore? score;
@override final  int? liveMinute;
@override final  int? friendsPredictedCount;

/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubMatchCopyWith<_HubMatch> get copyWith => __$HubMatchCopyWithImpl<_HubMatch>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubMatch&&(identical(other.id, id) || other.id == id)&&(identical(other.competitionId, competitionId) || other.competitionId == competitionId)&&(identical(other.competitionName, competitionName) || other.competitionName == competitionName)&&(identical(other.competitionEmblemUrl, competitionEmblemUrl) || other.competitionEmblemUrl == competitionEmblemUrl)&&(identical(other.homeTeam, homeTeam) || other.homeTeam == homeTeam)&&(identical(other.awayTeam, awayTeam) || other.awayTeam == awayTeam)&&(identical(other.kickoffAt, kickoffAt) || other.kickoffAt == kickoffAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.isPredictable, isPredictable) || other.isPredictable == isPredictable)&&(identical(other.roundLabel, roundLabel) || other.roundLabel == roundLabel)&&(identical(other.score, score) || other.score == score)&&(identical(other.liveMinute, liveMinute) || other.liveMinute == liveMinute)&&(identical(other.friendsPredictedCount, friendsPredictedCount) || other.friendsPredictedCount == friendsPredictedCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,competitionId,competitionName,competitionEmblemUrl,homeTeam,awayTeam,kickoffAt,status,isPredictable,roundLabel,score,liveMinute,friendsPredictedCount);

@override
String toString() {
  return 'HubMatch(id: $id, competitionId: $competitionId, competitionName: $competitionName, competitionEmblemUrl: $competitionEmblemUrl, homeTeam: $homeTeam, awayTeam: $awayTeam, kickoffAt: $kickoffAt, status: $status, isPredictable: $isPredictable, roundLabel: $roundLabel, score: $score, liveMinute: $liveMinute, friendsPredictedCount: $friendsPredictedCount)';
}


}

/// @nodoc
abstract mixin class _$HubMatchCopyWith<$Res> implements $HubMatchCopyWith<$Res> {
  factory _$HubMatchCopyWith(_HubMatch value, $Res Function(_HubMatch) _then) = __$HubMatchCopyWithImpl;
@override @useResult
$Res call({
 String id, String competitionId, String competitionName, String? competitionEmblemUrl, HubTeam homeTeam, HubTeam awayTeam, DateTime kickoffAt, HubMatchStatus status, bool isPredictable, String? roundLabel, HubMatchScore? score, int? liveMinute, int? friendsPredictedCount
});


@override $HubTeamCopyWith<$Res> get homeTeam;@override $HubTeamCopyWith<$Res> get awayTeam;@override $HubMatchScoreCopyWith<$Res>? get score;

}
/// @nodoc
class __$HubMatchCopyWithImpl<$Res>
    implements _$HubMatchCopyWith<$Res> {
  __$HubMatchCopyWithImpl(this._self, this._then);

  final _HubMatch _self;
  final $Res Function(_HubMatch) _then;

/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? competitionId = null,Object? competitionName = null,Object? competitionEmblemUrl = freezed,Object? homeTeam = null,Object? awayTeam = null,Object? kickoffAt = null,Object? status = null,Object? isPredictable = null,Object? roundLabel = freezed,Object? score = freezed,Object? liveMinute = freezed,Object? friendsPredictedCount = freezed,}) {
  return _then(_HubMatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,competitionId: null == competitionId ? _self.competitionId : competitionId // ignore: cast_nullable_to_non_nullable
as String,competitionName: null == competitionName ? _self.competitionName : competitionName // ignore: cast_nullable_to_non_nullable
as String,competitionEmblemUrl: freezed == competitionEmblemUrl ? _self.competitionEmblemUrl : competitionEmblemUrl // ignore: cast_nullable_to_non_nullable
as String?,homeTeam: null == homeTeam ? _self.homeTeam : homeTeam // ignore: cast_nullable_to_non_nullable
as HubTeam,awayTeam: null == awayTeam ? _self.awayTeam : awayTeam // ignore: cast_nullable_to_non_nullable
as HubTeam,kickoffAt: null == kickoffAt ? _self.kickoffAt : kickoffAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HubMatchStatus,isPredictable: null == isPredictable ? _self.isPredictable : isPredictable // ignore: cast_nullable_to_non_nullable
as bool,roundLabel: freezed == roundLabel ? _self.roundLabel : roundLabel // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as HubMatchScore?,liveMinute: freezed == liveMinute ? _self.liveMinute : liveMinute // ignore: cast_nullable_to_non_nullable
as int?,friendsPredictedCount: freezed == friendsPredictedCount ? _self.friendsPredictedCount : friendsPredictedCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamCopyWith<$Res> get homeTeam {
  
  return $HubTeamCopyWith<$Res>(_self.homeTeam, (value) {
    return _then(_self.copyWith(homeTeam: value));
  });
}/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubTeamCopyWith<$Res> get awayTeam {
  
  return $HubTeamCopyWith<$Res>(_self.awayTeam, (value) {
    return _then(_self.copyWith(awayTeam: value));
  });
}/// Create a copy of HubMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HubMatchScoreCopyWith<$Res>? get score {
    if (_self.score == null) {
    return null;
  }

  return $HubMatchScoreCopyWith<$Res>(_self.score!, (value) {
    return _then(_self.copyWith(score: value));
  });
}
}

/// @nodoc
mixin _$HubOwnPrediction {

 int get homeGoals; int get awayGoals; bool get isLocked; int? get points; String? get explanation;/// The Man of the Match pick (ADR-0037), or none.
 String? get motmPlayerId;/// The week's double sits on this prediction (DEC-104).
 bool get isDouble;
/// Create a copy of HubOwnPrediction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubOwnPredictionCopyWith<HubOwnPrediction> get copyWith => _$HubOwnPredictionCopyWithImpl<HubOwnPrediction>(this as HubOwnPrediction, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubOwnPrediction&&(identical(other.homeGoals, homeGoals) || other.homeGoals == homeGoals)&&(identical(other.awayGoals, awayGoals) || other.awayGoals == awayGoals)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.points, points) || other.points == points)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&(identical(other.motmPlayerId, motmPlayerId) || other.motmPlayerId == motmPlayerId)&&(identical(other.isDouble, isDouble) || other.isDouble == isDouble));
}


@override
int get hashCode => Object.hash(runtimeType,homeGoals,awayGoals,isLocked,points,explanation,motmPlayerId,isDouble);

@override
String toString() {
  return 'HubOwnPrediction(homeGoals: $homeGoals, awayGoals: $awayGoals, isLocked: $isLocked, points: $points, explanation: $explanation, motmPlayerId: $motmPlayerId, isDouble: $isDouble)';
}


}

/// @nodoc
abstract mixin class $HubOwnPredictionCopyWith<$Res>  {
  factory $HubOwnPredictionCopyWith(HubOwnPrediction value, $Res Function(HubOwnPrediction) _then) = _$HubOwnPredictionCopyWithImpl;
@useResult
$Res call({
 int homeGoals, int awayGoals, bool isLocked, int? points, String? explanation, String? motmPlayerId, bool isDouble
});




}
/// @nodoc
class _$HubOwnPredictionCopyWithImpl<$Res>
    implements $HubOwnPredictionCopyWith<$Res> {
  _$HubOwnPredictionCopyWithImpl(this._self, this._then);

  final HubOwnPrediction _self;
  final $Res Function(HubOwnPrediction) _then;

/// Create a copy of HubOwnPrediction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? homeGoals = null,Object? awayGoals = null,Object? isLocked = null,Object? points = freezed,Object? explanation = freezed,Object? motmPlayerId = freezed,Object? isDouble = null,}) {
  return _then(_self.copyWith(
homeGoals: null == homeGoals ? _self.homeGoals : homeGoals // ignore: cast_nullable_to_non_nullable
as int,awayGoals: null == awayGoals ? _self.awayGoals : awayGoals // ignore: cast_nullable_to_non_nullable
as int,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,motmPlayerId: freezed == motmPlayerId ? _self.motmPlayerId : motmPlayerId // ignore: cast_nullable_to_non_nullable
as String?,isDouble: null == isDouble ? _self.isDouble : isDouble // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [HubOwnPrediction].
extension HubOwnPredictionPatterns on HubOwnPrediction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubOwnPrediction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubOwnPrediction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubOwnPrediction value)  $default,){
final _that = this;
switch (_that) {
case _HubOwnPrediction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubOwnPrediction value)?  $default,){
final _that = this;
switch (_that) {
case _HubOwnPrediction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int homeGoals,  int awayGoals,  bool isLocked,  int? points,  String? explanation,  String? motmPlayerId,  bool isDouble)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubOwnPrediction() when $default != null:
return $default(_that.homeGoals,_that.awayGoals,_that.isLocked,_that.points,_that.explanation,_that.motmPlayerId,_that.isDouble);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int homeGoals,  int awayGoals,  bool isLocked,  int? points,  String? explanation,  String? motmPlayerId,  bool isDouble)  $default,) {final _that = this;
switch (_that) {
case _HubOwnPrediction():
return $default(_that.homeGoals,_that.awayGoals,_that.isLocked,_that.points,_that.explanation,_that.motmPlayerId,_that.isDouble);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int homeGoals,  int awayGoals,  bool isLocked,  int? points,  String? explanation,  String? motmPlayerId,  bool isDouble)?  $default,) {final _that = this;
switch (_that) {
case _HubOwnPrediction() when $default != null:
return $default(_that.homeGoals,_that.awayGoals,_that.isLocked,_that.points,_that.explanation,_that.motmPlayerId,_that.isDouble);case _:
  return null;

}
}

}

/// @nodoc


class _HubOwnPrediction implements HubOwnPrediction {
  const _HubOwnPrediction({required this.homeGoals, required this.awayGoals, required this.isLocked, this.points, this.explanation, this.motmPlayerId, this.isDouble = false});
  

@override final  int homeGoals;
@override final  int awayGoals;
@override final  bool isLocked;
@override final  int? points;
@override final  String? explanation;
/// The Man of the Match pick (ADR-0037), or none.
@override final  String? motmPlayerId;
/// The week's double sits on this prediction (DEC-104).
@override@JsonKey() final  bool isDouble;

/// Create a copy of HubOwnPrediction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubOwnPredictionCopyWith<_HubOwnPrediction> get copyWith => __$HubOwnPredictionCopyWithImpl<_HubOwnPrediction>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubOwnPrediction&&(identical(other.homeGoals, homeGoals) || other.homeGoals == homeGoals)&&(identical(other.awayGoals, awayGoals) || other.awayGoals == awayGoals)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.points, points) || other.points == points)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&(identical(other.motmPlayerId, motmPlayerId) || other.motmPlayerId == motmPlayerId)&&(identical(other.isDouble, isDouble) || other.isDouble == isDouble));
}


@override
int get hashCode => Object.hash(runtimeType,homeGoals,awayGoals,isLocked,points,explanation,motmPlayerId,isDouble);

@override
String toString() {
  return 'HubOwnPrediction(homeGoals: $homeGoals, awayGoals: $awayGoals, isLocked: $isLocked, points: $points, explanation: $explanation, motmPlayerId: $motmPlayerId, isDouble: $isDouble)';
}


}

/// @nodoc
abstract mixin class _$HubOwnPredictionCopyWith<$Res> implements $HubOwnPredictionCopyWith<$Res> {
  factory _$HubOwnPredictionCopyWith(_HubOwnPrediction value, $Res Function(_HubOwnPrediction) _then) = __$HubOwnPredictionCopyWithImpl;
@override @useResult
$Res call({
 int homeGoals, int awayGoals, bool isLocked, int? points, String? explanation, String? motmPlayerId, bool isDouble
});




}
/// @nodoc
class __$HubOwnPredictionCopyWithImpl<$Res>
    implements _$HubOwnPredictionCopyWith<$Res> {
  __$HubOwnPredictionCopyWithImpl(this._self, this._then);

  final _HubOwnPrediction _self;
  final $Res Function(_HubOwnPrediction) _then;

/// Create a copy of HubOwnPrediction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? homeGoals = null,Object? awayGoals = null,Object? isLocked = null,Object? points = freezed,Object? explanation = freezed,Object? motmPlayerId = freezed,Object? isDouble = null,}) {
  return _then(_HubOwnPrediction(
homeGoals: null == homeGoals ? _self.homeGoals : homeGoals // ignore: cast_nullable_to_non_nullable
as int,awayGoals: null == awayGoals ? _self.awayGoals : awayGoals // ignore: cast_nullable_to_non_nullable
as int,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,motmPlayerId: freezed == motmPlayerId ? _self.motmPlayerId : motmPlayerId // ignore: cast_nullable_to_non_nullable
as String?,isDouble: null == isDouble ? _self.isDouble : isDouble // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
