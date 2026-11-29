//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'join_battle_room_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class JoinBattleRoomDto {
  /// Returns a new [JoinBattleRoomDto] instance.
  JoinBattleRoomDto({required this.code});

  /// Spaces and case are ignored.
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JoinBattleRoomDto && other.code == code;

  @override
  int get hashCode => code.hashCode;

  factory JoinBattleRoomDto.fromJson(Map<String, dynamic> json) =>
      _$JoinBattleRoomDtoFromJson(json);

  Map<String, dynamic> toJson() => _$JoinBattleRoomDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
