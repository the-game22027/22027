//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_battle_started_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomBattleStartedDto {
  /// Returns a new [RoomBattleStartedDto] instance.
  RoomBattleStartedDto({required this.battleId});

  @JsonKey(name: r'battleId', required: true, includeIfNull: false)
  final String battleId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomBattleStartedDto && other.battleId == battleId;

  @override
  int get hashCode => battleId.hashCode;

  factory RoomBattleStartedDto.fromJson(Map<String, dynamic> json) =>
      _$RoomBattleStartedDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RoomBattleStartedDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
