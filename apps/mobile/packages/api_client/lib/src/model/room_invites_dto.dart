//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/room_invite_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_invites_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomInvitesDto {
  /// Returns a new [RoomInvitesDto] instance.
  RoomInvitesDto({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<RoomInviteDto> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is RoomInvitesDto && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory RoomInvitesDto.fromJson(Map<String, dynamic> json) =>
      _$RoomInvitesDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RoomInvitesDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
