//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_topic_counts_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleTopicCountsDto {
  /// Returns a new [BattleTopicCountsDto] instance.
  BattleTopicCountsDto({
    required this.EASY,

    required this.HARD,

    required this.MEDIUM,

    required this.MIXED,
  });

  @JsonKey(name: r'EASY', required: true, includeIfNull: false)
  final num EASY;

  @JsonKey(name: r'HARD', required: true, includeIfNull: false)
  final num HARD;

  @JsonKey(name: r'MEDIUM', required: true, includeIfNull: false)
  final num MEDIUM;

  @JsonKey(name: r'MIXED', required: true, includeIfNull: false)
  final num MIXED;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BattleTopicCountsDto &&
          other.EASY == EASY &&
          other.HARD == HARD &&
          other.MEDIUM == MEDIUM &&
          other.MIXED == MIXED;

  @override
  int get hashCode =>
      EASY.hashCode + HARD.hashCode + MEDIUM.hashCode + MIXED.hashCode;

  factory BattleTopicCountsDto.fromJson(Map<String, dynamic> json) =>
      _$BattleTopicCountsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BattleTopicCountsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
