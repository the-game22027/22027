// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_invite_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomInviteDtoCWProxy {
  RoomInviteDto code(String code);

  RoomInviteDto expiresAt(String expiresAt);

  RoomInviteDto inviteId(String inviteId);

  RoomInviteDto inviteUrl(String inviteUrl);

  RoomInviteDto inviter(PublicUserDto inviter);

  RoomInviteDto maxPlayers(num maxPlayers);

  RoomInviteDto memberCount(num memberCount);

  RoomInviteDto roomId(String roomId);

  RoomInviteDto segments(List<RoomSegmentDto> segments);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomInviteDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomInviteDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomInviteDto call({
    String code,
    String expiresAt,
    String inviteId,
    String inviteUrl,
    PublicUserDto inviter,
    num maxPlayers,
    num memberCount,
    String roomId,
    List<RoomSegmentDto> segments,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomInviteDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomInviteDto.copyWith.fieldName(...)`
class _$RoomInviteDtoCWProxyImpl implements _$RoomInviteDtoCWProxy {
  const _$RoomInviteDtoCWProxyImpl(this._value);

  final RoomInviteDto _value;

  @override
  RoomInviteDto code(String code) => this(code: code);

  @override
  RoomInviteDto expiresAt(String expiresAt) => this(expiresAt: expiresAt);

  @override
  RoomInviteDto inviteId(String inviteId) => this(inviteId: inviteId);

  @override
  RoomInviteDto inviteUrl(String inviteUrl) => this(inviteUrl: inviteUrl);

  @override
  RoomInviteDto inviter(PublicUserDto inviter) => this(inviter: inviter);

  @override
  RoomInviteDto maxPlayers(num maxPlayers) => this(maxPlayers: maxPlayers);

  @override
  RoomInviteDto memberCount(num memberCount) => this(memberCount: memberCount);

  @override
  RoomInviteDto roomId(String roomId) => this(roomId: roomId);

  @override
  RoomInviteDto segments(List<RoomSegmentDto> segments) =>
      this(segments: segments);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomInviteDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomInviteDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomInviteDto call({
    Object? code = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
    Object? inviteId = const $CopyWithPlaceholder(),
    Object? inviteUrl = const $CopyWithPlaceholder(),
    Object? inviter = const $CopyWithPlaceholder(),
    Object? maxPlayers = const $CopyWithPlaceholder(),
    Object? memberCount = const $CopyWithPlaceholder(),
    Object? roomId = const $CopyWithPlaceholder(),
    Object? segments = const $CopyWithPlaceholder(),
  }) {
    return RoomInviteDto(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as String,
      inviteId: inviteId == const $CopyWithPlaceholder()
          ? _value.inviteId
          // ignore: cast_nullable_to_non_nullable
          : inviteId as String,
      inviteUrl: inviteUrl == const $CopyWithPlaceholder()
          ? _value.inviteUrl
          // ignore: cast_nullable_to_non_nullable
          : inviteUrl as String,
      inviter: inviter == const $CopyWithPlaceholder()
          ? _value.inviter
          // ignore: cast_nullable_to_non_nullable
          : inviter as PublicUserDto,
      maxPlayers: maxPlayers == const $CopyWithPlaceholder()
          ? _value.maxPlayers
          // ignore: cast_nullable_to_non_nullable
          : maxPlayers as num,
      memberCount: memberCount == const $CopyWithPlaceholder()
          ? _value.memberCount
          // ignore: cast_nullable_to_non_nullable
          : memberCount as num,
      roomId: roomId == const $CopyWithPlaceholder()
          ? _value.roomId
          // ignore: cast_nullable_to_non_nullable
          : roomId as String,
      segments: segments == const $CopyWithPlaceholder()
          ? _value.segments
          // ignore: cast_nullable_to_non_nullable
          : segments as List<RoomSegmentDto>,
    );
  }
}

extension $RoomInviteDtoCopyWith on RoomInviteDto {
  /// Returns a callable class that can be used as follows: `instanceOfRoomInviteDto.copyWith(...)` or like so:`instanceOfRoomInviteDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomInviteDtoCWProxy get copyWith => _$RoomInviteDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomInviteDto _$RoomInviteDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoomInviteDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'code',
          'expiresAt',
          'inviteId',
          'inviteUrl',
          'inviter',
          'maxPlayers',
          'memberCount',
          'roomId',
          'segments',
        ],
      );
      final val = RoomInviteDto(
        code: $checkedConvert('code', (v) => v as String),
        expiresAt: $checkedConvert('expiresAt', (v) => v as String),
        inviteId: $checkedConvert('inviteId', (v) => v as String),
        inviteUrl: $checkedConvert('inviteUrl', (v) => v as String),
        inviter: $checkedConvert(
          'inviter',
          (v) => PublicUserDto.fromJson(v as Map<String, dynamic>),
        ),
        maxPlayers: $checkedConvert('maxPlayers', (v) => v as num),
        memberCount: $checkedConvert('memberCount', (v) => v as num),
        roomId: $checkedConvert('roomId', (v) => v as String),
        segments: $checkedConvert(
          'segments',
          (v) => (v as List<dynamic>)
              .map((e) => RoomSegmentDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RoomInviteDtoToJson(RoomInviteDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'expiresAt': instance.expiresAt,
      'inviteId': instance.inviteId,
      'inviteUrl': instance.inviteUrl,
      'inviter': instance.inviter.toJson(),
      'maxPlayers': instance.maxPlayers,
      'memberCount': instance.memberCount,
      'roomId': instance.roomId,
      'segments': instance.segments.map((e) => e.toJson()).toList(),
    };
