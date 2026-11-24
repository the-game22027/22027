//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/battle_topic_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_topics_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleTopicsDto {
  /// Returns a new [BattleTopicsDto] instance.
  BattleTopicsDto({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<BattleTopicDto> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BattleTopicsDto && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory BattleTopicsDto.fromJson(Map<String, dynamic> json) =>
      _$BattleTopicsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BattleTopicsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
