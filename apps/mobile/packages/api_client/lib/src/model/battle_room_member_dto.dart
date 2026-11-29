//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/public_user_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_room_member_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleRoomMemberDto {
  /// Returns a new [BattleRoomMemberDto] instance.
  BattleRoomMemberDto({required this.joinedAt, required this.user});

  @JsonKey(name: r'joinedAt', required: true, includeIfNull: false)
  final String joinedAt;

  @JsonKey(name: r'user', required: true, includeIfNull: false)
  final PublicUserDto user;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BattleRoomMemberDto &&
          other.joinedAt == joinedAt &&
          other.user == user;

  @override
  int get hashCode => joinedAt.hashCode + user.hashCode;

  factory BattleRoomMemberDto.fromJson(Map<String, dynamic> json) =>
      _$BattleRoomMemberDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BattleRoomMemberDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
