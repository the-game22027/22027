//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invite_friends_to_room_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InviteFriendsToRoomDto {
  /// Returns a new [InviteFriendsToRoomDto] instance.
  InviteFriendsToRoomDto({required this.userIds});

  /// Friends to invite; the server also caps the count at `rooms.invites.maxPerRequest` (DEC-90).
  @JsonKey(name: r'userIds', required: true, includeIfNull: false)
  final List<String> userIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InviteFriendsToRoomDto && other.userIds == userIds;

  @override
  int get hashCode => userIds.hashCode;

  factory InviteFriendsToRoomDto.fromJson(Map<String, dynamic> json) =>
      _$InviteFriendsToRoomDtoFromJson(json);

  Map<String, dynamic> toJson() => _$InviteFriendsToRoomDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
