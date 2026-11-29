//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/public_user_dto.dart';
import 'package:api_client/src/model/room_segment_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_invite_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomInviteDto {
  /// Returns a new [RoomInviteDto] instance.
  RoomInviteDto({
    required this.code,

    required this.expiresAt,

    required this.inviteId,

    required this.inviteUrl,

    required this.inviter,

    required this.maxPlayers,

    required this.memberCount,

    required this.roomId,

    required this.segments,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'expiresAt', required: true, includeIfNull: false)
  final String expiresAt;

  @JsonKey(name: r'inviteId', required: true, includeIfNull: false)
  final String inviteId;

  @JsonKey(name: r'inviteUrl', required: true, includeIfNull: false)
  final String inviteUrl;

  @JsonKey(name: r'inviter', required: true, includeIfNull: false)
  final PublicUserDto inviter;

  @JsonKey(name: r'maxPlayers', required: true, includeIfNull: false)
  final num maxPlayers;

  @JsonKey(name: r'memberCount', required: true, includeIfNull: false)
  final num memberCount;

  @JsonKey(name: r'roomId', required: true, includeIfNull: false)
  final String roomId;

  @JsonKey(name: r'segments', required: true, includeIfNull: false)
  final List<RoomSegmentDto> segments;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomInviteDto &&
          other.code == code &&
          other.expiresAt == expiresAt &&
          other.inviteId == inviteId &&
          other.inviteUrl == inviteUrl &&
          other.inviter == inviter &&
          other.maxPlayers == maxPlayers &&
          other.memberCount == memberCount &&
          other.roomId == roomId &&
          other.segments == segments;

  @override
  int get hashCode =>
      code.hashCode +
      expiresAt.hashCode +
      inviteId.hashCode +
      inviteUrl.hashCode +
      inviter.hashCode +
      maxPlayers.hashCode +
      memberCount.hashCode +
      roomId.hashCode +
      segments.hashCode;

  factory RoomInviteDto.fromJson(Map<String, dynamic> json) =>
      _$RoomInviteDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RoomInviteDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
