// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'battle_room_member_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BattleRoomMemberDtoCWProxy {
  BattleRoomMemberDto joinedAt(String joinedAt);

  BattleRoomMemberDto user(PublicUserDto user);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleRoomMemberDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleRoomMemberDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleRoomMemberDto call({String joinedAt, PublicUserDto user});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBattleRoomMemberDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBattleRoomMemberDto.copyWith.fieldName(...)`
class _$BattleRoomMemberDtoCWProxyImpl implements _$BattleRoomMemberDtoCWProxy {
  const _$BattleRoomMemberDtoCWProxyImpl(this._value);

  final BattleRoomMemberDto _value;

  @override
  BattleRoomMemberDto joinedAt(String joinedAt) => this(joinedAt: joinedAt);

  @override
  BattleRoomMemberDto user(PublicUserDto user) => this(user: user);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BattleRoomMemberDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BattleRoomMemberDto(...).copyWith(id: 12, name: "My name")
  /// ````
  BattleRoomMemberDto call({
    Object? joinedAt = const $CopyWithPlaceholder(),
    Object? user = const $CopyWithPlaceholder(),
  }) {
    return BattleRoomMemberDto(
      joinedAt: joinedAt == const $CopyWithPlaceholder()
          ? _value.joinedAt
          // ignore: cast_nullable_to_non_nullable
          : joinedAt as String,
      user: user == const $CopyWithPlaceholder()
          ? _value.user
          // ignore: cast_nullable_to_non_nullable
          : user as PublicUserDto,
    );
  }
}

extension $BattleRoomMemberDtoCopyWith on BattleRoomMemberDto {
  /// Returns a callable class that can be used as follows: `instanceOfBattleRoomMemberDto.copyWith(...)` or like so:`instanceOfBattleRoomMemberDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BattleRoomMemberDtoCWProxy get copyWith =>
      _$BattleRoomMemberDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BattleRoomMemberDto _$BattleRoomMemberDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BattleRoomMemberDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['joinedAt', 'user']);
      final val = BattleRoomMemberDto(
        joinedAt: $checkedConvert('joinedAt', (v) => v as String),
        user: $checkedConvert(
          'user',
          (v) => PublicUserDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BattleRoomMemberDtoToJson(
  BattleRoomMemberDto instance,
) => <String, dynamic>{
  'joinedAt': instance.joinedAt,
  'user': instance.user.toJson(),
};
